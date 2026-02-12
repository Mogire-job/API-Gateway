#!/bin/bash

# Kubernetes Deployment Script for EKS Cluster
# Usage: ./deploy.sh [namespace]

set -e

NAMESPACE="${1:-microservices}"

echo "================================================"
echo "Deploying microservices to EKS cluster"
echo "Namespace: $NAMESPACE"
echo "================================================"

# Verify kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Check if namespace exists
if ! kubectl get namespace $NAMESPACE &> /dev/null; then
    echo "📦 Creating namespace: $NAMESPACE"
    kubectl apply -f k8s/namespace.yaml
    sleep 2
else
    echo "✅ Namespace $NAMESPACE already exists"
fi

echo ""
echo "📝 Applying ConfigMaps..."
kubectl apply -f k8s/api-gateway/configmap.yaml -n $NAMESPACE
kubectl apply -f k8s/onboarding-service/configmap.yaml -n $NAMESPACE
kubectl apply -f k8s/wallet-service/configmap.yaml -n $NAMESPACE
echo "✅ ConfigMaps deployed"

echo ""
echo "🚀 Deploying API Gateway..."
kubectl apply -f k8s/api-gateway/deployment.yaml -n $NAMESPACE
kubectl apply -f k8s/api-gateway/service.yaml -n $NAMESPACE
echo "✅ API Gateway deployed"

echo ""
echo "🚀 Deploying Onboarding Service..."
kubectl apply -f k8s/onboarding-service/deployment.yaml -n $NAMESPACE
kubectl apply -f k8s/onboarding-service/service.yaml -n $NAMESPACE
echo "✅ Onboarding Service deployed"

echo ""
echo "🚀 Deploying Wallet Service..."
kubectl apply -f k8s/wallet-service/deployment.yaml -n $NAMESPACE
kubectl apply -f k8s/wallet-service/service.yaml -n $NAMESPACE
echo "✅ Wallet Service deployed"

echo ""
echo "⏳ Waiting for deployments to be ready (this may take 1-2 minutes)..."
kubectl wait --for=condition=available --timeout=300s \
  deployment/api-gateway deployment/onboarding-service deployment/wallet-service \
  -n $NAMESPACE 2>/dev/null || true

echo ""
echo "================================================"
echo "✅ Deployment completed!"
echo "================================================"

echo ""
echo "📊 Checking pod status..."
kubectl get pods -n $NAMESPACE

echo ""
echo "🔗 Checking services..."
kubectl get svc -n $NAMESPACE

echo ""
echo "⚡ API Gateway LoadBalancer IP:"
EXTERNAL_IP=$(kubectl get svc api-gateway -n $NAMESPACE -o jsonpath='{.status.loadBalancer.ingress[0].hostname}' 2>/dev/null || echo "Pending...")
echo "External IP/DNS: $EXTERNAL_IP"

echo ""
echo "📝 Next steps:"
echo "  1. Wait for LoadBalancer external IP to be assigned (~1-2 minutes)"
echo "  2. Test the API gateway:"
echo "     curl http://<EXTERNAL_IP>/api/onboarding/health"
echo "     curl http://<EXTERNAL_IP>/api/wallet/health"
echo "  3. View logs:"
echo "     kubectl logs -f deployment/api-gateway -n $NAMESPACE"
echo "  4. Check service discovery:"
echo "     kubectl run debug --image=busybox --rm -it -- nslookup onboarding-service.$NAMESPACE.svc.cluster.local"
