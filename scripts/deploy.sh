#!/bin/bash

# Production Deployment Script for EC2
# This script deploys the chatbot application to an EC2 instance

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
APP_NAME="chatbot"
REPO_URL="https://github.com/dganeshdganesh/GANESH-CHATBOAT.git"
APP_DIR="/opt/chatbot"
USER="appuser"
DOCKER_COMPOSE_FILE="docker-compose.prod.yml"

# Functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

check_requirements() {
    log_info "Checking system requirements..."
    
    if ! command -v docker &> /dev/null; then
        log_error "Docker is not installed"
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        log_error "Docker Compose is not installed"
    fi
    
    if ! command -v git &> /dev/null; then
        log_error "Git is not installed"
    fi
    
    log_success "All requirements met"
}

setup_directories() {
    log_info "Setting up directories..."
    
    if [ ! -d "$APP_DIR" ]; then
        sudo mkdir -p "$APP_DIR"
    fi
    
    sudo chown -R "$USER:$USER" "$APP_DIR"
    cd "$APP_DIR"
    
    log_success "Directories ready"
}

clone_repo() {
    log_info "Cloning repository..."
    
    if [ -d "$APP_DIR/.git" ]; then
        log_info "Repository already exists, pulling latest changes..."
        cd "$APP_DIR"
        git pull origin main
    else
        git clone "$REPO_URL" "$APP_DIR" || log_error "Failed to clone repository"
    fi
    
    log_success "Repository ready"
}

create_env_file() {
    log_info "Creating environment file..."
    
    ENV_FILE="$APP_DIR/.env.prod"
    
    if [ ! -f "$ENV_FILE" ]; then
        cat > "$ENV_FILE" << 'EOF'
# Database Configuration
DB_NAME=chatbot
DB_USER=postgres
DB_PASSWORD=change_this_secure_password
POSTGRES_PASSWORD=change_this_secure_password

# Redis Configuration
REDIS_PASSWORD=change_this_redis_password

# API Keys
OPENAI_API_KEY=your_openai_api_key_here
JWT_SECRET=your_super_secret_jwt_key_change_this

# Frontend Configuration
VITE_API_URL=https://your-domain.com

# Environment
ENVIRONMENT=production
LOG_LEVEL=info
EOF
        log_warning "Environment file created. Please update $ENV_FILE with your actual values"
    else
        log_info "Environment file already exists"
    fi
}

setup_ssl_certificates() {
    log_info "Setting up SSL certificates..."
    
    SSL_DIR="$APP_DIR/docker/ssl"
    mkdir -p "$SSL_DIR"
    
    if [ ! -f "$SSL_DIR/cert.pem" ] || [ ! -f "$SSL_DIR/key.pem" ]; then
        log_warning "SSL certificates not found. Using self-signed certificates..."
        
        sudo openssl req -x509 -newkey rsa:4096 -nodes \
            -out "$SSL_DIR/cert.pem" -keyout "$SSL_DIR/key.pem" -days 365 \
            -subj "/C=US/ST=State/L=City/O=Organization/CN=chatbot.local" 2>/dev/null
        
        log_warning "Self-signed certificates created. Replace with valid certificates for production!"
    fi
}

build_images() {
    log_info "Building Docker images..."
    
    cd "$APP_DIR"
    
    docker-compose -f "$DOCKER_COMPOSE_FILE" build --no-cache || \
        log_error "Failed to build Docker images"
    
    log_success "Docker images built successfully"
}

start_services() {
    log_info "Starting services..."
    
    cd "$APP_DIR"
    
    docker-compose -f "$DOCKER_COMPOSE_FILE" up -d || \
        log_error "Failed to start services"
    
    log_success "Services started"
}

wait_for_services() {
    log_info "Waiting for services to be healthy..."
    
    MAX_ATTEMPTS=30
    ATTEMPT=0
    
    while [ $ATTEMPT -lt $MAX_ATTEMPTS ]; do
        if curl -f http://localhost:8000/health &> /dev/null; then
            log_success "Backend is healthy"
            return 0
        fi
        
        log_info "Attempt $((ATTEMPT+1))/$MAX_ATTEMPTS: Waiting for backend..."
        sleep 2
        ((ATTEMPT++))
    done
    
    log_error "Services failed to become healthy"
}

setup_firewall() {
    log_info "Configuring firewall..."
    
    # Allow SSH
    sudo ufw allow 22/tcp &>/dev/null || true
    
    # Allow HTTP and HTTPS
    sudo ufw allow 80/tcp &>/dev/null || true
    sudo ufw allow 443/tcp &>/dev/null || true
    
    log_success "Firewall configured"
}

setup_monitoring() {
    log_info "Setting up monitoring..."
    
    # Create a simple health check script
    MONITOR_SCRIPT="$APP_DIR/scripts/health-check.sh"
    mkdir -p "$(dirname "$MONITOR_SCRIPT")"
    
    cat > "$MONITOR_SCRIPT" << 'EOF'
#!/bin/bash
BACKEND_HEALTH=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8000/health)
FRONTEND_HEALTH=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:3000/)

echo "Backend Status: $BACKEND_HEALTH"
echo "Frontend Status: $FRONTEND_HEALTH"

if [ "$BACKEND_HEALTH" != "200" ] || [ "$FRONTEND_HEALTH" != "200" ]; then
    echo "Services are unhealthy!"
    exit 1
fi
EOF
    
    chmod +x "$MONITOR_SCRIPT"
    
    # Add to crontab for periodic health checks
    (crontab -l 2>/dev/null | grep -v "health-check.sh"; echo "*/5 * * * * $MONITOR_SCRIPT >> /var/log/chatbot-health.log 2>&1") | crontab -
    
    log_success "Monitoring set up"
}

setup_log_rotation() {
    log_info "Setting up log rotation..."
    
    cat | sudo tee /etc/logrotate.d/chatbot > /dev/null << 'EOF'
/var/lib/docker/containers/*/*.log
{
    rotate 7
    daily
    compress
    delaycompress
    copytruncate
    missingok
    ifempty
}
EOF
    
    log_success "Log rotation configured"
}

show_status() {
    log_info "Checking deployment status..."
    
    echo ""
    echo "====== Docker Containers ======"
    docker-compose -f "$APP_DIR/$DOCKER_COMPOSE_FILE" ps
    
    echo ""
    echo "====== Service Status ======"
    echo "Backend:  http://localhost:8000"
    echo "Frontend: http://localhost:3000"
    echo "Nginx:    http://localhost or https://localhost"
    
    echo ""
    echo "====== Docker Volumes ======"
    docker volume ls | grep chatbot
    
    echo ""
    echo "====== Network ======"
    docker network ls | grep chatbot
}

main() {
    echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║   Chatbot Production Deployment       ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
    echo ""
    
    check_requirements
    setup_directories
    clone_repo
    create_env_file
    setup_ssl_certificates
    build_images
    start_services
    wait_for_services
    setup_firewall
    setup_monitoring
    setup_log_rotation
    
    echo ""
    show_status
    
    echo ""
    log_success "Deployment completed successfully!"
    echo ""
    echo -e "${YELLOW}Next steps:${NC}"
    echo "1. Update $APP_DIR/.env.prod with your actual credentials"
    echo "2. Configure your domain and SSL certificates"
    echo "3. Set up database backups"
    echo "4. Monitor logs with: docker-compose -f $DOCKER_COMPOSE_FILE logs -f"
}

# Run main function
main "$@"
