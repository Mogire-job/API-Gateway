# Kubernetes Deployment Script for EKS Cluster (Windows PowerShell)
# Usage: .\deploy.ps1 -Namespace microservices

param(
    [string]$Namespace = "microservices"
)

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "Deploying microservices to EKS cluster" -ForegroundColor Cyan
Write-Host "Namespace: $Namespace" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan

# Verify kubectl is available
try {
    kubectl version --client | Out-Null
} catch {
    Write-Host "❌ kubectl is not installed. Please install kubectl first." -ForegroundColor Red
    exit 1
}

# Check if namespace exists
$namespaceExists = kubectl get namespace $Namespace 2>&1 | Select-String "Error" -Quiet
if ($namespaceExists) {
    Write-Host "📦 Creating namespace: $Namespace" -ForegroundColor Yellow
    kubectl apply -f k8s/namespace.yaml
    Start-Sleep -Seconds 2
} else {
    Write-Host "✅ Namespace $Namespace already exists" -ForegroundColor Green
}

Write-Host ""
Write-Host "📝 Applying ConfigMaps..." -ForegroundColor Cyan
kubectl apply -f k8s/api-gateway/configmap.yaml -n $Namespace
kubectl apply -f k8s/onboarding-service/configmap.yaml -n $Namespace
kubectl apply -f k8s/wallet-service/configmap.yaml -n $Namespace
Write-Host "✅ ConfigMaps deployed" -ForegroundColor Green

Write-Host ""
Write-Host "🚀 Deploying API Gateway..." -ForegroundColor Cyan
kubectl apply -f k8s/api-gateway/deployment.yaml -n $Namespace
kubectl apply -f k8s/api-gateway/service.yaml -n $Namespace
Write-Host "✅ API Gateway deployed" -ForegroundColor Green

Write-Host ""
Write-Host "🚀 Deploying Onboarding Service..." -ForegroundColor Cyan
kubectl apply -f k8s/onboarding-service/deployment.yaml -n $Namespace
kubectl apply -f k8s/onboarding-service/service.yaml -n $Namespace
Write-Host "✅ Onboarding Service deployed" -ForegroundColor Green

Write-Host ""
Write-Host "🚀 Deploying Wallet Service..." -ForegroundColor Cyan
kubectl apply -f k8s/wallet-service/deployment.yaml -n $Namespace
kubectl apply -f k8s/wallet-service/service.yaml -n $Namespace
Write-Host "✅ Wallet Service deployed" -ForegroundColor Green

Write-Host ""
Write-Host "⏳ Waiting for deployments to be ready (this may take 1-2 minutes)..." -ForegroundColor Yellow
kubectl wait --for=condition=available --timeout=300s `
  deployment/api-gateway deployment/onboarding-service deployment/wallet-service `
  -n $Namespace 2>&1 | Out-Null

Write-Host ""
Write-Host "================================================" -ForegroundColor Green
Write-Host "✅ Deployment completed!" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Green

Write-Host ""
Write-Host "📊 Checking pod status..." -ForegroundColor Cyan
kubectl get pods -n $Namespace

Write-Host ""
Write-Host "🔗 Checking services..." -ForegroundColor Cyan
kubectl get svc -n $Namespace

Write-Host ""
Write-Host "⚡ API Gateway LoadBalancer IP:" -ForegroundColor Cyan
$externalIP = kubectl get svc api-gateway -n $Namespace -o jsonpath='{.status.loadBalancer.ingress[0].hostname}' 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "External IP/DNS: $externalIP" -ForegroundColor Green
} else {
    Write-Host "External IP/DNS: Pending..." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "📝 Next steps:" -ForegroundColor Cyan
Write-Host "  1. Wait for LoadBalancer external IP to be assigned (~1-2 minutes)"
Write-Host "  2. Test the API gateway:"
Write-Host "     curl http://<EXTERNAL_IP>/api/onboarding/health"
Write-Host "     curl http://<EXTERNAL_IP>/api/wallet/health"
Write-Host "  3. View logs:"
Write-Host "     kubectl logs -f deployment/api-gateway -n $Namespace"
Write-Host "  4. Check service discovery:"
Write-Host "     kubectl run debug --image=busybox --rm -it -- nslookup onboarding-service.$Namespace.svc.cluster.local"
