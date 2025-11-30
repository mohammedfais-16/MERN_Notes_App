# Cursor.ai Prompt for MERN Notes App CI/CD Pipeline

This document provides a comprehensive prompt for Cursor.ai to understand and work with this CI/CD pipeline setup.

## Project Context

You are working on a **MERN Notes Application** with a complete CI/CD pipeline implementation. The project includes:

### Application Structure
- **Frontend**: React.js application using Vite (located in `/frontend`)
- **Backend**: Node.js/Express.js REST API (located in `/server`)
- **Database**: MongoDB 7.0 for data persistence

### DevOps Infrastructure

The project implements a complete DevOps pipeline using the following tools:

1. **Git** - Version control system for source code management
2. **Jenkins** - CI/CD automation server for build, test, and deployment
3. **Docker** - Containerization platform for packaging applications
4. **Docker Compose** - Local multi-container orchestration
5. **Kubernetes** - Production container orchestration and deployment
6. **Ansible** - Infrastructure automation and configuration management
7. **Prometheus** - Metrics collection and monitoring
8. **Grafana** - Metrics visualization and dashboards

## Key Files and Their Purposes

### Docker Configuration
- `server/Dockerfile` - Backend container definition
- `frontend/Dockerfile` - Frontend container definition  
- `frontend/nginx.conf` - Nginx configuration for serving React app
- `docker-compose.yml` - Local development environment setup
- `.dockerignore` files - Exclude unnecessary files from builds

### CI/CD Pipeline
- `Jenkinsfile` - Jenkins pipeline definition with stages:
  - Checkout from Git
  - Code linting
  - Docker image builds
  - Testing
  - Security scanning
  - Image registry push
  - Kubernetes deployment
  - Integration testing

### Kubernetes Manifests (`k8s/` directory)
- `namespace.yaml` - Kubernetes namespace definition
- `configmap.yaml` - Application configuration
- `secrets.yaml` - Secret management template
- `mongodb-deployment.yaml` - MongoDB stateful deployment
- `backend-deployment.yaml` - Backend API deployment with HPA
- `frontend-deployment.yaml` - Frontend deployment with HPA
- `ingress.yaml` - Ingress controller configuration
- `prometheus-deployment.yaml` - Prometheus monitoring deployment
- `grafana-deployment.yaml` - Grafana dashboard deployment

### Ansible Automation (`ansible/` directory)
- `inventory.ini` - Server inventory configuration
- `site.yml` - Main playbook orchestration
- `playbooks/common.yml` - Common system setup
- `playbooks/docker.yml` - Docker installation and configuration
- `playbooks/kubernetes.yml` - Kubernetes cluster setup
- `playbooks/application.yml` - Application deployment automation
- `ansible.cfg` - Ansible configuration

### Monitoring Configuration (`monitoring/` directory)
- `prometheus/prometheus.yml` - Prometheus scrape configuration
- `prometheus/alert_rules.yml` - Alerting rules definition
- `grafana/datasources/prometheus.yml` - Grafana data source config
- `grafana/dashboards/dashboard.json` - Pre-configured dashboard
- `grafana/dashboards/dashboard-provider.yml` - Dashboard provisioning

### Documentation
- `CI_CD_PIPELINE.md` - Comprehensive setup and operation guide
- `QUICK_START.md` - Quick reference for common tasks
- `README.md` - Project overview

## Pipeline Workflow

1. **Developer commits code to Git repository**
2. **Jenkins triggers pipeline** on push to main branch
3. **Build Stage**: Docker images built for frontend and backend
4. **Test Stage**: Automated tests run (if configured)
5. **Security Stage**: Docker images scanned for vulnerabilities
6. **Deploy Stage**: Images pushed to registry and deployed to Kubernetes
7. **Verify Stage**: Health checks confirm successful deployment

## Environment Variables

Key environment variables used:
- `MONGO_ROOT_PASSWORD` - MongoDB root user password
- `GRAFANA_ADMIN_PASSWORD` - Grafana admin password
- `NODE_ENV` - Node.js environment (production/development)
- `PORT` - Backend server port (default: 3000)
- `dbURL` - MongoDB connection string
- `VITE_API_URL` - Frontend API endpoint configuration

## Common Tasks and Commands

### Local Development
```bash
# Start with Docker Compose
docker compose up -d

# View logs
docker compose logs -f

# Stop services
docker compose down
```

### Kubernetes Deployment
```bash
# Apply all manifests
kubectl apply -f k8s/

# Check status
kubectl get all -n mern-notes-app

# View logs
kubectl logs -f deployment/backend-deployment -n mern-notes-app

# Scale deployment
kubectl scale deployment backend-deployment --replicas=3 -n mern-notes-app
```

### Monitoring
```bash
# Access Prometheus
kubectl port-forward -n mern-notes-app svc/prometheus-service 9090:9090

# Access Grafana
kubectl port-forward -n mern-notes-app svc/grafana-service 3001:3000
```

## When Making Changes

### Adding a New Feature
1. Create feature branch: `git checkout -b feature/new-feature`
2. Make code changes
3. Test locally with Docker Compose
4. Commit and push to trigger Jenkins pipeline
5. Create pull request for code review

### Updating Dependencies
1. Update `package.json` files
2. Rebuild Docker images: `docker compose build`
3. Test locally
4. Update Kubernetes deployments if needed

### Modifying Infrastructure
1. Update relevant Ansible playbooks
2. Update Kubernetes manifests if needed
3. Test in staging environment first
4. Update documentation

## Security Considerations

- Never commit secrets or credentials to Git
- Use Kubernetes secrets for sensitive data
- Regularly update Docker base images
- Scan images for vulnerabilities
- Implement network policies in Kubernetes
- Use HTTPS for all external traffic

## Troubleshooting Guidelines

1. **Check pod status**: `kubectl get pods -n mern-notes-app`
2. **View pod logs**: `kubectl logs <pod-name> -n mern-notes-app`
3. **Describe resource**: `kubectl describe pod <pod-name> -n mern-notes-app`
4. **Check Jenkins build logs**: Jenkins UI → Build → Console Output
5. **Verify service endpoints**: `kubectl get endpoints -n mern-notes-app`

## Extension Points

Potential enhancements:
- Add unit and integration tests
- Implement blue/green deployments
- Add log aggregation (ELK stack)
- Set up automated backups
- Implement service mesh (Istio)
- Add API gateway
- Implement canary deployments

## Important Notes for AI Assistant

When working with this codebase:
- Always check if changes affect Docker builds or Kubernetes deployments
- Update documentation when adding new features or changing infrastructure
- Ensure environment variables are properly configured
- Test locally with Docker Compose before deploying
- Follow the existing code style and patterns
- Update Jenkins pipeline if new build steps are needed
- Consider monitoring impact when adding new services

---

**Use this context to help users understand, modify, and extend the CI/CD pipeline.**

