# CI/CD Pipeline Documentation - MERN Notes App

## Table of Contents
1. [Overview](#overview)
2. [Architecture](#architecture)
3. [DevOps Tools Used](#devops-tools-used)
4. [Prerequisites](#prerequisites)
5. [Step-by-Step Setup Guide](#step-by-step-setup-guide)
6. [Pipeline Workflow](#pipeline-workflow)
7. [Monitoring & Alerts](#monitoring--alerts)
8. [Troubleshooting](#troubleshooting)

---

## Overview

This document provides a comprehensive guide to setting up a complete CI/CD pipeline for the MERN Notes App using modern DevOps tools. The pipeline automates the entire software delivery process from code commit to production deployment.

### Application Stack
- **Frontend**: React.js with Vite
- **Backend**: Node.js with Express.js
- **Database**: MongoDB 7.0
- **Infrastructure**: Kubernetes cluster
- **Monitoring**: Prometheus + Grafana

---

## Architecture

```
┌─────────────┐
│   Git       │ (Version Control)
│ Repository  │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  Jenkins    │ (CI/CD Pipeline)
│   Server    │
└──────┬──────┘
       │
       ├──► Build & Test
       │
       ├──► Docker Build
       │
       └──► Deploy
             │
             ▼
┌─────────────────────────────┐
│   Kubernetes Cluster        │
│  ┌───────────────────────┐  │
│  │  MongoDB Pod          │  │
│  └───────────────────────┘  │
│  ┌───────────────────────┐  │
│  │  Backend Pod (x2)     │  │
│  └───────────────────────┘  │
│  ┌───────────────────────┐  │
│  │  Frontend Pod (x2)    │  │
│  └───────────────────────┘  │
│  ┌───────────────────────┐  │
│  │  Prometheus Pod       │  │
│  └───────────────────────┘  │
│  ┌───────────────────────┐  │
│  │  Grafana Pod          │  │
│  └───────────────────────┘  │
└─────────────────────────────┘
```

---

## DevOps Tools Used

| # | DevOps Tool          | Category                | Purpose                               |
| - | -------------------- | ----------------------- | ------------------------------------- |
| 1 | Git                  | Version Control         | Manage source code                    |
| 2 | Jenkins              | CI/CD                   | Automate build/test/deploy            |
| 3 | Docker               | Containerization        | Package and isolate services          |
| 4 | Docker Compose       | Container Orchestration | Run multi-service app locally         |
| 5 | Kubernetes / Ansible | Deployment Automation   | Manage infrastructure & deployment    |
| 6 | Prometheus + Grafana | Monitoring              | Track system metrics & visualize data |

---

## Prerequisites

### System Requirements
- **OS**: Ubuntu 20.04 LTS or later (for servers)
- **CPU**: Minimum 4 cores
- **RAM**: Minimum 8GB
- **Storage**: Minimum 50GB SSD

### Software Requirements
- **Docker**: Version 24.0 or later
- **Docker Compose**: Version 2.0 or later
- **Kubernetes**: Version 1.28 or later (kubectl, kubeadm, kubelet)
- **Jenkins**: Version 2.400 or later
- **Ansible**: Version 2.14 or later
- **Git**: Version 2.30 or later
- **Node.js**: Version 18.x (for local development)

### Access Requirements
- SSH access to servers
- Root or sudo privileges
- Internet connectivity for package downloads
- Docker Hub account (or private registry)
- GitHub/GitLab repository access

---

## Step-by-Step Setup Guide

### Phase 1: Git Repository Setup

#### Step 1.1: Initialize Git Repository
```bash
cd MERN_Notes_App
git init
git add .
git commit -m "Initial commit: MERN Notes App with CI/CD pipeline"
```

#### Step 1.2: Configure Git User
```bash
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

#### Step 1.3: Create Remote Repository
- Create a new repository on GitHub/GitLab
- Add remote origin:
```bash
git remote add origin https://github.com/yourusername/MERN_Notes_App.git
git branch -M main
git push -u origin main
```

#### Step 1.4: Set up Branch Protection Rules
- Go to repository settings → Branches
- Add rule for `main` branch:
  - Require pull request reviews
  - Require status checks to pass
  - Require branches to be up to date

---

### Phase 2: Docker Setup

#### Step 2.1: Install Docker
```bash
# Update package index
sudo apt-get update

# Install prerequisites
sudo apt-get install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# Add Docker's official GPG key
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

# Set up stable repository
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Install Docker Engine
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# Add your user to docker group
sudo usermod -aG docker $USER
newgrp docker

# Verify installation
docker --version
docker compose version
```

#### Step 2.2: Build Docker Images Locally
```bash
# Navigate to project root
cd MERN_Notes_App

# Build all services
docker compose build

# Verify images
docker images | grep mern-notes
```

#### Step 2.3: Test with Docker Compose
```bash
# Create .env file for docker-compose
cat > .env << EOF
MONGO_ROOT_PASSWORD=your-secure-password
GRAFANA_PASSWORD=your-secure-password
EOF

# Start all services
docker compose up -d

# Check service status
docker compose ps

# View logs
docker compose logs -f

# Test endpoints
curl http://localhost/health
curl http://localhost:3000/health
```

#### Step 2.4: Push Images to Docker Registry
```bash
# Login to Docker Hub
docker login

# Tag images
docker tag mern-notes-backend:latest your-dockerhub-username/mern-notes-backend:latest
docker tag mern-notes-frontend:latest your-dockerhub-username/mern-notes-frontend:latest

# Push images
docker push your-dockerhub-username/mern-notes-backend:latest
docker push your-dockerhub-username/mern-notes-frontend:latest
```

---

### Phase 3: Jenkins Setup

#### Step 3.1: Install Jenkins
```bash
# Add Jenkins repository
curl -fsSL https://pkg.jenkins.io/debian/jenkins.io-2023.key | sudo tee \
  /usr/share/keyrings/jenkins-keyring.asc > /dev/null

echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \
  https://pkg.jenkins.io/debian binary/ | sudo tee \
  /etc/apt/sources.list.d/jenkins.list > /dev/null

# Update packages
sudo apt-get update

# Install Jenkins
sudo apt-get install -y jenkins

# Start Jenkins
sudo systemctl start jenkins
sudo systemctl enable jenkins

# Check status
sudo systemctl status jenkins
```

#### Step 3.2: Initial Jenkins Configuration
1. Access Jenkins: `http://your-server-ip:8080`
2. Get initial admin password:
   ```bash
   sudo cat /var/lib/jenkins/secrets/initialAdminPassword
   ```
3. Install suggested plugins
4. Create admin user
5. Configure Jenkins URL

#### Step 3.3: Install Required Jenkins Plugins
1. Go to **Manage Jenkins** → **Manage Plugins**
2. Install the following plugins:
   - **Pipeline**
   - **Docker Pipeline**
   - **Kubernetes CLI**
   - **Git**
   - **Credentials Binding**
   - **Blue Ocean** (optional, for better UI)

#### Step 3.4: Configure Jenkins Credentials
1. Go to **Manage Jenkins** → **Credentials** → **System** → **Global credentials**
2. Add the following credentials:

   **Docker Registry:**
   - Kind: Username with password
   - ID: `docker-registry`
   - Username: Your Docker Hub username
   - Password: Your Docker Hub password

   **Kubernetes Config:**
   - Kind: Secret file
   - ID: `kubeconfig`
   - File: Upload your kubeconfig file

   **MongoDB Password:**
   - Kind: Secret text
   - ID: `mongo-root-password`
   - Secret: Your MongoDB root password

   **Grafana Password:**
   - Kind: Secret text
   - ID: `grafana-password`
   - Secret: Your Grafana admin password

#### Step 3.5: Configure Jenkins for Docker
```bash
# Add jenkins user to docker group
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins

# Install kubectl for Jenkins
sudo curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
```

#### Step 3.6: Create Jenkins Pipeline
1. Go to **New Item** → **Pipeline**
2. Name: `MERN-Notes-App-Pipeline`
3. Configure:
   - **Definition**: Pipeline script from SCM
   - **SCM**: Git
   - **Repository URL**: Your Git repository URL
   - **Credentials**: Add Git credentials if needed
   - **Branch**: `*/main`
   - **Script Path**: `Jenkinsfile`
4. Save and click **Build Now**

---

### Phase 4: Kubernetes Setup

#### Step 4.1: Set up Kubernetes Cluster (using Ansible)

##### Option A: Using Ansible (Recommended)
```bash
# Install Ansible
sudo apt-get update
sudo apt-get install -y python3-pip
sudo pip3 install ansible

# Install Ansible Galaxy roles
cd MERN_Notes_App/ansible
ansible-galaxy install -r requirements.yml

# Configure inventory
vim inventory.ini
# Update IP addresses for your servers

# Run playbook
ansible-playbook -i inventory.ini site.yml -K
```

##### Option B: Manual Setup
```bash
# On Master Node
sudo kubeadm init --pod-network-cidr=10.244.0.0/16

# Set up kubeconfig
mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config

# Install network plugin (Calico)
kubectl apply -f https://docs.projectcalico.org/manifests/calico.yaml

# Get join command
kubeadm token create --print-join-command

# On Worker Nodes
# Run the join command from master
```

#### Step 4.2: Verify Kubernetes Cluster
```bash
# Check nodes
kubectl get nodes

# Check cluster info
kubectl cluster-info

# Check system pods
kubectl get pods --all-namespaces
```

#### Step 4.3: Deploy Application to Kubernetes
```bash
# Navigate to k8s directory
cd MERN_Notes_App/k8s

# Create namespace
kubectl apply -f namespace.yaml

# Create secrets (update with your passwords)
kubectl create secret generic mern-notes-secrets \
  --from-literal=MONGO_ROOT_PASSWORD='your-secure-password' \
  --from-literal=GRAFANA_ADMIN_PASSWORD='your-secure-password' \
  -n mern-notes-app

# Create configmap
kubectl apply -f configmap.yaml

# Deploy MongoDB
kubectl apply -f mongodb-deployment.yaml

# Wait for MongoDB to be ready
kubectl wait --for=condition=ready pod -l app=mongodb -n mern-notes-app --timeout=300s

# Deploy Backend
kubectl apply -f backend-deployment.yaml

# Deploy Frontend
kubectl apply -f frontend-deployment.yaml

# Deploy Monitoring
kubectl apply -f prometheus-deployment.yaml
kubectl apply -f grafana-deployment.yaml

# Check deployments
kubectl get all -n mern-notes-app
```

#### Step 4.4: Configure Ingress (Optional)
```bash
# Install NGINX Ingress Controller
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/cloud/deploy.yaml

# Update ingress.yaml with your domain
vim k8s/ingress.yaml

# Apply ingress
kubectl apply -f k8s/ingress.yaml
```

---

### Phase 5: Monitoring Setup (Prometheus + Grafana)

#### Step 5.1: Verify Prometheus Deployment
```bash
# Check Prometheus pod
kubectl get pods -n mern-notes-app | grep prometheus

# Port forward to access Prometheus
kubectl port-forward -n mern-notes-app svc/prometheus-service 9090:9090

# Access Prometheus UI
# http://localhost:9090
```

#### Step 5.2: Configure Prometheus
```bash
# Check Prometheus config
kubectl get configmap prometheus-config -n mern-notes-app -o yaml

# Update Prometheus config if needed
kubectl edit configmap prometheus-config -n mern-notes-app

# Reload Prometheus config
curl -X POST http://localhost:9090/-/reload
```

#### Step 5.3: Access Grafana
```bash
# Port forward to access Grafana
kubectl port-forward -n mern-notes-app svc/grafana-service 3001:3000

# Access Grafana UI
# http://localhost:3001
# Default credentials:
# Username: admin
# Password: (from secret)
```

#### Step 5.4: Configure Grafana Dashboard
1. Login to Grafana
2. Go to **Configuration** → **Data Sources**
3. Add Prometheus data source:
   - URL: `http://prometheus-service:9090`
   - Access: Server
4. Go to **Dashboards** → **Import**
5. Upload dashboard JSON from `monitoring/grafana/dashboards/dashboard.json`

---

## Pipeline Workflow

### Automated Pipeline Stages

1. **Checkout**: Fetch code from Git repository
2. **Environment Setup**: Verify Docker, kubectl installations
3. **Lint & Code Quality**: Run linting on frontend and backend
4. **Build**: Build Docker images for frontend and backend
5. **Test**: Run unit tests (if configured)
6. **Security Scan**: Scan Docker images for vulnerabilities
7. **Push to Registry**: Push images to Docker registry (on main branch)
8. **Deploy to Kubernetes**: Deploy updated images to cluster
9. **Integration Test**: Verify deployments are healthy

### Manual Trigger vs Automatic

- **Automatic**: Triggers on push to `main` branch
- **Manual**: Can be triggered manually from Jenkins UI
- **Pull Request**: Runs build and test stages only (no deployment)

---

## Monitoring & Alerts

### Prometheus Metrics Collected

- **System Metrics**: CPU, Memory, Disk, Network
- **Application Metrics**: Request rate, Response time, Error rate
- **Database Metrics**: MongoDB connections, queries
- **Kubernetes Metrics**: Pod status, resource usage

### Grafana Dashboards

- **System Dashboard**: CPU, Memory, Disk usage
- **Application Dashboard**: Request rate, response time, error rate
- **Database Dashboard**: MongoDB performance metrics
- **Kubernetes Dashboard**: Pod status and resource utilization

### Alert Rules

Alerts configured in `monitoring/prometheus/alert_rules.yml`:
- High CPU usage (>80% for 5 minutes)
- High memory usage (>85% for 5 minutes)
- Service down (backend/frontend/MongoDB)
- High response time (>2 seconds)
- High error rate (>5%)
- Low disk space (<15%)

---

## Troubleshooting

### Common Issues

#### Issue 1: Docker Build Fails
```bash
# Check Docker daemon
sudo systemctl status docker

# Check disk space
df -h

# Clean Docker system
docker system prune -a
```

#### Issue 2: Kubernetes Pods Not Starting
```bash
# Check pod status
kubectl get pods -n mern-notes-app

# Check pod logs
kubectl logs <pod-name> -n mern-notes-app

# Describe pod for events
kubectl describe pod <pod-name> -n mern-notes-app

# Check node resources
kubectl top nodes
```

#### Issue 3: Jenkins Pipeline Fails
```bash
# Check Jenkins logs
sudo tail -f /var/log/jenkins/jenkins.log

# Check build console output in Jenkins UI
# Verify credentials are configured correctly
```

#### Issue 4: MongoDB Connection Issues
```bash
# Check MongoDB pod
kubectl get pods -l app=mongodb -n mern-notes-app

# Check MongoDB logs
kubectl logs -l app=mongodb -n mern-notes-app

# Test connection from backend pod
kubectl exec -it <backend-pod> -n mern-notes-app -- bash
# Inside pod: telnet mongodb-service 27017
```

#### Issue 5: Prometheus Not Scraping Metrics
```bash
# Check Prometheus targets
# Go to Prometheus UI → Status → Targets

# Check service endpoints
kubectl get endpoints -n mern-notes-app

# Verify service discovery
kubectl get svc -n mern-notes-app
```

---

## Quick Reference Commands

### Docker Commands
```bash
# Build images
docker compose build

# Start services
docker compose up -d

# View logs
docker compose logs -f

# Stop services
docker compose down

# Clean up
docker system prune -a
```

### Kubernetes Commands
```bash
# Get all resources
kubectl get all -n mern-notes-app

# View logs
kubectl logs -f <pod-name> -n mern-notes-app

# Describe resource
kubectl describe <resource> <name> -n mern-notes-app

# Scale deployment
kubectl scale deployment <deployment-name> --replicas=3 -n mern-notes-app

# Port forward
kubectl port-forward -n mern-notes-app svc/<service-name> <local-port>:<remote-port>

# Apply changes
kubectl apply -f <file.yaml>

# Delete resource
kubectl delete -f <file.yaml>
```

### Ansible Commands
```bash
# Test connectivity
ansible all -i inventory.ini -m ping

# Run playbook
ansible-playbook -i inventory.ini playbooks/common.yml

# Run with specific tags
ansible-playbook -i inventory.ini site.yml --tags docker
```

---

## Security Best Practices

1. **Secrets Management**: Use Kubernetes secrets or external secret management (Vault)
2. **Image Security**: Scan Docker images regularly for vulnerabilities
3. **Network Policies**: Implement Kubernetes network policies to restrict traffic
4. **RBAC**: Use Role-Based Access Control for Kubernetes
5. **SSL/TLS**: Enable HTTPS for all external-facing services
6. **Regular Updates**: Keep all components updated with security patches

---

## Next Steps

1. **Set up CI/CD for Staging Environment**: Create separate pipeline for staging
2. **Implement Blue/Green Deployment**: For zero-downtime deployments
3. **Add Automated Testing**: Unit tests, integration tests, E2E tests
4. **Implement Log Aggregation**: ELK stack or similar
5. **Backup Strategy**: Set up automated backups for MongoDB
6. **Cost Optimization**: Implement resource limits and auto-scaling

---

## Support & Documentation

- **Jenkins Documentation**: https://www.jenkins.io/doc/
- **Kubernetes Documentation**: https://kubernetes.io/docs/
- **Docker Documentation**: https://docs.docker.com/
- **Prometheus Documentation**: https://prometheus.io/docs/
- **Grafana Documentation**: https://grafana.com/docs/
- **Ansible Documentation**: https://docs.ansible.com/

---

**Last Updated**: 2024
**Version**: 1.0

