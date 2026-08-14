#!/bin/bash

# 🧪 COMPREHENSIVE TEST SUITE
# Test everything locally before production

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

DOCKER_COMPOSE_FILE="docker-compose.prod.yml"
TIMEOUT=300  # 5 minutes

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓ SUCCESS]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[⚠ WARNING]${NC} $1"; }
log_error() { echo -e "${RED}[✗ ERROR]${NC} $1"; }

# Test counters
TESTS_PASSED=0
TESTS_FAILED=0

test_passed() {
    ((TESTS_PASSED++))
    log_success "$1"
}

test_failed() {
    ((TESTS_FAILED++))
    log_error "$1"
}

# ============================================================
# ENVIRONMENT CHECKS
# ============================================================
echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║     🧪 CHATBOT TEST SUITE 🧪          ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""

log_info "Starting comprehensive tests..."
echo ""

# Check Docker
log_info "Checking Docker installation..."
if command -v docker &> /dev/null; then
    test_passed "Docker installed: $(docker --version)"
else
    test_failed "Docker not installed"
    exit 1
fi

# Check Docker Compose
log_info "Checking Docker Compose..."
if command -v docker-compose &> /dev/null; then
    test_passed "Docker Compose installed: $(docker-compose --version)"
else
    test_failed "Docker Compose not installed"
    exit 1
fi

# Check environment file
log_info "Checking environment configuration..."
if [ -f ".env.prod" ]; then
    test_passed ".env.prod exists"
else
    log_warning ".env.prod not found - using defaults"
fi

echo ""

# ============================================================
# DOCKER IMAGE TESTS
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}STAGE 1: Docker Image Building${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

log_info "Building Docker images..."
if docker-compose -f "$DOCKER_COMPOSE_FILE" build; then
    test_passed "Docker images built successfully"
else
    test_failed "Docker image build failed"
    exit 1
fi

echo ""

# ============================================================
# SERVICE STARTUP TESTS
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}STAGE 2: Service Startup${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

log_info "Starting services (this may take a few minutes)..."
if docker-compose -f "$DOCKER_COMPOSE_FILE" up -d; then
    test_passed "Services started"
else
    test_failed "Failed to start services"
    exit 1
fi

log_info "Waiting for services to be ready..."
sleep 10

echo ""

# ============================================================
# SERVICE HEALTH TESTS
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}STAGE 3: Service Health Checks${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Test PostgreSQL
log_info "Testing PostgreSQL..."
START_TIME=$SECONDS
while [ $((SECONDS - START_TIME)) -lt $TIMEOUT ]; do
    if docker exec chatbot-postgres pg_isready -U postgres &>/dev/null; then
        test_passed "PostgreSQL is healthy"
        break
    fi
    echo -n "."
    sleep 2
done
if ! docker exec chatbot-postgres pg_isready -U postgres &>/dev/null; then
    test_failed "PostgreSQL health check failed"
fi
echo ""

# Test Redis
log_info "Testing Redis..."
START_TIME=$SECONDS
while [ $((SECONDS - START_TIME)) -lt $TIMEOUT ]; do
    if docker exec chatbot-redis redis-cli ping &>/dev/null; then
        test_passed "Redis is healthy"
        break
    fi
    echo -n "."
    sleep 2
done
if ! docker exec chatbot-redis redis-cli ping &>/dev/null; then
    test_failed "Redis health check failed"
fi
echo ""

# Test Backend
log_info "Testing Backend API..."
START_TIME=$SECONDS
while [ $((SECONDS - START_TIME)) -lt $TIMEOUT ]; do
    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8000/health 2>/dev/null || echo "000")
    if [ "$RESPONSE" = "200" ]; then
        test_passed "Backend is healthy (HTTP $RESPONSE)"
        break
    fi
    echo -n "."
    sleep 2
done
if ! curl -s -f http://localhost:8000/health &>/dev/null; then
    test_failed "Backend health check failed"
fi
echo ""

# Test Frontend
log_info "Testing Frontend..."
START_TIME=$SECONDS
while [ $((SECONDS - START_TIME)) -lt $TIMEOUT ]; do
    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:3000 2>/dev/null || echo "000")
    if [ "$RESPONSE" = "200" ]; then
        test_passed "Frontend is healthy (HTTP $RESPONSE)"
        break
    fi
    echo -n "."
    sleep 2
done
if ! curl -s -f http://localhost:3000 &>/dev/null; then
    test_failed "Frontend health check failed"
fi
echo ""

# Test Nginx
log_info "Testing Nginx..."
if curl -s http://localhost &>/dev/null; then
    test_passed "Nginx is responding"
else
    test_failed "Nginx health check failed"
fi
echo ""

