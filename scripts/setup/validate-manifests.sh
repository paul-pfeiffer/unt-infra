#!/usr/bin/env bash
# Validate Kubernetes manifests using kustomize and kubectl
# Usage: ./validate-manifests.sh [overlay]
# Example: ./validate-manifests.sh dev

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

OVERLAY="${1:-dev}"
KUBERNETES_DIR="$REPO_ROOT/kubernetes"

echo "=== Validating Kubernetes manifests for overlay: $OVERLAY ==="

# Check if kustomize is installed
if ! command -v kustomize &> /dev/null; then
    echo "ERROR: kustomize is not installed"
    echo "Install with: brew install kustomize"
    exit 1
fi

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "ERROR: kubectl is not installed"
    exit 1
fi

# Validate overlay exists
OVERLAY_PATH="$KUBERNETES_DIR/overlays/$OVERLAY"
if [[ ! -d "$OVERLAY_PATH" ]]; then
    echo "ERROR: Overlay directory not found: $OVERLAY_PATH"
    echo "Available overlays:"
    ls -1 "$KUBERNETES_DIR/overlays/" 2>/dev/null || echo "  (none)"
    exit 1
fi

# Step 1: Build with kustomize
echo ""
echo "Step 1: Building manifests with kustomize..."
TEMP_MANIFEST=$(mktemp)
trap "rm -f $TEMP_MANIFEST" EXIT

if ! kustomize build "$OVERLAY_PATH" > "$TEMP_MANIFEST"; then
    echo "ERROR: kustomize build failed"
    exit 1
fi

echo "  ✓ Kustomize build successful"

# Step 2: Validate YAML syntax
echo ""
echo "Step 2: Validating YAML syntax..."
RESOURCE_COUNT=$(grep -c "^kind:" "$TEMP_MANIFEST" || echo "0")
echo "  Found $RESOURCE_COUNT Kubernetes resources"

# Step 3: Dry-run against cluster (if connected)
echo ""
echo "Step 3: Server-side dry-run validation..."
if kubectl cluster-info &> /dev/null; then
    if kubectl apply --dry-run=server -f "$TEMP_MANIFEST" > /dev/null 2>&1; then
        echo "  ✓ Server-side validation passed"
    else
        echo "  ⚠ Server-side validation failed (cluster may have different CRDs)"
        kubectl apply --dry-run=server -f "$TEMP_MANIFEST" 2>&1 | head -20
    fi
else
    echo "  ⚠ Not connected to cluster, skipping server-side validation"
    echo "  Running client-side validation instead..."
    if kubectl apply --dry-run=client -f "$TEMP_MANIFEST" > /dev/null 2>&1; then
        echo "  ✓ Client-side validation passed"
    else
        echo "  ✗ Client-side validation failed"
        kubectl apply --dry-run=client -f "$TEMP_MANIFEST" 2>&1 | head -20
        exit 1
    fi
fi

# Step 4: Check for common issues
echo ""
echo "Step 4: Checking for common issues..."

# Check for resources without resource limits
if grep -q "resources: {}" "$TEMP_MANIFEST" 2>/dev/null; then
    echo "  ⚠ Warning: Some containers have empty resource definitions"
fi

# Check for latest tag
if grep -q ":latest" "$TEMP_MANIFEST" 2>/dev/null; then
    echo "  ⚠ Warning: Found ':latest' image tag (not recommended for production)"
fi

# Check for missing namespace
if grep -q "namespace: null" "$TEMP_MANIFEST" 2>/dev/null; then
    echo "  ⚠ Warning: Some resources have null namespace"
fi

echo ""
echo "=== Validation complete for overlay: $OVERLAY ==="
echo ""
