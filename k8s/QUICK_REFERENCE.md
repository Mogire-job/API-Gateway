# Quick Reference Guide for Kubernetes Operations

## Common Kubectl Commands

### Cluster Status
```bash
# Get cluster info
kubectl cluster-info

# Get nodes
kubectl get nodes

# Get namespaces
kubectl get namespaces
```

### Viewing Resources
```bash
# List all pods in the microservices namespace
kubectl get pods -n microservices

# List all services
kubectl get svc -n microservices

# List deployments
kubectl get deployments -n microservices

# List all resources
kubectl get all -n microservices

# Get resources with more details
kubectl get pods -n microservices -o wide
```

### Detailed Information
```bash
# Describe a specific pod
kubectl describe pod <pod-name> -n microservices

# Describe a deployment
kubectl describe deployment api-gateway -n microservices

# Describe a service
kubectl describe svc api-gateway -n microservices

# Get deployment events
kubectl describe deployment <deployment-name> -n microservices
```

### Logs and Debugging
```bash
# View logs of a deployment (all pods)
kubectl logs -f deployment/api-gateway -n microservices

# View logs of a specific pod
kubectl logs <pod-name> -n microservices

# View logs with timestamps
kubectl logs -f deployment/api-gateway -n microservices --timestamps=true

# View last 50 lines
kubectl logs deployment/api-gateway -n microservices --tail=50

# View logs with tail and follow
kubectl logs -f deployment/api-gateway -n microservices --tail=100

# Get logs from multiple pods
kubectl logs -f deployment/api-gateway -n microservices --all-containers=true

# Execute command in pod
kubectl exec -it <pod-name> -n microservices -- bash

# Port forward to debug locally
kubectl port-forward deployment/api-gateway 8080:8080 -n microservices
```

### Updating Deployments
```bash
# Update image
kubectl set image deployment/api-gateway \
  api-gateway=871983392674.dkr.ecr.eu-north-1.amazonaws.com/api-gateway:v2.0 \
  -n microservices

# Update environment variable
kubectl set env deployment/api-gateway \
  JAVA_OPTS="-Xmx512m -Xms256m" \
  -n microservices

# Edit deployment directly
kubectl edit deployment api-gateway -n microservices

# Restart deployment
kubectl rollout restart deployment/api-gateway -n microservices
```

### Scaling
```bash
# Scale to 3 replicas
kubectl scale deployment api-gateway --replicas=3 -n microservices

# View rollout history
kubectl rollout history deployment/api-gateway -n microservices

# Rollback to previous version
kubectl rollout undo deployment/api-gateway -n microservices

# Rollback to specific revision
kubectl rollout undo deployment/api-gateway --to-revision=1 -n microservices
```

### ConfigMaps and Secrets
```bash
# List ConfigMaps
kubectl get configmap -n microservices

# View ConfigMap content
kubectl get configmap api-gateway-config -n microservices -o yaml

# Edit ConfigMap
kubectl edit configmap api-gateway-config -n microservices

# List Secrets
kubectl get secrets -n microservices

# Create a secret
kubectl create secret generic db-credentials \
  --from-literal=username=admin \
  --from-literal=password=secret123 \
  -n microservices

# Delete a secret
kubectl delete secret db-credentials -n microservices
```

### Deletion
```bash
# Delete a pod
kubectl delete pod <pod-name> -n microservices

# Delete a deployment
kubectl delete deployment api-gateway -n microservices

# Delete service
kubectl delete svc api-gateway -n microservices

# Delete all pods in deployment (will restart them)
kubectl delete pods -l app=api-gateway -n microservices

# Delete all resources in namespace
kubectl delete all --all -n microservices
```

### Network and DNS
```bash
# Test DNS resolution in cluster
kubectl run -it --rm debug --image=busybox --restart=Never -- nslookup onboarding-service.microservices.svc.cluster.local

# Check service endpoints
kubectl get endpoints -n microservices

# Port forward to access service locally
kubectl port-forward svc/api-gateway 8080:80 -n microservices

# Get service details
kubectl get svc api-gateway -n microservices -o jsonpath='{.status.loadBalancer.ingress[*].hostname}'
```

