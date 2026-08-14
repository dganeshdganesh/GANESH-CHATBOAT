#!/bin/bash

# Database and data backup script

set -e

BACKUP_DIR="./backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
CONTAINER_NAME="chatbot-postgres"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

# Create backup directory
mkdir -p "$BACKUP_DIR"

log_info "Starting backup process..."

# Backup PostgreSQL database
log_info "Backing up PostgreSQL database..."
docker exec $CONTAINER_NAME pg_dump -U postgres chatbot | gzip > "$BACKUP_DIR/database_backup_${TIMESTAMP}.sql.gz"
log_success "Database backup created: $BACKUP_DIR/database_backup_${TIMESTAMP}.sql.gz"

# Backup application data
log_info "Backing up application data..."
tar -czf "$BACKUP_DIR/app_data_backup_${TIMESTAMP}.tar.gz" \
    backend/app/data/ \
    -C "$BACKUP_DIR" 2>/dev/null || true
log_success "Application data backup created: $BACKUP_DIR/app_data_backup_${TIMESTAMP}.tar.gz"

# Cleanup old backups (keep last 7 days)
log_info "Cleaning up old backups..."
find "$BACKUP_DIR" -type f -mtime +7 -delete
log_success "Old backups removed"

log_success "Backup completed successfully!"
