# Kubernetes Deployment Guide for EKS

This directory contains all Kubernetes manifests for deploying the microservices to AWS EKS (Elastic Kubernetes Service).

## 📋 Directory Structure

```
k8s/
├─ namespace.yaml                  # Kubernetes namespace for the application
├─ secrets-example.yaml            # Template for secrets management
├─ api-gateway/
│  ├─ deployment.yaml             # API Gateway deployment
│  ├─ service.yaml                # API Gateway service (LoadBalancer - public)
│  └─ configmap.yaml              # API Gateway configuration
├─ onboarding-service/
│  ├─ deployment.yaml             # Onboarding service deployment
│  ├─ service.yaml                # Onboarding service (ClusterIP - internal)
│  └─ configmap.yaml              # Onboarding service configuration
└─ wallet-service/
   ├─ deployment.yaml             # Wallet service deployment
   ├─ service.yaml                # Wallet service (ClusterIP - internal)
   └─ configmap.yaml              # Wallet service configuration
```

## 🚀 Deployment Steps

### Prerequisites
- AWS EKS cluster created and running
- `kubectl` configured for your EKS cluster
- Docker images pushed to ECR (Elastic Container Registry)
- AWS CLI and IAM permissions configured

### Step 1: Set Up Namespace

Create the microservices namespace:

```bash
kubectl apply -f k8s/namespace.yaml
```

### Step 2: Configure Secrets (Optional)

Create secrets for sensitive data:

```bash
# Create database credentials
kubectl create secret generic db-credentials \
  --from-literal=DB_USERNAME=postgres \
  --from-literal=DB_PASSWORD=your-secure-password \
  --from-literal=DB_HOST=postgres-db.microservices.svc.cluster.local \
  --from-literal=DB_PORT=5432 \
  -n microservices

# For ECR authentication
aws ecr get-login-password --region eu-north-1 | \
  docker login --username AWS --password-stdin 871983392674.dkr.ecr.eu-north-1.amazonaws.com

# Create image pull secret
kubectl create secret docker-registry ecr-credentials \
  --docker-server=871983392674.dkr.ecr.eu-north-1.amazonaws.com \
  --docker-username=AWS \
  --docker-password=$(aws ecr get-login-password --region eu-north-1) \
  -n microservices
```

### Step 3: Deploy API Gateway

```bash
kubectl apply -f k8s/api-gateway/configmap.yaml
kubectl apply -f k8s/api-gateway/deployment.yaml
kubectl apply -f k8s/api-gateway/service.yaml
```

### Step 4: Deploy Onboarding Service

```bash
kubectl apply -f k8s/onboarding-service/configmap.yaml
kubectl apply -f k8s/onboarding-service/deployment.yaml
kubectl apply -f k8s/onboarding-service/service.yaml
```

### Step 5: Deploy Wallet Service

```bash
kubectl apply -f k8s/wallet-service/configmap.yaml
kubectl apply -f k8s/wallet-service/deployment.yaml
kubectl apply -f k8s/wallet-service/service.yaml
```

### Step 6: Verify Deployment

```bash
# Check all pods are running
kubectl get pods -n microservices

# Check services
kubectl get svc -n microservices

# Get LoadBalancer external IP
kubectl get svc api-gateway -n microservices

# View logs of a specific pod
kubectl logs -f deployment/api-gateway -n microservices

# Check pod events
kubectl describe pod <pod-name> -n microservices
```

## 🔍 Service Discovery

Within the EKS cluster, services can be accessed using Kubernetes DNS:

- **API Gateway**: `api-gateway.microservices.svc.cluster.local:80`
- **Onboarding Service**: `onboarding-service.microservices.svc.cluster.local:8081`
- **Wallet Service**: `wallet-service.microservices.svc.cluster.local:8070`

The API Gateway routes are configured to use these internal DNS names:
- `/api/onboarding/**` → `http://onboarding-service:8081`
- `/api/wallet/**` → `http://wallet-service:8070`

