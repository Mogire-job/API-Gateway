# Kubernetes Deployment Setup - Complete Summary

## 📦 What Has Been Created

This setup provides a complete Kubernetes configuration for deploying your 3-microservice architecture to AWS EKS.

### Directory Structure
```
k8s/
├── README.md                      # Main deployment guide
├── QUICK_REFERENCE.md             # kubectl commands cheat sheet
├── QUICK_START.md                 # Quick start guide (this file)
├── deploy.sh                      # Bash deployment script
├── deploy.ps1                     # PowerShell deployment script
├── cleanup.sh                     # Script to remove deployments
├── namespace.yaml                 # Kubernetes namespace
├── secrets-example.yaml           # Template for secrets
├── optional-advanced.yaml         # Database, Ingress, HPA configs
│
├── api-gateway/
│   ├── deployment.yaml           # API Gateway deployment config
│   ├── service.yaml              # API Gateway LoadBalancer service
│   └── configmap.yaml            # API Gateway configuration (prod)
│
├── onboarding-service/
│   ├── deployment.yaml           # Onboarding service deployment
│   ├── service.yaml              # Onboarding ClusterIP service
│   └── configmap.yaml            # Onboarding configuration
│
└── wallet-service/
    ├── deployment.yaml           # Wallet service deployment
    ├── service.yaml              # Wallet ClusterIP service
    └── configmap.yaml            # Wallet configuration
```

## 🚀 Quick Start (3 Steps)

### Step 1: Ensure Prerequisites
```bash
# Check kubectl is installed and works
kubectl cluster-info

# Check AWS credentials are configured
aws sts get-caller-identity

# Ensure you're connected to your EKS cluster
kubectl config current-context
```

### Step 2: Deploy Everything (Choose One)

**Option A: Using Bash (Linux/Mac)**
```bash
cd k8s
chmod +x deploy.sh
./deploy.sh microservices
```

**Option B: Using PowerShell (Windows)**
```powershell
cd k8s
.\deploy.ps1 -Namespace microservices
```

**Option C: Manual kubectl commands**
```bash
# Create namespace
kubectl apply -f k8s/namespace.yaml

# Deploy API Gateway
kubectl apply -f k8s/api-gateway/ -n microservices

# Deploy Onboarding Service
kubectl apply -f k8s/onboarding-service/ -n microservices

# Deploy Wallet Service
kubectl apply -f k8s/wallet-service/ -n microservices
```

### Step 3: Verify Deployment
```bash
# Check pods are running
kubectl get pods -n microservices

# Check services are created
kubectl get svc -n microservices

# Get LoadBalancer external IP (may take 1-2 minutes)
kubectl get svc api-gateway -n microservices -o wide

# Follow deployment progress
kubectl logs -f deployment/api-gateway -n microservices
```

