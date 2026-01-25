#!/bin/bash

# UNT Backend Rollout Script
# Deploys the full backend suite to the production namespace on node 'mediastation2'.

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
KUSTOMIZE_DIR="$PROJECT_ROOT/unt-infra/kubernetes/overlays/production"

echo "Deploying UNT Backend from $KUSTOMIZE_DIR..."

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "Error: kubectl is not installed or not in PATH."
    exit 1
fi

# Apply the configuration
echo "Applying Kubernetes manifests..."
kubectl apply -k "$KUSTOMIZE_DIR"

echo "Rollout initiated."
echo "Check status with: kubectl get pods -n production"