## 🏥 Health Checks

All services have liveness and readiness probes configured:

- **Liveness Probe**: `/actuator/health/liveness` (Checks if pod is alive)
- **Readiness Probe**: `/actuator/health/readiness` (Checks if pod is ready for traffic)

Health check endpoints are exposed via Spring Boot Actuator.

## 📊 Monitoring & Debugging

### Check pod status
```bash
kubectl get pods -n microservices -w
```

### View deployment events
```bash
kubectl describe deployment api-gateway -n microservices
```

### Stream logs
```bash
kubectl logs -f deployment/api-gateway -n microservices
kubectl logs -f deployment/onboarding-service -n microservices
kubectl logs -f deployment/wallet-service -n microservices
```

### Check resource usage
```bash
kubectl top pod -n microservices
kubectl top nodes
```

## ⚙️ Configuration Management

Each service has a ConfigMap that contains application configuration:

- **api-gateway-config**: Spring Cloud Gateway routes and server settings
- **onboarding-service-config**: Onboarding service configuration
- **wallet-service-config**: Wallet service configuration

To update configuration, edit the respective ConfigMap and restart the deployment:

```bash
kubectl apply -f k8s/api-gateway/configmap.yaml
kubectl rollout restart deployment/api-gateway -n microservices
```

## 🔐 Secrets Management

Sensitive data should be managed with:

1. **AWS Secrets Manager** (Recommended for production)
2. **AWS Parameter Store** (Good alternative)
3. **Kubernetes Secrets** (Basic option, at rest encryption recommended)

For production, mount secrets from AWS Secrets Manager or Parameter Store instead of Kubernetes Secrets.

## 🛠️ Useful Commands

```bash
# Scale deployments
kubectl scale deployment api-gateway --replicas=3 -n microservices

# Update image
kubectl set image deployment/api-gateway \
  api-gateway=871983392674.dkr.ecr.eu-north-1.amazonaws.com/api-gateway:v2.0 \
  -n microservices

# Rollback to previous version
kubectl rollout undo deployment/api-gateway -n microservices

# Execute command in running container
kubectl exec -it <pod-name> -n microservices -- /bin/bash

# Port forward for testing
kubectl port-forward svc/api-gateway 8080:80 -n microservices
```

## 📝 Application Configuration Files

- **api-gateway**: `src/main/resources/application-prod.yml` (Production configuration)
- **onboarding-service**: `src/main/resources/application.yml` (Default configuration)
- **wallet-service**: `src/main/resources/application.yml` (Default configuration)

The services are configured to use the `prod` profile in Kubernetes, which activates the production configuration.

## ✅ Pre-deployment Checklist

- [ ] All services have/actuator/health endpoints enabled
- [ ] Docker images are built and pushed to ECR
- [ ] EKS cluster is created and configured
- [ ] `kubectl` is configured to access your EKS cluster
- [ ] Resource quotas are set (CPU: 100m-500m, Memory: 256Mi-512Mi)
- [ ] Secrets are created for sensitive data
- [ ] Image pull secrets are configured for ECR access
- [ ] Network policies are configured if needed
- [ ] Ingress controller is deployed (for API Gateway routing)

## 🚨 Troubleshooting

### Pods not pulling images
```bash
# Check ECR credentials
kubectl describe pod <pod-name> -n microservices
# Add imagePullSecrets to deployment if needed
```

### Services can't communicate
```bash
# Verify DNS resolution within cluster
kubectl run debug --image=busybox --rm -it -- nslookup onboarding-service.microservices.svc.cluster.local
```

### LoadBalancer not getting external IP
```bash
# Check service status
kubectl describe svc api-gateway -n microservices
# May need to configure AWS Load Balancer Controller
```

## 📚 References

- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Kubernetes Official Documentation](https://kubernetes.io/docs/)
- [Spring Boot on Kubernetes](https://spring.io/guides/gs/spring-boot-kubernetes/)