## Common Issues and Solutions

### Pod Not Starting

```bash
# Check pod status
kubectl describe pod <pod-name> -n microservices

# Check events
kubectl get events -n microservices --sort-by='.lastTimestamp'

# View pod logs
kubectl logs <pod-name> -n microservices
```

**Common Causes:**
- Image pull errors: Check ECR credentials
- Liveness/readiness probe failures: Check health endpoint
- Resource limits: Check requested CPU/memory
- Configuration issues: Check ConfigMap mounting

### Service Not Accessible

```bash
# Check service endpoints
kubectl get endpoints <service-name> -n microservices

# Test connectivity within cluster
kubectl run -it --rm debug --image=busybox --restart=Never -- wget -O- http://onboarding-service:8081/actuator/health

# Check network policies
kubectl get networkpolicies -n microservices
```

### LoadBalancer Not Getting IP

```bash
# Check service status
kubectl describe svc api-gateway -n microservices

# Check AWS Load Balancer Controller
kubectl get svc -A | grep aws-load-balancer

# Check events
kubectl get events -n microservices --sort-by='.lastTimestamp'
```

### High Resource Usage

```bash
# Check resource usage by pod
kubectl top pods -n microservices

# Check resource usage by node
kubectl top nodes

# Increase resource limits if needed
kubectl set resources deployment api-gateway \
  --limits=cpu=800m,memory=512Mi \
  --requests=cpu=200m,memory=256Mi \
  -n microservices
```

## Health Checks

### Manual Health Check
```bash
# Forward port and test health
kubectl port-forward deployment/api-gateway 8080:8080 -n microservices

# In another terminal:
curl http://localhost:8080/actuator/health
```

### Check Liveness/Readiness Probe Status
```bash
# Get pod status
kubectl get pod <pod-name> -n microservices -o yaml | grep -A 10 "conditions"

# Check probe details
kubectl describe pod <pod-name> -n microservices | grep -A 5 "Liveness\|Readiness"
```

## Production Best Practices

### Resource Requests and Limits
```bash
# Set appropriate limits
requests:
  cpu: 100m
  memory: 256Mi
limits:
  cpu: 500m
  memory: 512Mi
```

### Health Probes
```bash
# Both liveness and readiness should be configured
livenessProbe:
  httpGet:
    path: /actuator/health/liveness
    port: 8080
  initialDelaySeconds: 30
  periodSeconds: 10

readinessProbe:
  httpGet:
    path: /actuator/health/readiness
    port: 8080
  initialDelaySeconds: 20
  periodSeconds: 5
```

### Useful Aliases (add to ~/.bashrc or ~/.zshrc)
```bash
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kgd='kubectl get deployment'
alias kdesc='kubectl describe'
alias klogs='kubectl logs'
alias kexec='kubectl exec -it'
alias kpf='kubectl port-forward'
alias kctx='kubectl config current-context'
alias kns='kubectl config set-context --current --namespace'
```

## Advanced Commands

### Watch Resource Changes
```bash
# Watch pod changes
kubectl get pods -n microservices -w

# Watch deployment rollout
kubectl rollout status deployment/api-gateway -n microservices -w
```

### Get JSON Output
```bash
# Get all deployments as JSON
kubectl get deployments -n microservices -o json

# Get specific field
kubectl get svc api-gateway -n microservices -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
```

### Self-Healing and Auto-Restart
- Deployments automatically restart failed pods
- Configure appropriate health probes to detect failures
- Use proper resource limits to prevent OOMKilled

### Multi-Resource Operations
```bash
# Apply entire directory
kubectl apply -f k8s/ -n microservices

# Delete entire directory
kubectl delete -f k8s/ -n microservices

# Apply directory recursively
kubectl apply -k k8s/ -n microservices  # requires kustomization
```

## References

- [kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
- [AWS EKS Best Practices](https://aws.github.io/aws-eks-best-practices/)
- [Spring Boot on Kubernetes](https://spring.io/guides/gs/spring-boot-kubernetes/)
