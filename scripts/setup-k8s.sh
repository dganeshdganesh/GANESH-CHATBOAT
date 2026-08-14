#!/bin/bash

# ⚡ KUBERNETES OPTIMIZATION & VERIFICATION SCRIPT
# Verify, optimize, and deploy K8s manifests

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }
log_error() { echo -e "${RED}[✗]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[⚠]${NC} $1"; }

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Kubernetes Deployment Optimizer      ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""

# Check kubectl
if ! command -v kubectl &> /dev/null; then
    log_error "kubectl not installed"
    exit 1
fi
log_success "kubectl installed"

# ============================================================
# CLUSTER CONNECTION
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "Cluster Connection"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

log_info "Checking cluster connection..."
if kubectl cluster-info &>/dev/null; then
    log_success "Connected to Kubernetes cluster"
    kubectl cluster-info
else
    log_error "Cannot connect to Kubernetes cluster"
    log_info "Set KUBECONFIG or configure kubectl"
    exit 1
fi

echo ""

# ============================================================
# MANIFEST VALIDATION
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "Manifest Validation"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

log_info "Validating Kubernetes manifests..."
if kubectl apply -f k8s/deployment.yaml --dry-run=client &>/dev/null; then
    log_success "Manifests are valid"
else
    log_error "Manifest validation failed"
    exit 1
fi

echo ""

# ============================================================
# PRE-DEPLOYMENT CHECKS
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "Pre-Deployment Checks"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Check node availability
log_info "Checking available nodes..."
NODE_COUNT=$(kubectl get nodes --no-headers | wc -l)
echo "Available nodes: $NODE_COUNT"
if [ "$NODE_COUNT" -ge 1 ]; then
    log_success "Nodes available"
    kubectl get nodes
else
    log_error "No nodes available"
    exit 1
fi

echo ""

# Check storage classes
log_info "Checking storage classes..."
kubectl get storageclass || log_warning "No storage classes found"

echo ""

# Check ingress controller
log_info "Checking ingress controller..."
if kubectl get ingressclass &>/dev/null; then
    log_success "Ingress controller available"
    kubectl get ingressclass
else
    log_warning "No ingress controller found"
    log_info "Install: kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml"
fi

echo ""

# ============================================================
# IMAGE VERIFICATION
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "Image Configuration"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

log_warning "Important: Update Docker image registry in k8s/deployment.yaml"
echo ""
echo "Find and replace:"
echo "  FROM: your-registry/chatbot-backend:latest"
echo "  TO:   your-actual-registry.com/chatbot-backend:latest"
echo ""

read -p "Enter your Docker registry (e.g., docker.io/yourname or gcr.io/project): " REGISTRY

if [ -z "$REGISTRY" ]; then
    log_warning "Skipping registry update"
else
    log_info "Updating registry to: $REGISTRY"
    sed -i "s|your-registry|$REGISTRY|g" k8s/deployment.yaml
    log_success "Registry updated"
fi

echo ""

# ============================================================
# DEPLOYMENT DECISION
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "Deployment Options"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

echo "1. Deploy to Kubernetes (full production)"
echo "2. Deploy with Let's Encrypt SSL"
echo "3. Deploy with monitoring (Prometheus)"
echo "4. View deployment preview"
echo "5. Exit"
echo ""

read -p "Select option (1-5): " DEPLOY_CHOICE

case $DEPLOY_CHOICE in
    1)
        log_info "Deploying to Kubernetes..."
        kubectl apply -f k8s/deployment.yaml
        
        log_success "Deployment submitted"
        echo ""
        echo "Monitor deployment:"
        echo "  kubectl get pods -n chatbot -w"
        echo ""
        echo "Get service info:"
        echo "  kubectl get svc -n chatbot"
        ;;
        
    2)
        log_info "Setting up Let's Encrypt SSL..."
        
        # Check cert-manager
        if ! kubectl get ns cert-manager &>/dev/null; then
            log_info "Installing cert-manager..."
            kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.13.0/cert-manager.yaml
            sleep 10
        fi
        
        # Create ClusterIssuer
        cat << 'EOF' | kubectl apply -f -
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: letsencrypt-prod
spec:
  acme:
    server: https://acme-v02.api.letsencrypt.org/directory
    email: admin@example.com
    privateKeySecretRef:
      name: letsencrypt-prod
    solvers:
    - http01:
        ingress:
          class: nginx
EOF
        
        log_success "Let's Encrypt configured"
        log_info "Update domain in k8s/deployment.yaml and redeploy"
        ;;
        
    3)
        log_info "Setting up Prometheus monitoring..."
        
        # Add Prometheus Helm repo
        helm repo add prometheus-community https://prometheus-community.github.io/helm-charts || true
        helm repo update
        
        # Install kube-prometheus-stack
        log_info "Installing kube-prometheus-stack..."
        helm install monitoring prometheus-community/kube-prometheus-stack \
            --namespace monitoring --create-namespace \
            --set prometheus.prometheusSpec.serviceMonitorSelectorNilUsesHelmValues=false \
            --set grafana.adminPassword=admin
        
        log_success "Monitoring installed"
        log_info "Access Grafana: kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80"
        log_info "Access Prometheus: kubectl port-forward -n monitoring svc/monitoring-prometheus 9090:9090"
        ;;
        
    4)
        log_info "Deployment Preview:"
        echo ""
        kubectl apply -f k8s/deployment.yaml --dry-run=client -o yaml | head -100
        echo "..."
        ;;
        
    5)
        log_info "Exiting"
        exit 0
        ;;
        
    *)
        log_error "Invalid option"
        exit 1
        ;;
esac

echo ""

# ============================================================
# WAIT FOR DEPLOYMENT
# ============================================================
if [ "$DEPLOY_CHOICE" = "1" ] || [ "$DEPLOY_CHOICE" = "2" ]; then
    log_info "Waiting for deployment to be ready..."
    kubectl wait --for=condition=available --timeout=300s \
        deployment/backend -n chatbot || true
    
    echo ""
    
    # Show deployment status
    log_info "Deployment Status:"
    kubectl get deployments -n chatbot
    
    echo ""
    
    log_info "Pod Status:"
    kubectl get pods -n chatbot
    
    echo ""
    
    log_info "Service Information:"
    kubectl get svc -n chatbot
    
    echo ""
    
    # Get ingress info
    log_info "Ingress Status:"
    kubectl get ingress -n chatbot
    
    echo ""
    
    # Get logs
    log_info "Sample Backend Logs:"
    kubectl logs -n chatbot -l app=backend --tail=20 --all-containers=true | head -20
fi

echo ""
echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║   ✅ Kubernetes Setup Complete!        ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
echo ""

echo "Useful Commands:"
echo "  kubectl get pods -n chatbot -w                # Watch pods"
echo "  kubectl logs -n chatbot -l app=backend -f    # Stream backend logs"
echo "  kubectl describe pod <pod-name> -n chatbot   # Pod details"
echo "  kubectl scale deployment backend --replicas=5 -n chatbot  # Scale"
echo "  kubectl rollout status deployment/backend -n chatbot      # Rollout status"
echo ""
