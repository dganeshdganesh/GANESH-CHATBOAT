#!/bin/bash

# 🎯 MASTER DEPLOYMENT ORCHESTRATOR
# Fast deployment to any environment in one command

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }
log_error() { echo -e "${RED}[✗]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[⚠]${NC} $1"; }

echo -e "${CYAN}"
cat << "EOF"
╔══════════════════════════════════════════════════╗
║    🚀 CHATBOT DEPLOYMENT ORCHESTRATOR 🚀        ║
║         Fast & Automated Deployment              ║
╚══════════════════════════════════════════════════╝
EOF
echo -e "${NC}"
echo ""

# ============================================================
# ENVIRONMENT SETUP
# ============================================================
check_environment() {
    log_info "Checking environment..."
    
    # Check Docker
    if ! command -v docker &> /dev/null; then
        log_error "Docker not installed"
        return 1
    fi
    log_success "Docker available"
    
    # Check Docker Compose
    if ! command -v docker-compose &> /dev/null; then
        log_error "Docker Compose not installed"
        return 1
    fi
    log_success "Docker Compose available"
    
    # Check Git
    if ! command -v git &> /dev/null; then
        log_error "Git not installed"
        return 1
    fi
    log_success "Git available"
    
    # Check environment file
    if [ ! -f ".env.prod" ]; then
        log_warning ".env.prod not found"
        if [ -f ".env.prod.template" ]; then
            log_info "Creating .env.prod from template..."
            cp .env.prod.template .env.prod
            log_warning "Please edit .env.prod with your values"
            return 1
        fi
    fi
    
    return 0
}

# ============================================================
# DEPLOYMENT MODES
# ============================================================

deploy_test() {
    log_info "🧪 Running comprehensive tests..."
    echo ""
    bash scripts/test.sh
}

deploy_local() {
    log_info "🐳 Local Docker Compose deployment..."
    echo ""
    
    log_info "Building Docker images..."
    docker-compose -f docker-compose.prod.yml build
    
    log_info "Starting services..."
    docker-compose -f docker-compose.prod.yml up -d
    
    log_info "Waiting for services to be healthy..."
    sleep 10
    
    log_success "Deployment complete! Running health checks..."
    bash scripts/maintain.sh health
    
    echo ""
    log_success "Local deployment successful!"
    echo ""
    echo "Access your application:"
    echo "  Frontend: http://localhost:3000"
    echo "  Backend API: http://localhost:8000"
    echo "  API Docs: http://localhost:8000/docs"
}

deploy_ec2() {
    log_info "☁️  EC2 VPS deployment..."
    echo ""
    
    read -p "Enter EC2 IP or domain: " EC2_HOST
    read -p "Enter SSH key path (e.g., LOWDA.pem): " SSH_KEY
    read -p "Enter SSH username (default: ubuntu): " SSH_USER
    SSH_USER=${SSH_USER:-ubuntu}
    
    log_info "Testing connection to $EC2_HOST..."
    if ! ssh -i "$SSH_KEY" "$SSH_USER@$EC2_HOST" "echo 'OK'" &>/dev/null; then
        log_error "Cannot connect to EC2 instance"
        return 1
    fi
    log_success "SSH connection successful"
    
    log_info "Uploading deployment files..."
    scp -i "$SSH_KEY" -r . "$SSH_USER@$EC2_HOST":/tmp/chatbot-deploy/
    
    log_info "Running deployment script..."
    ssh -i "$SSH_KEY" "$SSH_USER@$EC2_HOST" << 'DEPLOY_CMD'
cd /tmp/chatbot-deploy
bash scripts/deploy.sh
DEPLOY_CMD
    
    log_success "EC2 deployment complete!"
    echo ""
    echo "Access your application: http://$EC2_HOST"
}

deploy_kubernetes() {
    log_info "☸️  Kubernetes deployment..."
    echo ""
    
    bash scripts/setup-k8s.sh
}

deploy_jenkins() {
    log_info "🔧 Jenkins CI/CD setup..."
    echo ""
    
    bash scripts/setup-jenkins.sh
}

deploy_webhosting() {
    log_info "🌐 Cloud hosting deployment..."
    echo ""
    
    bash scripts/deploy-webhosting.sh
}

# ============================================================
# MAIN MENU
# ============================================================
show_menu() {
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo "Select Deployment Method:"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}1.${NC}  🧪 Test Locally (recommended first)"
    echo -e "${CYAN}2.${NC}  🐳 Docker Compose (local machine)"
    echo -e "${CYAN}3.${NC}  ☁️  AWS EC2 VPS"
    echo -e "${CYAN}4.${NC}  ☸️  Kubernetes Cluster"
    echo -e "${CYAN}5.${NC}  🔧 Jenkins CI/CD Setup"
    echo -e "${CYAN}6.${NC}  🌐 Cloud Hosting (Railway/Render/Heroku)"
    echo -e "${CYAN}7.${NC}  📊 View Dashboard"
    echo -e "${CYAN}8.${NC}  🧹 Cleanup (stop all services)"
    echo -e "${CYAN}9.${NC}  ❌ Exit"
    echo ""
}

show_dashboard() {
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo "Deployment Dashboard"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    echo "Services Status:"
    docker-compose -f docker-compose.prod.yml ps 2>/dev/null || echo "No services running"
    
    echo ""
    echo "Docker Stats:"
    docker stats --no-stream 2>/dev/null | head -6 || echo "No containers running"
    
    echo ""
    echo "System Resources:"
    df -h | grep -E "Filesystem|/$" || df -h
}

cleanup() {
    log_warning "Stopping all services..."
    docker-compose -f docker-compose.prod.yml down
    docker system prune -f
    log_success "Cleanup complete"
}

# ============================================================
# MAIN LOOP
# ============================================================
main() {
    # Check environment first
    if ! check_environment; then
        log_error "Environment check failed"
        exit 1
    fi
    
    echo ""
    
    while true; do
        show_menu
        read -p "Enter choice (1-9): " CHOICE
        echo ""
        
        case $CHOICE in
            1) deploy_test ;;
            2) deploy_local ;;
            3) deploy_ec2 ;;
            4) deploy_kubernetes ;;
            5) deploy_jenkins ;;
            6) deploy_webhosting ;;
            7) show_dashboard ;;
            8) cleanup ;;
            9) 
                log_info "Exiting..."
                exit 0
                ;;
            *)
                log_error "Invalid choice"
                ;;
        esac
        
        echo ""
        read -p "Press Enter to continue..."
        clear
    done
}

# Run main
main "$@"
