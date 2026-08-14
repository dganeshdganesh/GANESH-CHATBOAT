#!/bin/bash

# Kubernetes Deployment Script
# Deploy to Kubernetes cluster

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

check_kubectl() {
    log_info "Checking kubectl..."
    if ! command -v kubectl &> /dev/null; then
        log_error "kubectl is not installed"
    fi
    log_success "kubectl found"
}

check_cluster_connection() {
    log_info "Checking cluster connection..."
    if ! kubectl cluster-info &>/dev/null; then
        log_error "Cannot connect to Kubernetes cluster"
    fi
    log_success "Connected to cluster"
}

create_namespace() {
    log_info "Creating namespace..."
    kubectl create namespace chatbot --dry-run=client -o yaml | kubectl apply -f -
    log_success "Namespace ready"
}

deploy_manifests() {
    log_info "Deploying Kubernetes manifests..."
    
    kubectl apply -f k8s/deployment.yaml || log_error "Failed to deploy manifests"
    
    log_success "Manifests deployed"
}

wait_for_deployment() {
    log_info "Waiting for deployments to be ready..."
    
    kubectl rollout status deployment/backend -n chatbot --timeout=5m || log_error "Backend deployment failed"
    kubectl rollout status deployment/frontend -n chatbot --timeout=5m || log_error "Frontend deployment failed"
    
    log_success "All deployments are ready"
}

show_services() {
    log_info "Service Information:"
    kubectl get services -n chatbot
    kubectl get ingress -n chatbot
}

main() {
    echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║   Kubernetes Deployment                ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
    echo ""
    
    check_kubectl
    check_cluster_connection
    create_namespace
    deploy_manifests
    wait_for_deployment
    show_services
    
    log_success "Kubernetes deployment completed!"
}

main "$@"
