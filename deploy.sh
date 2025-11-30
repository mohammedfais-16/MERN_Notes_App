#!/bin/bash

# MERN Notes App - Deployment Script
# This script helps automate the deployment process

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Functions
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if kubectl is installed
check_kubectl() {
    if ! command -v kubectl &> /dev/null; then
        print_error "kubectl is not installed. Please install it first."
        exit 1
    fi
    print_info "kubectl is installed"
}

# Check if Docker is installed
check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install it first."
        exit 1
    fi
    print_info "Docker is installed"
}

# Check Kubernetes cluster connectivity
check_cluster() {
    if ! kubectl cluster-info &> /dev/null; then
        print_error "Cannot connect to Kubernetes cluster. Please configure kubeconfig."
        exit 1
    fi
    print_info "Kubernetes cluster is accessible"
}

# Deploy to Kubernetes
deploy_k8s() {
    local namespace="mern-notes-app"
    
    print_info "Starting Kubernetes deployment..."
    
    # Create namespace
    print_info "Creating namespace..."
    kubectl apply -f k8s/namespace.yaml
    
    # Check if secrets exist, if not prompt for creation
    if ! kubectl get secret mern-notes-secrets -n $namespace &> /dev/null; then
        print_warning "Secrets not found. Creating secrets..."
        read -sp "Enter MongoDB root password: " mongo_pass
        echo
        read -sp "Enter Grafana admin password: " grafana_pass
        echo
        
        kubectl create secret generic mern-notes-secrets \
            --from-literal=MONGO_ROOT_USERNAME='admin' \
            --from-literal=MONGO_ROOT_PASSWORD="$mongo_pass" \
            --from-literal=GRAFANA_ADMIN_PASSWORD="$grafana_pass" \
            -n $namespace
        print_info "Secrets created"
    else
        print_info "Secrets already exist"
    fi
    
    # Apply ConfigMap
    print_info "Applying ConfigMap..."
    kubectl apply -f k8s/configmap.yaml
    
    # Deploy MongoDB
    print_info "Deploying MongoDB..."
    kubectl apply -f k8s/mongodb-deployment.yaml
    
    # Wait for MongoDB to be ready
    print_info "Waiting for MongoDB to be ready..."
    kubectl wait --for=condition=ready pod -l app=mongodb -n $namespace --timeout=300s
    
    # Deploy Backend
    print_info "Deploying Backend..."
    kubectl apply -f k8s/backend-deployment.yaml
    
    # Deploy Frontend
    print_info "Deploying Frontend..."
    kubectl apply -f k8s/frontend-deployment.yaml
    
    # Deploy Monitoring
    print_info "Deploying Monitoring (Prometheus & Grafana)..."
    kubectl apply -f k8s/prometheus-deployment.yaml
    kubectl apply -f k8s/grafana-deployment.yaml
    
    # Wait for deployments
    print_info "Waiting for all deployments to be ready..."
    kubectl wait --for=condition=available --timeout=300s deployment/mongodb-deployment -n $namespace || true
    kubectl wait --for=condition=available --timeout=300s deployment/backend-deployment -n $namespace || true
    kubectl wait --for=condition=available --timeout=300s deployment/frontend-deployment -n $namespace || true
    
    # Display status
    print_info "Deployment completed. Status:"
    kubectl get all -n $namespace
}

# Deploy with Docker Compose
deploy_compose() {
    print_info "Starting Docker Compose deployment..."
    
    # Check if .env file exists
    if [ ! -f .env ]; then
        print_warning ".env file not found. Creating template..."
        cat > .env << EOF
MONGO_ROOT_PASSWORD=admin123
GRAFANA_PASSWORD=admin123
EOF
        print_warning "Please update .env file with secure passwords"
    fi
    
    # Build and start services
    print_info "Building Docker images..."
    docker compose build
    
    print_info "Starting services..."
    docker compose up -d
    
    print_info "Waiting for services to be ready..."
    sleep 10
    
    # Display status
    print_info "Services status:"
    docker compose ps
    
    print_info "Deployment completed!"
    print_info "Frontend: http://localhost"
    print_info "Backend: http://localhost:3000"
    print_info "Prometheus: http://localhost:9090"
    print_info "Grafana: http://localhost:3001"
}

# Main menu
show_menu() {
    echo ""
    echo "=== MERN Notes App Deployment Script ==="
    echo "1. Deploy to Kubernetes"
    echo "2. Deploy with Docker Compose (local)"
    echo "3. Check prerequisites"
    echo "4. View deployment status (K8s)"
    echo "5. View logs (Docker Compose)"
    echo "6. Stop services (Docker Compose)"
    echo "7. Exit"
    echo ""
    read -p "Select an option [1-7]: " choice
}

# View Kubernetes status
view_k8s_status() {
    local namespace="mern-notes-app"
    print_info "Kubernetes deployment status:"
    kubectl get all -n $namespace
    echo ""
    print_info "Pod details:"
    kubectl get pods -n $namespace -o wide
}

# View Docker Compose logs
view_compose_logs() {
    docker compose logs -f
}

# Stop Docker Compose services
stop_compose() {
    print_info "Stopping Docker Compose services..."
    docker compose down
    print_info "Services stopped"
}

# Main execution
main() {
    case "${1:-}" in
        k8s|kubernetes)
            check_kubectl
            check_cluster
            deploy_k8s
            ;;
        compose|docker)
            check_docker
            deploy_compose
            ;;
        status)
            check_kubectl
            view_k8s_status
            ;;
        logs)
            view_compose_logs
            ;;
        stop)
            stop_compose
            ;;
        check)
            check_docker
            check_kubectl
            check_cluster
            print_info "All prerequisites are met!"
            ;;
        *)
            # Interactive mode
            while true; do
                show_menu
                case $choice in
                    1)
                        check_kubectl
                        check_cluster
                        deploy_k8s
                        ;;
                    2)
                        check_docker
                        deploy_compose
                        ;;
                    3)
                        check_docker
                        check_kubectl
                        check_cluster || true
                        ;;
                    4)
                        check_kubectl
                        view_k8s_status
                        ;;
                    5)
                        view_compose_logs
                        ;;
                    6)
                        stop_compose
                        ;;
                    7)
                        print_info "Exiting..."
                        exit 0
                        ;;
                    *)
                        print_error "Invalid option. Please try again."
                        ;;
                esac
                read -p "Press Enter to continue..."
            done
            ;;
    esac
}

# Run main function
main "$@"

