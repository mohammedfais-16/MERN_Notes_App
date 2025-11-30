# MERN Notes App

A simple MERN (MongoDB, Express.js, React, Node.js) notes app for managing your notes with a complete CI/CD pipeline implementation.

## Introduction

This MERN Notes App is designed to help you manage and organize your notes efficiently. It uses a modern tech stack to provide a seamless user experience. The project includes a comprehensive CI/CD pipeline using industry-standard DevOps tools.

## Features

- ✅ Full-stack MERN application
- ✅ Complete CI/CD pipeline with Jenkins
- ✅ Docker containerization for all services
- ✅ Kubernetes deployment manifests
- ✅ Infrastructure automation with Ansible
- ✅ Monitoring with Prometheus and Grafana
- ✅ Automated testing and security scanning
- ✅ Scalable and production-ready architecture

## CI/CD Pipeline Overview

This project implements a complete DevOps pipeline using:

| Tool | Purpose |
|------|---------|
| Git | Version control and source code management |
| Jenkins | CI/CD automation (build, test, deploy) |
| Docker | Containerization of services |
| Docker Compose | Local multi-container orchestration |
| Kubernetes | Production container orchestration |
| Ansible | Infrastructure automation |
| Prometheus | Metrics collection and monitoring |
| Grafana | Visualization and dashboards |

## Quick Start

### Option 1: Local Development (Traditional)

#### Prerequisites

- Node.js: Make sure you have Node.js installed. You can download it from [nodejs.org](https://nodejs.org/).
- MongoDB: You will need a MongoDB instance. You can set up one locally or use a cloud-hosted solution like [MongoDB Atlas](https://www.mongodb.com/cloud/atlas).

## Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/atanu3000/MERN_Notes_App.git
   ```
2. Navigate to the repository

    ```bash
    cd MERN_Notes_App
    ```
3. Install server dependencies
    ```bash
    cd server
    npm i
    ```
4. Install frontend dependencies
    ```bash
    cd ../frontend
    npm i
    ```
## Usage

1. Setup your MongoDB connection by creating the `.env` file in your `server` directory with your MongoDB URL
   
    ```bash
    cd ../server
    echo 'dbURL="your_mongodb_uri_here"' > .env
    ```
3. Start the server
    ```bash
   npm run dev
   ```
4. Start the frontend (in a separate terminal)
    ```bash
    cd frontend
    npm run dev
    ```

### Option 2: Docker Compose (Recommended)

Deploy the entire stack locally with Docker Compose:

```bash
# Create environment file
cat > .env << EOF
MONGO_ROOT_PASSWORD=your-secure-password
GRAFANA_PASSWORD=your-secure-password
EOF

# Build and start all services
docker compose up -d

# Check service status
docker compose ps

# View logs
docker compose logs -f

# Access services
# Frontend: http://localhost
# Backend API: http://localhost:3000
# Prometheus: http://localhost:9090
# Grafana: http://localhost:3001
```

### Option 3: Kubernetes Deployment

Deploy to a Kubernetes cluster:

```bash
# See detailed instructions in CI_CD_PIPELINE.md
kubectl apply -f k8s/
```

## Documentation

- **[CI/CD Pipeline Guide](./CI_CD_PIPELINE.md)** - Complete step-by-step setup guide
- **[Quick Start Guide](./QUICK_START.md)** - Quick reference for common tasks
- **[Cursor.ai Prompt](./CURSOR_AI_PROMPT.md)** - AI assistant context documentation

## Project Structure

```
MERN_Notes_App/
├── frontend/              # React frontend application
├── server/                # Node.js/Express backend API
├── k8s/                   # Kubernetes deployment manifests
├── ansible/               # Ansible playbooks for automation
├── monitoring/            # Prometheus & Grafana configurations
├── Jenkinsfile           # Jenkins CI/CD pipeline definition
├── docker-compose.yml    # Docker Compose configuration
├── deploy.sh             # Deployment automation script
└── CI_CD_PIPELINE.md     # Comprehensive documentation
```

## Architecture

```
┌─────────────┐
│   Git       │
│ Repository  │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  Jenkins    │
│   Pipeline  │
└──────┬──────┘
       │
       ├──► Build & Test
       │
       └──► Deploy to Kubernetes
             │
             ▼
┌─────────────────────────────┐
│  Kubernetes Cluster        │
│  - MongoDB                  │
│  - Backend API (Scalable)   │
│  - Frontend (Scalable)      │
│  - Prometheus (Monitoring)  │
│  - Grafana (Dashboards)     │
└─────────────────────────────┘
```

## Monitoring

The application includes comprehensive monitoring:

- **Prometheus**: Collects metrics from all services
- **Grafana**: Pre-configured dashboards for visualization
- **Alert Rules**: Automated alerts for critical issues

Access monitoring:
- Prometheus: `http://localhost:9090` (or LoadBalancer IP)
- Grafana: `http://localhost:3001` (or LoadBalancer IP)

## CI/CD Pipeline Stages

1. **Checkout**: Fetch code from Git
2. **Lint**: Code quality checks
3. **Build**: Create Docker images
4. **Test**: Run automated tests
5. **Security Scan**: Vulnerability scanning
6. **Deploy**: Push to registry and deploy to Kubernetes
7. **Verify**: Health checks and integration tests

## Contributing

1. Create a feature branch: `git checkout -b feature/new-feature`
2. Make your changes
3. Test locally with Docker Compose
4. Commit and push: `git push origin feature/new-feature`
5. Create a Pull Request

The Jenkins pipeline will automatically test your changes.

## Support

For detailed setup instructions, troubleshooting, and best practices, see:
- [CI/CD Pipeline Documentation](./CI_CD_PIPELINE.md)
- [Quick Start Guide](./QUICK_START.md)

## License

See [LICENSE](./LICENSE) file for details.
