# Quickstart: Kubernetes Infrastructure

**Feature**: 001-kubernetes  
**Time to Complete**: ~30 minutes (first time), ~10 minutes (subsequent)

## Prerequisites

- [ ] AWS CLI configured with appropriate credentials
- [ ] kubectl installed (v1.28+)
- [ ] Terraform installed (v1.5+)
- [ ] Helm installed (v3.12+)
- [ ] Access to AWS account with EKS permissions

## Quick Setup

### 1. Clone and Setup

```bash
# Clone the repository
git clone <repo-url> unt-infra
cd unt-infra

# Switch to feature branch
git checkout 001-kubernetes
```

### 2. Infrastructure Provisioning (Terraform)

```bash
# Navigate to terraform environment
cd terraform/environments/dev

# Initialize Terraform
terraform init

# Review the plan
terraform plan -out=tfplan

# Apply infrastructure
terraform apply tfplan
```

This creates:
- EKS cluster with managed node groups
- VPC with public/private subnets
- IAM roles for service accounts (IRSA)
- AWS Load Balancer Controller
- External Secrets Operator

### 3. Configure kubectl

```bash
# Update kubeconfig
aws eks update-kubeconfig --name unt-dev --region us-east-1

# Verify connection
kubectl get nodes
```

### 4. Deploy Base Infrastructure

```bash
# Navigate to kubernetes base
cd ../../../kubernetes

# Deploy using Kustomize
kubectl apply -k overlays/dev

# Verify deployments
kubectl get pods -n dev
```

### 5. Verify Installation

```bash
# Check all pods are running
kubectl get pods -A | grep -E "(dev|monitoring|external-secrets)"

# Check services
kubectl get svc -n dev

# Check ingress
kubectl get ingress -n dev

# Check external secrets sync
kubectl get externalsecrets -n dev
```

## Common Operations

### Deploy a Service Update

```bash
# Update image tag in kustomization
cd kubernetes/overlays/dev
kustomize edit set image api-gateway=<ecr-repo>:new-tag

# Apply changes
kubectl apply -k .

# Watch rollout
kubectl rollout status deployment/api-gateway -n dev
```

### Scale a Service

```bash
# Manual scale (temporary, HPA will adjust)
kubectl scale deployment/api-gateway --replicas=5 -n dev

# Check HPA status
kubectl get hpa -n dev
```

### View Logs

```bash
# Single pod logs
kubectl logs -f deployment/api-gateway -n dev

# All pods for a service
kubectl logs -l app.kubernetes.io/name=api-gateway -n dev --all-containers
```

### Debug a Pod

```bash
# Exec into pod
kubectl exec -it deployment/api-gateway -n dev -- /bin/sh

# Describe pod for events
kubectl describe pod -l app.kubernetes.io/name=api-gateway -n dev
```

### Check Secrets Sync

```bash
# View ExternalSecret status
kubectl get externalsecrets -n dev

# Describe for sync status
kubectl describe externalsecret api-gateway-secrets -n dev

# Verify secret was created
kubectl get secret api-gateway-secrets -n dev -o yaml
```

## Environment Promotion

### Dev → Staging

```bash
# Ensure dev is stable
kubectl get pods -n dev

# Apply staging overlay
kubectl apply -k kubernetes/overlays/staging

# Verify staging
kubectl get pods -n staging
```

### Staging → Production

```bash
# Create PR for production changes
# Requires approval per constitution

# After approval, apply with caution
kubectl apply -k kubernetes/overlays/production --dry-run=server
kubectl apply -k kubernetes/overlays/production

# Monitor rollout
kubectl rollout status deployment --all -n production
```

## Monitoring

### Access Grafana

```bash
# Port-forward Grafana
kubectl port-forward svc/grafana 3000:80 -n monitoring

# Open http://localhost:3000
# Default credentials in secrets
```

### View Prometheus Metrics

```bash
# Port-forward Prometheus
kubectl port-forward svc/prometheus 9090:9090 -n monitoring

# Open http://localhost:9090
```

### Check Alerts

```bash
# Port-forward Alertmanager
kubectl port-forward svc/alertmanager 9093:9093 -n monitoring

# View active alerts
curl http://localhost:9093/api/v2/alerts
```

## Troubleshooting

### Pod Not Starting

```bash
# Check events
kubectl describe pod <pod-name> -n <namespace>

# Common issues:
# - ImagePullBackOff: Check ECR permissions, image exists
# - CrashLoopBackOff: Check logs, health probes
# - Pending: Check resource requests vs node capacity
```

### Service Not Reachable

```bash
# Check service endpoints
kubectl get endpoints <service-name> -n <namespace>

# Check network policies
kubectl get networkpolicies -n <namespace>

# Test from another pod
kubectl run debug --rm -it --image=busybox -- wget -qO- http://<service>.<namespace>.svc.cluster.local
```

### Ingress Not Working

```bash
# Check ingress status
kubectl describe ingress api-gateway-ingress -n <namespace>

# Check ALB Controller logs
kubectl logs -n kube-system deployment/aws-load-balancer-controller

# Verify target group health in AWS Console
```

### Secrets Not Syncing

```bash
# Check ExternalSecret status
kubectl describe externalsecret <name> -n <namespace>

# Check ESO controller logs
kubectl logs -n external-secrets deployment/external-secrets

# Verify AWS permissions
kubectl describe serviceaccount external-secrets -n external-secrets
```

## File Structure Reference

```
kubernetes/
├── base/
│   ├── kustomization.yaml
│   ├── namespace.yaml
│   └── services/
│       ├── api-gateway/
│       ├── auth-service/
│       ├── user-service/
│       ├── notification-service/
│       └── worker-service/
└── overlays/
    ├── dev/
    │   ├── kustomization.yaml
    │   └── patches/
    ├── staging/
    └── production/
```

## Next Steps

1. **Add new service**: Copy service template, update values, add to kustomization
2. **Configure monitoring**: Add ServiceMonitor for Prometheus scraping
3. **Setup alerts**: Define PrometheusRule for alerting
4. **Enable tracing**: Deploy Jaeger or integrate with AWS X-Ray
