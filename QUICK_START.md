# Quick Start Guide - MERN Notes App CI/CD Pipeline

This is a condensed quick start guide. For detailed information, see [CI_CD_PIPELINE.md](./CI_CD_PIPELINE.md).

## Prerequisites Checklist

- [ ] Ubuntu 20.04+ server with 4+ cores, 8GB+ RAM
- [ ] SSH access with sudo privileges
- [ ] Docker and Docker Compose installed
- [ ] Git installed and configured
- [ ] Kubernetes cluster (or use minikube for local testing)
- [ ] Jenkins installed and configured
- [ ] Ansible installed (for infrastructure automation)

## Quick Setup (5 Minutes)

### 1. Clone and Prepare Repository

```bash
git clone <your-repo-url>
cd MERN_Notes_App
```

### 2. Local Testing with Docker Compose

```bash
# Create environment file
cat > .env << EOF
MONGO_ROOT_PASSWORD=admin123
GRAFANA_PASSWORD=admin123
EOF

# Build and start services
docker compose up -d

# Verify services
docker compose ps

# Test endpoints
curl http://localhost/health
curl http://localhost:3000/health
```

### 3. Set up Jenkins Pipeline

1. Open Jenkins: `http://your-server:8080`
2. Create new Pipeline job
3. Point to your Git repository
4. Use `Jenkinsfile` as pipeline script

### 4. Deploy to Kubernetes

```bash
# Create namespace and secrets
kubectl apply -f k8s/namespace.yaml
kubectl create secret generic mern-notes-secrets \
  --from-literal=MONGO_ROOT_PASSWORD='admin123' \
  --from-literal=GRAFANA_ADMIN_PASSWORD='admin123' \
  -n mern-notes-app

# Deploy all services
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/mongodb-deployment.yaml
kubectl apply -f k8s/backend-deployment.yaml
kubectl apply -f k8s/frontend-deployment.yaml
kubectl apply -f k8s/prometheus-deployment.yaml
kubectl apply -f k8s/grafana-deployment.yaml

# Check status
kubectl get all -n mern-notes-app
```

### 5. Access Services

- **Frontend**: http://your-server-ip (or LoadBalancer IP)
- **Backend API**: http://your-server-ip:3000
- **Prometheus**: http://your-server-ip:9090 (port-forward if needed)
- **Grafana**: http://your-server-ip:3001 (port-forward if needed)

## Common Commands

```bash
# View all services
kubectl get all -n mern-notes-app

# View logs
kubectl logs -f deployment/backend-deployment -n mern-notes-app

# Scale deployment
kubectl scale deployment backend-deployment --replicas=3 -n mern-notes-app

# Port forward for local access
kubectl port-forward -n mern-notes-app svc/grafana-service 3001:3000
```

## Troubleshooting Quick Fixes

```bash
# Restart all pods
kubectl rollout restart deployment -n mern-notes-app

# Check pod status
kubectl describe pod <pod-name> -n mern-notes-app

# View events
kubectl get events -n mern-notes-app --sort-by='.lastTimestamp'
```

For detailed troubleshooting, see [CI_CD_PIPELINE.md](./CI_CD_PIPELINE.md).

