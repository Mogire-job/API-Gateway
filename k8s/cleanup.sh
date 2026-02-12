#!/bin/bash

# Cleanup Script for EKS Deployments
# Usage: ./cleanup.sh [namespace]

set -e

NAMESPACE="${1:-microservices}"

echo "================================================"
echo "⚠️  Removing microservices from EKS cluster"
echo "Namespace: $NAMESPACE"
echo "================================================"

# Verify kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed."
    exit 1
fi

# Confirm before deletion
read -p "⚠️  This will delete all resources in namespace '$NAMESPACE'. Continue? (y/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cleanup cancelled."
    exit 0
fi

echo ""
echo "🗑️  Deleting Wallet Service..."
kubectl delete -f k8s/wallet-service/ -n $NAMESPACE 2>/dev/null || true

echo "🗑️  Deleting Onboarding Service..."
kubectl delete -f k8s/onboarding-service/ -n $NAMESPACE 2>/dev/null || true

echo "🗑️  Deleting API Gateway..."
kubectl delete -f k8s/api-gateway/ -n $NAMESPACE 2>/dev/null || true

echo ""
echo "⏳ Waiting for pods to terminate..."
sleep 5

echo ""
echo "================================================"
echo "✅ Cleanup completed!"
echo "================================================"

echo ""
echo "🔍 Remaining resources in namespace '$NAMESPACE':"
kubectl get all -n $NAMESPACE || echo "Namespace is clean"
