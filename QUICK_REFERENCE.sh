#!/bin/bash

# Quick Reference - Common Deployment Commands
# Copy and paste these commands as needed

echo "╔════════════════════════════════════════════════════════════╗"
echo "║           Chatbot Deployment - Quick Reference             ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# ============================================================
# INITIAL SETUP
# ============================================================
echo "📦 INITIAL SETUP"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "# Clone repository"
echo "git clone https://github.com/dganeshdganesh/GANESH-CHATBOAT.git && cd GANESH-CHATBOAT"
echo ""

echo "# Copy environment template"
echo "cp .env.prod.template .env.prod"
echo "nano .env.prod  # Edit with your values"
echo ""

echo "# Make scripts executable"
echo "chmod +x scripts/*.sh"
echo ""

# ============================================================
# DOCKER COMPOSE COMMANDS
# ============================================================
echo ""
echo "🐳 DOCKER COMPOSE"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "# Build images"
echo "docker-compose -f docker-compose.prod.yml build"
echo ""

echo "# Start all services"
echo "docker-compose -f docker-compose.prod.yml up -d"
echo ""

echo "# Stop all services"
echo "docker-compose -f docker-compose.prod.yml down"
echo ""

echo "# View logs (all services)"
echo "docker-compose -f docker-compose.prod.yml logs -f"
echo ""

echo "# View logs (specific service)"
echo "docker-compose -f docker-compose.prod.yml logs -f backend"
echo ""

echo "# List running containers"
echo "docker-compose -f docker-compose.prod.yml ps"
echo ""

echo "# Restart services"
echo "docker-compose -f docker-compose.prod.yml restart"
echo ""

echo "# Remove containers and volumes"
echo "docker-compose -f docker-compose.prod.yml down -v"
echo ""

# ============================================================
# MAINTENANCE SCRIPTS
# ============================================================
echo ""
echo "🔧 MAINTENANCE SCRIPTS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "# View service status"
echo "bash scripts/maintain.sh status"
echo ""

echo "# Health check"
echo "bash scripts/maintain.sh health"
echo ""

echo "# View logs"
echo "bash scripts/maintain.sh logs backend"
echo ""

echo "# Restart services"
echo "bash scripts/maintain.sh restart backend"
echo ""

echo "# Backup database"
echo "bash scripts/backup.sh"
echo ""

echo "# Restore database"
echo "bash scripts/maintain.sh restore backups/database_backup_*.sql.gz"
echo ""

echo "# Scale backend to N replicas"
echo "bash scripts/maintain.sh scale backend 5"
echo ""

echo "# Update services"
echo "bash scripts/maintain.sh update"
echo ""

echo "# Clean Docker resources"
echo "bash scripts/maintain.sh clean"
echo ""

# ============================================================
# AUTOMATED DEPLOYMENT
# ============================================================
echo ""
echo "🚀 AUTOMATED DEPLOYMENT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "# Full deployment to EC2"
echo "bash scripts/deploy.sh"
echo ""

echo "# Kubernetes deployment"
echo "bash scripts/deploy-k8s.sh"
echo ""

# ============================================================
# KUBERNETES COMMANDS
# ============================================================
echo ""
echo "☸️  KUBERNETES"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "# Get pods"
echo "kubectl get pods -n chatbot"
echo ""

echo "# Get services"
echo "kubectl get services -n chatbot"
echo ""

echo "# Get ingress"
echo "kubectl get ingress -n chatbot"
echo ""

echo "# View pod logs"
echo "kubectl logs -f pod/backend-xxxxx -n chatbot"
echo ""

echo "# Deploy manifests"
echo "kubectl apply -f k8s/deployment.yaml"
echo ""

echo "# Scale deployment"
echo "kubectl scale deployment backend --replicas=5 -n chatbot"
echo ""

echo "# Restart deployment"
echo "kubectl rollout restart deployment/backend -n chatbot"
echo ""

echo "# View rollout status"
echo "kubectl rollout status deployment/backend -n chatbot"
echo ""

echo "# Undo rollout"
echo "kubectl rollout undo deployment/backend -n chatbot"
echo ""

# ============================================================
# DATABASE COMMANDS
# ============================================================
echo ""
echo "🗄️  DATABASE"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "# Connect to database"
echo "docker exec -it chatbot-postgres psql -U postgres -d chatbot"
echo ""

echo "# Backup database"
echo "docker exec chatbot-postgres pg_dump -U postgres chatbot > backup.sql"
echo ""

echo "# Restore database"
echo "cat backup.sql | docker exec -i chatbot-postgres psql -U postgres -d chatbot"
echo ""

echo "# Create database dump (compressed)"
echo "docker exec chatbot-postgres pg_dump -U postgres chatbot | gzip > backup.sql.gz"
echo ""

# ============================================================
# REDIS COMMANDS
# ============================================================
echo ""
echo "💾 REDIS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "# Connect to Redis"
echo "docker exec -it chatbot-redis redis-cli -a redis_password"
echo ""