## 📊 Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│           EKS Cluster (Kubernetes)                       │
│  ┌────────────────────────────────────────────────────┐ │
│  │         Namespace: microservices                   │ │
│  │                                                    │ │
│  │  ┌──────────────────────────────────────────┐    │ │
│  │  │  API Gateway (LoadBalancer)               │    │ │
│  │  │  Port: 80 (external access)               │    │ │
│  │  │  Internal: 8080                           │    │ │
│  │  │  Replicas: 2                              │    │ │
│  │  │  Routes:                                  │    │ │
│  │  │    /api/onboarding/** → onboarding:8081 │    │ │
│  │  │    /api/wallet/** → wallet:8070          │    │ │
│  │  └──────────────────────────────────────────┘    │ │
│  │           │            │                          │ │
│  │           ▼            ▼                          │ │
│  │  ┌──────────────────┐ ┌──────────────────┐       │ │
│  │  │ Onboarding       │ │ Wallet Service   │       │ │
│  │  │ (ClusterIP)      │ │ (ClusterIP)      │       │ │
│  │  │ Port: 8081       │ │ Port: 8070       │       │ │
│  │  │ Replicas: 2      │ │ Replicas: 2      │       │ │
│  │  └──────────────────┘ └──────────────────┘       │ │
│  │                                                    │ │
│  └────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────┘
       │
       │ External Traffic (HTTP/HTTPS)
       ▼
    AWS ELB/ALB
   (Load Balancer)
```

## 🔧 Key Components

### Deployments
- **2 replicas** per service for high availability
- **Resource limits**: CPU 100m-500m, Memory 256Mi-512Mi
- **Liveness & readiness probes** for automatic healing
- **ConfigMaps** for configuration management

### Services
- **API Gateway**: `LoadBalancer` - exposes on port 80 to the internet
- **Onboarding Service**: `ClusterIP` - internal only (port 8081)
- **Wallet Service**: `ClusterIP` - internal only (port 8070)

### Configuration
- **ConfigMaps**: Store application configuration (application.yml)
- **Secrets**: Store passwords, API keys (create separately)
- **Namespace**: All resources in `microservices` namespace

### Health Checks
- **Liveness Probe**: `/actuator/health/liveness`
- **Readiness Probe**: `/actuator/health/readiness`
- Both configured with appropriate timeouts and failure thresholds

## 🧪 Testing the Deployment

### 1. Get LoadBalancer IP
```bash
kubectl get svc api-gateway -n microservices
# Look for EXTERNAL-IP column (may show <pending> initially)
```

### 2. Test API Endpoints
```bash
# Test onboarding service
curl http://<EXTERNAL-IP>/api/onboarding/health

# Test wallet service  
curl http://<EXTERNAL-IP>/api/wallet/health

# Test gateway health
curl http://<EXTERNAL-IP>/actuator/health
```

### 3. View Service-to-Service Communication
```bash
# SSH into a pod to test internal DNS
kubectl exec -it <pod-name> -n microservices -- /bin/bash

# Inside the pod, test DNS resolution
curl http://onboarding-service:8081/actuator/health
curl http://wallet-service:8070/actuator/health
```

### 4. Monitor Logs
```bash
# Follow API Gateway logs
kubectl logs -f deployment/api-gateway -n microservices

# Follow specific service logs
kubectl logs -f deployment/onboarding-service -n microservices
kubectl logs -f deployment/wallet-service -n microservices

# View pod events
kubectl describe deployment api-gateway -n microservices
```

## 🔒 Security Considerations

### Implemented
- ✅ Resource limits and requests
- ✅ Health checks for pod auto-healing
- ✅ ConfigMaps for configuration (not hardcoded)
- ✅ Services with ClusterIP for internal communication
- ✅ LoadBalancer only for API Gateway

### To Add
- 🔲 Kubernetes Network Policies (in optional-advanced.yaml)
- 🔲 Pod Security Standards
- 🔲 RBAC (Role-Based Access Control)
- 🔲 Image pull secrets for private registries
- 🔲 Secrets encryption at rest
- 🔲 TLS/HTTPS for ingress

## 📈 Scaling and Auto-Scaling

### Manual Scaling
```bash
# Scale API Gateway to 5 replicas
kubectl scale deployment api-gateway --replicas=5 -n microservices
```

### Automatic Scaling (HPA)
See `optional-advanced.yaml` for Horizontal Pod Autoscaler configuration. To enable:
```bash
# Install metrics server (if not already installed)
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

# Apply HPA configuration
kubectl apply -f k8s/optional-advanced.yaml -n microservices
```

## 💾 Persistent Storage (Optional)

For databases, it's recommended to use AWS RDS instead of running databases in Kubernetes:

```bash
# Create RDS instance
aws rds create-db-instance \
  --db-instance-identifier microservices-db \
  --db-instance-class db.t3.micro \
  --engine postgres \
  --master-username admin \
  --master-user-password mySecurePassword123 \
  --allocated-storage 20 \
  --vpc-security-group-ids sg-xxxxx
```

If you need a database in Kubernetes, see `optional-advanced.yaml` for PostgreSQL StatefulSet example.

## 🛠️ Common Tasks

### Update Application Code
```bash
# 1. Build new Docker image:
docker build -t 871983392674.dkr.ecr.eu-north-1.amazonaws.com/api-gateway:v2.0 .
docker push 871983392674.dkr.ecr.eu-north-1.amazonaws.com/api-gateway:v2.0

# 2. Update image in deployment:
kubectl set image deployment/api-gateway \
  api-gateway=871983392674.dkr.ecr.eu-north-1.amazonaws.com/api-gateway:v2.0 \
  -n microservices

# 3. Check rollout status:
kubectl rollout status deployment/api-gateway -n microservices
```

### Update Configuration
```bash
# 1. Edit ConfigMap:
kubectl edit configmap api-gateway-config -n microservices

# 2. Restart deployment to pick up changes:
kubectl rollout restart deployment/api-gateway -n microservices
```

### View Real-Time Metrics
```bash
# Install metrics-server (if needed)
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

# View pod resource usage
kubectl top pods -n microservices

# View node resource usage
kubectl top nodes
```

### Cleanup
```bash
# Remove all deployments
cd k8s
chmod +x cleanup.sh
./cleanup.sh microservices

# Or manually:
kubectl delete -f k8s/ -n microservices
```

## 📚 Documentation Files

1. **README.md** - Complete deployment guide with EKS setup
2. **QUICK_REFERENCE.md** - kubectl commands cheat sheet
3. **optional-advanced.yaml** - Database, Ingress, HPA, and Network Policy examples
4. **secrets-example.yaml** - Template for managing sensitive data

## 🆘 Troubleshooting

### Pods won't start
1. Check pod events: `kubectl describe pod <pod-name> -n microservices`
2. Check logs: `kubectl logs <pod-name> -n microservices`
3. Common issues:
   - Image not found in ECR
   - Liveness probe failing at startup
   - Resource limits too small
   - ConfigMap not mounted

### Service not accessible
1. Check service endpoints: `kubectl get endpoints -n microservices`
2. Check pod IP: `kubectl get pods -o wide -n microservices`
3. Test DNS in cluster: `kubectl run -it --rm debug --image=busybox -- nslookup onboarding-service.microservices.svc.cluster.local`

### LoadBalancer not getting external IP
1. Check service status: `kubectl describe svc api-gateway -n microservices`
2. Verify AWS Load Balancer Controller is installed
3. Check AWS Load Balancer security groups and permissions

## ✅ Next Steps

1. **Update Docker image references** in deployment YAMLs if your AWS account ID is different
2. **Configure secrets** for database credentials and API keys
3. **Set up CI/CD** to automatically deploy new images
4. **Configure monitoring** with CloudWatch or Prometheus
5. **Set up backup and disaster recovery** for persistent data
6. **Test load balancing** and failover scenarios
7. **Document internal service endpoints** for your team

## 📞 Support Resources

- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Kubernetes Official Docs](https://kubernetes.io/docs/)
- [Spring Boot on Kubernetes](https://spring.io/guides/gs/spring-boot-kubernetes/)
- [kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)

---

**Created**: February 11, 2026  
**Services**: 3 (API Gateway, Onboarding Service, Wallet Service)  
**Namespace**: microservices  
**Cloud Provider**: AWS EKS
