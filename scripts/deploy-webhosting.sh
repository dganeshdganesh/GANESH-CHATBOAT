#!/bin/bash

# 🌐 WEBHOSTING DEPLOYMENT SCRIPT
# Deploy to popular web hosting platforms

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

show_providers() {
    echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║   Webhosting Deployment Providers      ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${CYAN}1.${NC} AWS EC2 (VPS)"
    echo -e "${CYAN}2.${NC} Railway.app"
    echo -e "${CYAN}3.${NC} Render"
    echo -e "${CYAN}4.${NC} Heroku"
    echo -e "${CYAN}5.${NC} DigitalOcean"
    echo -e "${CYAN}6.${NC} Linode"
    echo -e "${CYAN}7.${NC} Docker Hub + VPS"
    echo ""
}

# ============================================================
# AWS EC2 DEPLOYMENT
# ============================================================
deploy_aws_ec2() {
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo "AWS EC2 Deployment"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    read -p "Enter EC2 instance public IP: " EC2_IP
    read -p "Enter EC2 SSH key path (e.g., LOWDA.pem): " SSH_KEY
    read -p "Enter EC2 username (default: ubuntu): " SSH_USER
    SSH_USER=${SSH_USER:-ubuntu}
    
    log_info "Testing SSH connection..."
    if ssh -i "$SSH_KEY" "$SSH_USER@$EC2_IP" "echo 'SSH OK'" &>/dev/null; then
        log_success "SSH connection successful"
    else
        log_error "Cannot connect to EC2 instance"
        return 1
    fi
    
    log_info "Deploying to EC2..."
    
    # Copy deployment script
    scp -i "$SSH_KEY" scripts/deploy.sh "$SSH_USER@$EC2_IP:/tmp/" || return 1
    
    # Copy Docker Compose file
    scp -i "$SSH_KEY" docker-compose.prod.yml "$SSH_USER@$EC2_IP:/tmp/" || return 1
    
    # Copy env template
    scp -i "$SSH_KEY" .env.prod.template "$SSH_USER@$EC2_IP:/tmp/" || return 1
    
    # Run deployment
    ssh -i "$SSH_KEY" "$SSH_USER@$EC2_IP" 'bash /tmp/deploy.sh'
    
    log_success "EC2 deployment completed"
    echo ""
    echo "Access your application at: http://$EC2_IP"
}

# ============================================================
# RAILWAY.APP DEPLOYMENT
# ============================================================
deploy_railway() {
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo "Railway.app Deployment"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    # Check Railway CLI
    if ! command -v railway &> /dev/null; then
        log_info "Installing Railway CLI..."
        npm install -g @railway/cli
    fi
    
    log_info "Logging into Railway..."
    railway login
    
    log_info "Initializing Railway project..."
    railway init
    
    log_info "Adding services..."
    
    # Add PostgreSQL
    railway add postgres
    
    # Add Redis
    railway add redis
    
    log_info "Deploying application..."
    railway deploy
    
    log_success "Railway.app deployment completed"
    railway open
}

# ============================================================
# RENDER DEPLOYMENT
# ============================================================
deploy_render() {
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo "Render.com Deployment"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    cat > render.yaml << 'EOF'
services:
  - type: web
    name: chatbot-api
    env: docker
    dockerfilePath: ./docker/Dockerfile.backend.prod
    envVars:
      - key: DATABASE_URL
        scope: run
        value: postgresql://...
      - key: OPENAI_API_KEY
        scope: run
        sync: false
    plan: starter
    numInstances: 1
    healthCheckPath: /health

  - type: web
    name: chatbot-frontend
    env: docker
    dockerfilePath: ./docker/Dockerfile.frontend.prod
    staticSite:
      buildCommand: npm run build
      publishPath: dist
    plan: free
    numInstances: 1

  - type: pserv
    name: postgres
    env: docker
    dockerfilePath: ./postgres.Dockerfile
    plan: starter

databases:
  - name: chatbot-db
    databaseName: chatbot
    user: postgres
EOF
    
    log_info "Render configuration created: render.yaml"
    log_info "Push to GitHub and connect to Render dashboard"
    log_info "Visit: https://render.com"
    
    log_success "Render.com deployment instructions saved"
}

# ============================================================
# HEROKU DEPLOYMENT
# ============================================================
deploy_heroku() {
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo "Heroku Deployment"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    # Check Heroku CLI
    if ! command -v heroku &> /dev/null; then
        log_info "Installing Heroku CLI..."
        npm install -g heroku
    fi
    
    log_info "Logging into Heroku..."
    heroku login
    
    read -p "Enter Heroku app name: " HEROKU_APP
    
    log_info "Creating Heroku app..."
    heroku create "$HEROKU_APP" || true
    
    log_info "Adding PostgreSQL addon..."
    heroku addons:create heroku-postgresql:hobby-dev -a "$HEROKU_APP"
    
    log_info "Adding Redis addon..."
    heroku addons:create heroku-redis:premium-0 -a "$HEROKU_APP"
    
    log_info "Setting environment variables..."
    heroku config:set OPENAI_API_KEY="your_key" -a "$HEROKU_APP"
    heroku config:set JWT_SECRET="your_secret" -a "$HEROKU_APP"
    
    log_info "Deploying to Heroku..."
    git push heroku main
    
    log_success "Heroku deployment completed"
    heroku open -a "$HEROKU_APP"
}

# ============================================================
# DIGITALOCEAN DEPLOYMENT
# ============================================================
deploy_digitalocean() {
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo "DigitalOcean Deployment"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    read -p "Enter DigitalOcean Droplet IP: " DO_IP
    read -p "Enter SSH key path: " SSH_KEY
    
    log_info "Testing connection..."
    if ssh -i "$SSH_KEY" root@"$DO_IP" "echo 'OK'" &>/dev/null; then
        log_success "Connection successful"
    else
        log_error "Cannot connect to Droplet"
        return 1
    fi
    
    log_info "Deploying to DigitalOcean..."
    
    # Copy files
    scp -i "$SSH_KEY" -r . root@"$DO_IP":/opt/chatbot/
    
    # Run deployment
    ssh -i "$SSH_KEY" root@"$DO_IP" << 'DEPLOY'
cd /opt/chatbot
bash scripts/deploy.sh
DEPLOY
    
    log_success "DigitalOcean deployment completed"
}

# ============================================================
# MAIN MENU
# ============================================================
main() {
    show_providers
    
    read -p "Select deployment option (1-7): " CHOICE
    
    case $CHOICE in
        1) deploy_aws_ec2 ;;
        2) deploy_railway ;;
        3) deploy_render ;;
        4) deploy_heroku ;;
        5) deploy_digitalocean ;;
        6) 
            log_info "Linode: Use similar approach to DigitalOcean"
            log_info "1. Create Linode instance"
            log_info "2. SSH into instance"
            log_info "3. Run: bash scripts/deploy.sh"
            ;;
        7)
            log_info "Docker Hub + VPS approach:"
            log_info "1. Push images to Docker Hub"
            log_info "2. SSH into VPS"
            log_info "3. Pull and run with docker-compose"
            ;;
        *)
            log_error "Invalid option"
            ;;
    esac
}

# Run main
main "$@"
