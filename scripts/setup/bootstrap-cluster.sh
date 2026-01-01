#!/usr/bin/env bash
# Bootstrap a new EKS cluster with all infrastructure components
# Usage: ./bootstrap-cluster.sh <environment>
# Example: ./bootstrap-cluster.sh dev

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

ENVIRONMENT="${1:-dev}"

echo "=== Bootstrapping EKS cluster for environment: $ENVIRONMENT ==="

# Validate environment
if [[ ! "$ENVIRONMENT" =~ ^(dev|staging|production)$ ]]; then
    echo "ERROR: Invalid environment. Must be: dev, staging, or production"
    exit 1
fi

# Check prerequisites
echo ""
echo "Step 1: Checking prerequisites..."

command -v aws >/dev/null 2>&1 || { echo "ERROR: aws CLI is required"; exit 1; }
command -v kubectl >/dev/null 2>&1 || { echo "ERROR: kubectl is required"; exit 1; }
command -v helm >/dev/null 2>&1 || { echo "ERROR: helm is required"; exit 1; }
command -v kustomize >/dev/null 2>&1 || { echo "ERROR: kustomize is required"; exit 1; }

echo "  ✓ All prerequisites installed"

# Get cluster name from Terraform output
echo ""
echo "Step 2: Getting cluster information..."

cd "$REPO_ROOT/terraform/environments/$ENVIRONMENT"

CLUSTER_NAME=$(terraform output -raw cluster_name 2>/dev/null || echo "unt-$ENVIRONMENT")
AWS_REGION=$(terraform output -raw aws_region 2>/dev/null || echo "us-east-1")

echo "  Cluster: $CLUSTER_NAME"
echo "  Region: $AWS_REGION"

# Update kubeconfig
echo ""
echo "Step 3: Updating kubeconfig..."

aws eks update-kubeconfig --name "$CLUSTER_NAME" --region "$AWS_REGION"
echo "  ✓ kubeconfig updated"

# Verify cluster access
echo ""
echo "Step 4: Verifying cluster access..."

if ! kubectl cluster-info >/dev/null 2>&1; then
    echo "ERROR: Cannot connect to cluster"
    exit 1
fi
echo "  ✓ Cluster is accessible"

# Install External Secrets Operator
echo ""
echo "Step 5: Installing External Secrets Operator..."

helm repo add external-secrets https://charts.external-secrets.io >/dev/null 2>&1 || true
helm repo update >/dev/null

if ! helm list -n external-secrets | grep -q external-secrets; then
    helm install external-secrets external-secrets/external-secrets \
        -n external-secrets \
        --create-namespace \
        --wait
    echo "  ✓ External Secrets Operator installed"
else
    echo "  ✓ External Secrets Operator already installed"
fi

# Apply ClusterSecretStore
echo ""
echo "Step 6: Applying ClusterSecretStore..."

kubectl apply -k "$REPO_ROOT/kubernetes/infrastructure/external-secrets"
echo "  ✓ ClusterSecretStore configured"

# Install AWS Load Balancer Controller
echo ""
echo "Step 7: Installing AWS Load Balancer Controller..."

helm repo add eks https://aws.github.io/eks-charts >/dev/null 2>&1 || true
helm repo update >/dev/null

ALB_ROLE_ARN=$(terraform output -raw alb_controller_role_arn 2>/dev/null || echo "")

if [[ -n "$ALB_ROLE_ARN" ]] && ! helm list -n kube-system | grep -q aws-load-balancer-controller; then
    # Create service account with IRSA annotation
    kubectl apply -f - <<EOF
apiVersion: v1
kind: ServiceAccount
metadata:
  name: aws-load-balancer-controller
  namespace: kube-system
  annotations:
    eks.amazonaws.com/role-arn: $ALB_ROLE_ARN
EOF

    helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
        -n kube-system \
        --set clusterName="$CLUSTER_NAME" \
        --set serviceAccount.create=false \
        --set serviceAccount.name=aws-load-balancer-controller \
        --wait
    echo "  ✓ AWS Load Balancer Controller installed"
else
    echo "  ✓ AWS Load Balancer Controller already installed (or role not found)"
fi

# Install kube-prometheus-stack
echo ""
echo "Step 8: Installing monitoring stack..."

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts >/dev/null 2>&1 || true
helm repo update >/dev/null

if ! helm list -n monitoring | grep -q prometheus; then
    helm install prometheus prometheus-community/kube-prometheus-stack \
        -n monitoring \
        --create-namespace \
        -f "$REPO_ROOT/kubernetes/infrastructure/monitoring/kube-prometheus-stack/values.yaml" \
        --wait --timeout 10m
    echo "  ✓ Monitoring stack installed"
else
    echo "  ✓ Monitoring stack already installed"
fi

# Deploy application
echo ""
echo "Step 9: Deploying application to $ENVIRONMENT namespace..."

kubectl apply -k "$REPO_ROOT/kubernetes/overlays/$ENVIRONMENT"
echo "  ✓ Application deployed"

# Wait for pods
echo ""
echo "Step 10: Waiting for pods to be ready..."

kubectl wait --for=condition=ready pod \
    -l app.kubernetes.io/part-of=unt-platform \
    -n "$ENVIRONMENT" \
    --timeout=300s || true

# Summary
echo ""
echo "=== Bootstrap complete ==="
echo ""
echo "Cluster: $CLUSTER_NAME"
echo "Region: $AWS_REGION"
echo "Namespace: $ENVIRONMENT"
echo ""
echo "Check status with:"
echo "  kubectl get pods -n $ENVIRONMENT"
echo "  kubectl get ingress -n $ENVIRONMENT"
echo "  kubectl get hpa -n $ENVIRONMENT"
echo ""
echo "Access Grafana with:"
echo "  kubectl port-forward svc/prometheus-grafana 3000:80 -n monitoring"
echo "  Open: http://localhost:3000 (admin/admin)"
