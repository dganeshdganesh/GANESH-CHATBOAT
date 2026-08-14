#!/bin/bash

# Maintenance and troubleshooting script

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

DOCKER_COMPOSE_FILE="docker-compose.prod.yml"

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
}

show_logs() {
    log_info "Showing application logs..."
    docker-compose -f "$DOCKER_COMPOSE_FILE" logs -f "$1"
}

restart_services() {
    log_info "Restarting services..."
    docker-compose -f "$DOCKER_COMPOSE_FILE" restart "$1"
    log_success "Services restarted"
}

show_status() {
    log_info "Current service status:"
    docker-compose -f "$DOCKER_COMPOSE_FILE" ps
    echo ""
    log_info "Disk usage:"
    docker system df
    echo ""
    log_info "Memory usage:"
    docker stats --no-stream
}

clean_docker() {
    log_warning "Cleaning unused Docker resources..."
    docker system prune -f
    log_success "Docker cleanup completed"
}

backup_database() {
    log_info "Starting database backup..."
    bash scripts/backup.sh
}

restore_database() {
    if [ -z "$1" ]; then
        log_error "Backup file not specified. Usage: $0 restore <backup_file>"
    fi
    
    if [ ! -f "$1" ]; then
        log_error "Backup file not found: $1"
    fi
    
    log_warning "Restoring database from: $1"
    gunzip -c "$1" | docker exec -i chatbot-postgres psql -U postgres -d chatbot
    log_success "Database restore completed"
}

update_services() {
    log_info "Updating services..."
    docker-compose -f "$DOCKER_COMPOSE_FILE" pull
    docker-compose -f "$DOCKER_COMPOSE_FILE" up -d
    log_success "Services updated"
}

health_check() {
    log_info "Performing health checks..."
    
    echo ""
    echo "Backend Health:"
    curl -s http://localhost:8000/health | python3 -m json.tool || echo "❌ Backend unavailable"
    
    echo ""
    echo "Frontend Status:"
    curl -s -o /dev/null -w "HTTP Status: %{http_code}\n" http://localhost:3000/ || echo "❌ Frontend unavailable"
    
    echo ""
    echo "Database Connection:"
    docker exec chatbot-postgres pg_isready -U postgres && echo "✅ Database OK" || echo "❌ Database unavailable"
    
    echo ""
    echo "Redis Connection:"
    docker exec chatbot-redis redis-cli ping && echo "✅ Redis OK" || echo "❌ Redis unavailable"
}

scale_services() {
    if [ -z "$1" ] || [ -z "$2" ]; then
        log_error "Service and replica count not specified. Usage: $0 scale <service> <count>"
    fi
    
    log_info "Scaling $1 to $2 replicas..."
    docker-compose -f "$DOCKER_COMPOSE_FILE" up -d --scale "$1"="$2"
    log_success "Services scaled"
}

export_database() {
    EXPORT_FILE="database_export_$(date +%Y%m%d_%H%M%S).sql"
    log_info "Exporting database to $EXPORT_FILE..."
    docker exec chatbot-postgres pg_dump -U postgres chatbot > "$EXPORT_FILE"
    log_success "Database exported: $EXPORT_FILE"
}

import_database() {
    if [ -z "$1" ]; then
        log_error "SQL file not specified. Usage: $0 import <sql_file>"
    fi
    
    log_warning "Importing database from: $1"
    cat "$1" | docker exec -i chatbot-postgres psql -U postgres -d chatbot
    log_success "Database imported"
}

show_help() {
    cat << EOF
${BLUE}Chatbot Maintenance Script${NC}

Usage: $0 <command> [arguments]

Commands:
    ${GREEN}logs${NC} [service]           Show service logs
    ${GREEN}status${NC}                   Show service status and resource usage
    ${GREEN}restart${NC} [service]        Restart services
    ${GREEN}health${NC}                   Perform health checks
    ${GREEN}update${NC}                   Update and restart all services
    ${GREEN}clean${NC}                    Clean unused Docker resources
    ${GREEN}backup${NC}                   Backup database
    ${GREEN}restore${NC} <file>           Restore database from backup
    ${GREEN}scale${NC} <service> <count>  Scale service replicas
    ${GREEN}export${NC}                   Export database to SQL file
    ${GREEN}import${NC} <file>            Import database from SQL file
    ${GREEN}help${NC}                     Show this help message

Examples:
    $0 logs backend              # Show backend logs
    $0 health                    # Check service health
    $0 restart                   # Restart all services
    $0 backup                    # Backup database
    $0 restore backups/db_*.sql  # Restore database

EOF
}

# Main script
COMMAND="${1:-help}"

case "$COMMAND" in
    logs)
        show_logs "${2:-}"
        ;;
    status)
        show_status
        ;;
    restart)
        restart_services "${2:-}"
        ;;
    health)
        health_check
        ;;
    update)
        update_services
        ;;
    clean)
        clean_docker
        ;;
    backup)
        backup_database
        ;;
    restore)
        restore_database "$2"
        ;;
    scale)
        scale_services "$2" "$3"
        ;;
    export)
        export_database
        ;;
    import)
        import_database "$2"
        ;;
    help)
        show_help
        ;;
    *)
        log_error "Unknown command: $COMMAND"
        show_help
        exit 1
        ;;
esac