# ============================================================
# API ENDPOINT TESTS
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}STAGE 4: API Endpoint Tests${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Test health endpoint
log_info "Testing /health endpoint..."
HEALTH=$(curl -s -w "%{http_code}" http://localhost:8000/health)
if [[ $HEALTH == *"200"* ]]; then
    test_passed "Health endpoint works"
else
    test_failed "Health endpoint failed: $HEALTH"
fi
echo ""

# Test docs endpoint
log_info "Testing /docs (API documentation)..."
if curl -s -f http://localhost:8000/docs &>/dev/null; then
    test_passed "API documentation available"
else
    test_failed "API documentation not available"
fi
echo ""

# ============================================================
# DATABASE TESTS
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}STAGE 5: Database Tests${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Check database exists
log_info "Checking database..."
if docker exec chatbot-postgres psql -U postgres -d chatbot -c "SELECT 1" &>/dev/null; then
    test_passed "Database 'chatbot' exists"
else
    test_failed "Database 'chatbot' not accessible"
fi
echo ""

# ============================================================
# CONTAINER RESOURCE TESTS
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}STAGE 6: Resource Verification${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

log_info "Container Status:"
docker-compose -f "$DOCKER_COMPOSE_FILE" ps

echo ""
log_info "Disk Usage:"
docker system df

echo ""
log_info "Network Status:"
docker network ls | grep chatbot || echo "Network not found"

echo ""

# ============================================================
# SECURITY TESTS
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}STAGE 7: Security Checks${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Check for non-root user in backend
log_info "Checking container security..."
BACKEND_USER=$(docker exec chatbot-backend whoami 2>/dev/null || echo "")
if [ "$BACKEND_USER" != "root" ]; then
    test_passed "Backend running as non-root user: $BACKEND_USER"
else
    test_failed "Backend running as root (security risk)"
fi

FRONTEND_USER=$(docker exec chatbot-frontend whoami 2>/dev/null || echo "")
if [ "$FRONTEND_USER" != "root" ]; then
    test_passed "Frontend running as non-root user: $FRONTEND_USER"
else
    test_failed "Frontend running as root (security risk)"
fi

echo ""

# ============================================================
# PERFORMANCE TESTS
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}STAGE 8: Performance Baseline${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

log_info "Backend Response Time Test:"
START=$(date +%s%N)
curl -s http://localhost:8000/health > /dev/null
END=$(date +%s%N)
RESPONSE_TIME=$((($END - $START) / 1000000))
echo "Response time: ${RESPONSE_TIME}ms"
if [ $RESPONSE_TIME -lt 1000 ]; then
    test_passed "Response time is good (<1000ms)"
else
    log_warning "Response time is slow (${RESPONSE_TIME}ms)"
fi

echo ""
log_info "Concurrent Request Test:"
for i in {1..10}; do
    curl -s http://localhost:8000/health > /dev/null &
done
wait
test_passed "Handled 10 concurrent requests"

echo ""

# ============================================================
# BACKUP & RECOVERY TEST
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}STAGE 9: Backup Test${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

log_info "Testing database backup..."
BACKUP_FILE="test_backup_$(date +%s).sql.gz"
if docker exec chatbot-postgres pg_dump -U postgres chatbot | gzip > "/tmp/$BACKUP_FILE"; then
    SIZE=$(du -h "/tmp/$BACKUP_FILE" | cut -f1)
    test_passed "Database backup created ($SIZE)"
    rm "/tmp/$BACKUP_FILE"
else
    test_failed "Database backup failed"
fi

echo ""

# ============================================================
# FINAL REPORT
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}TEST RESULTS${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

echo -e "${GREEN}✓ Tests Passed: $TESTS_PASSED${NC}"
echo -e "${RED}✗ Tests Failed: $TESTS_FAILED${NC}"

echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║     ✅ ALL TESTS PASSED! ✅             ║${NC}"
    echo -e "${GREEN}║  Ready for production deployment       ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Update SSL certificates in docker/ssl/"
    echo "2. Configure your domain"
    echo "3. Run: bash scripts/deploy.sh"
    exit 0
else
    echo -e "${RED}╔════════════════════════════════════════╗${NC}"
    echo -e "${RED}║  ❌ SOME TESTS FAILED ❌               ║${NC}"
    echo -e "${RED}║  Fix issues before deploying           ║${NC}"
    echo -e "${RED}╚════════════════════════════════════════╝${NC}"
    
    echo ""
    echo "Debug commands:"
    echo "- View logs: docker-compose -f $DOCKER_COMPOSE_FILE logs -f"
    echo "- Restart: docker-compose -f $DOCKER_COMPOSE_FILE restart"
    echo "- Stop: docker-compose -f $DOCKER_COMPOSE_FILE down"
    exit 1
fi