echo "# Check Redis info"
echo "docker exec chatbot-redis redis-cli -a redis_password INFO"
echo ""

echo "# Flush Redis"
echo "docker exec chatbot-redis redis-cli -a redis_password FLUSHALL"
echo ""

# ============================================================
# MONITORING & DEBUGGING
# ============================================================
echo ""
echo "📊 MONITORING & DEBUGGING"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "# Docker stats"
echo "docker stats"
echo ""

echo "# View specific container logs"
echo "docker logs -f chatbot-backend"
echo ""

echo "# Inspect container"
echo "docker inspect chatbot-backend"
echo ""

echo "# Execute command in container"
echo "docker exec -it chatbot-backend bash"
echo ""

echo "# Network inspection"
echo "docker network inspect chatbot-network"
echo ""

echo "# List volumes"
echo "docker volume ls | grep chatbot"
echo ""

# ============================================================
# NGINX COMMANDS
# ============================================================
echo ""
echo "🌐 NGINX"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "# Check Nginx configuration"
echo "docker exec chatbot-nginx nginx -t"
echo ""

echo "# Reload Nginx"
echo "docker exec chatbot-nginx nginx -s reload"
echo ""

echo "# View access logs"
echo "docker exec chatbot-nginx tail -f /var/log/nginx/access.log"
echo ""

echo "# View error logs"
echo "docker exec chatbot-nginx tail -f /var/log/nginx/error.log"
echo ""

# ============================================================
# SSL/TLS COMMANDS
# ============================================================
echo ""
echo "🔒 SSL/TLS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "# Generate self-signed certificate"
echo "openssl req -x509 -newkey rsa:4096 -nodes -out docker/ssl/cert.pem -keyout docker/ssl/key.pem -days 365"
echo ""

echo "# Check certificate expiry"
echo "openssl x509 -in docker/ssl/cert.pem -noout -dates"
echo ""

echo "# Renew Let's Encrypt certificate"
echo "sudo certbot renew --force-renewal"
echo ""

echo "# Copy Let's Encrypt cert to Docker"
echo "sudo cp /etc/letsencrypt/live/domain.com/fullchain.pem docker/ssl/cert.pem"
echo "sudo cp /etc/letsencrypt/live/domain.com/privkey.pem docker/ssl/key.pem"
echo ""

# ============================================================
# GIT COMMANDS
# ============================================================
echo ""
echo "📝 GIT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "# Check status"
echo "git status"
echo ""

echo "# Pull latest changes"
echo "git pull origin main"
echo ""

echo "# View recent commits"
echo "git log --oneline -n 10"
echo ""

echo "# Check git branch"
echo "git branch"
echo ""

# ============================================================
# SYSTEM COMMANDS
# ============================================================
echo ""
echo "🖥️  SYSTEM"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "# Check disk usage"
echo "df -h"
echo ""

echo "# Check memory usage"
echo "free -h"
echo ""

echo "# Check CPU usage"
echo "top"
echo ""

echo "# View network connections"
echo "netstat -tulpn | grep -E ':80|:443|:8000|:3000|:5432|:6379'"
echo ""

echo "# Check system logs"
echo "sudo journalctl -xe"
echo ""

# ============================================================
# JENKINS COMMANDS
# ============================================================
echo ""
echo "⚙️  JENKINS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo "# Get Jenkins initial password"
echo "docker logs jenkins | grep 'This may also be found' -A 2"
echo ""

echo "# Restart Jenkins"
echo "docker restart jenkins"
echo ""

echo "# View Jenkins logs"
echo "docker logs -f jenkins"
echo ""

# ============================================================
# USEFUL ALIASES
# ============================================================
echo ""
echo "📌 USEFUL ALIASES (Add to ~/.bashrc or ~/.zshrc)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

cat << 'EOF'

# Add these to your shell profile for quick access:

alias cb-status='bash scripts/maintain.sh status'
alias cb-logs='docker-compose -f docker-compose.prod.yml logs -f'
alias cb-logs-backend='docker-compose -f docker-compose.prod.yml logs -f backend'
alias cb-logs-frontend='docker-compose -f docker-compose.prod.yml logs -f frontend'
alias cb-restart='docker-compose -f docker-compose.prod.yml restart'
alias cb-up='docker-compose -f docker-compose.prod.yml up -d'
alias cb-down='docker-compose -f docker-compose.prod.yml down'
alias cb-health='bash scripts/maintain.sh health'
alias cb-backup='bash scripts/backup.sh'
alias cb-db='docker exec -it chatbot-postgres psql -U postgres -d chatbot'

EOF

echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║                   🎉 Ready to Deploy! 🎉                   ║"
echo "║  See DEPLOYMENT.md for detailed instructions               ║"
echo "║  See DEPLOYMENT_CHECKLIST.md before going live             ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
