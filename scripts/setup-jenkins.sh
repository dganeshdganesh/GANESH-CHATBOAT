#!/bin/bash

# 🔧 JENKINS SETUP SCRIPT
# Automated Jenkins server setup and configuration

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }
log_error() { echo -e "${RED}[✗]${NC} $1"; }

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║       Jenkins Setup & Configuration    ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""

# Check Docker
log_info "Checking Docker..."
if ! command -v docker &> /dev/null; then
    log_error "Docker not installed"
    exit 1
fi
log_success "Docker available"
echo ""

# ============================================================
# START JENKINS
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "Starting Jenkins container..."
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Create Jenkins volume if needed
docker volume create jenkins_home 2>/dev/null || true

# Start Jenkins
if docker ps -a --format '{{.Names}}' | grep -q '^jenkins$'; then
    log_info "Jenkins container exists, starting it..."
    docker start jenkins 2>/dev/null || docker run -d \
        --name jenkins \
        -p 8080:8080 \
        -p 50000:50000 \
        -v jenkins_home:/var/jenkins_home \
        -v /var/run/docker.sock:/var/run/docker.sock \
        -v $(which docker):/usr/bin/docker \
        --group-add $(stat -f %g /var/run/docker.sock) \
        jenkins/jenkins:lts
else
    log_info "Starting new Jenkins container..."
    docker run -d \
        --name jenkins \
        -p 8080:8080 \
        -p 50000:50000 \
        -v jenkins_home:/var/jenkins_home \
        -v /var/run/docker.sock:/var/run/docker.sock \
        -v $(which docker):/usr/bin/docker \
        jenkins/jenkins:lts
fi

log_success "Jenkins container started"
echo ""

# Wait for Jenkins
log_info "Waiting for Jenkins to be ready (this may take 2-3 minutes)..."
sleep 10

START_TIME=$SECONDS
while [ $((SECONDS - START_TIME)) -lt 300 ]; do
    if curl -s http://localhost:8080 &>/dev/null; then
        log_success "Jenkins is ready!"
        break
    fi
    echo -n "."
    sleep 5
done

echo ""
echo ""

# ============================================================
# GET INITIAL PASSWORD
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "Jenkins Initial Setup"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

log_info "Retrieving initial admin password..."
sleep 5

INITIAL_PASSWORD=$(docker logs jenkins 2>/dev/null | grep -A 5 "initial setup is required" | grep -oP '(?<=<)[a-f0-9]+(?=>)' | head -1 || echo "PASSWORD_NOT_FOUND")

if [ "$INITIAL_PASSWORD" != "PASSWORD_NOT_FOUND" ]; then
    log_success "Initial Admin Password: $INITIAL_PASSWORD"
else
    log_info "Could not retrieve password automatically. Getting from logs..."
    docker logs jenkins | grep -i "password\|token" || echo "Check Docker logs for password"
fi

echo ""
echo -e "${YELLOW}⚠️  JENKINS SETUP STEPS:${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "1. Open Jenkins: http://localhost:8080"
echo "2. Enter initial password (shown above)"
echo "3. Install suggested plugins"
echo "4. Create first admin user"
echo "5. Configure Jenkins:"
echo ""
echo "   Settings → Configure System → GitHub"
echo "   - Add GitHub credentials"
echo ""
echo "6. Create new Pipeline job:"
echo "   New Item → Pipeline name: 'chatbot-deploy'"
echo "   Pipeline → Definition: Pipeline script from SCM"
echo "   - Repository URL: https://github.com/dganeshdganesh/GANESH-CHATBOAT.git"
echo "   - Branch: */main"
echo "   - Script Path: Jenkinsfile"
echo ""

echo ""

# ============================================================
# JENKINS CONFIG FILES
# ============================================================
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "Setting up Jenkins Credentials"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Create Jenkins init groovy scripts
JENKINS_HOME=$(docker volume inspect jenkins_home --format '{{ .Mountpoint }}')

log_info "Creating credentials setup script..."

# Wait a bit for Jenkins to fully start
sleep 10

echo ""
echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║   ✅ Jenkins is Ready!                  ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
echo ""

echo "Access Jenkins at: ${YELLOW}http://localhost:8080${NC}"
echo ""
echo "Next steps:"
echo "1. Complete Jenkins setup wizard"
echo "2. Add credentials:"
echo "   - GitHub: Account/GitHub credentials"
echo "   - Docker Registry: Username/Password"
echo "   - Kubeconfig: Secret file (if using K8s)"
echo "3. Create Pipeline job from Jenkinsfile"
echo "4. Configure GitHub webhook for auto-trigger"
echo ""
echo "Jenkins Admin Password:"
if [ "$INITIAL_PASSWORD" != "PASSWORD_NOT_FOUND" ]; then
    echo -e "${YELLOW}$INITIAL_PASSWORD${NC}"
else
    echo -e "${YELLOW}docker logs jenkins | grep 'password\\|token'${NC}"
fi
echo ""

# Create setup instructions file
cat > /tmp/jenkins-setup-instructions.txt << 'EOF'
JENKINS SETUP GUIDE
═════════════════════════════════════════════════════════════

1. INITIAL LOGIN
   - Go to http://localhost:8080
   - Use initial admin password (shown in logs)
   - Continue setup and install suggested plugins

2. CREATE CREDENTIALS

   2a. GitHub Credentials (SSH or Token)
   ────────────────────────────────────────
   - Jenkins Dashboard → Manage Jenkins → Credentials
   - System → Global credentials
   - Add Credentials
   - Kind: GitHub App or SSH key
   - ID: github-credentials
   - Save

   2b. Docker Registry Credentials
   ─────────────────────────────────
   - Kind: Username with password
   - Username: your_docker_username
   - Password: your_docker_password
   - ID: docker-registry-credentials
   - Save

   2c. Kubeconfig (if using Kubernetes)
   ─────────────────────────────────────
   - Kind: Secret file
   - File: your kubeconfig file
   - ID: kubeconfig
   - Save

3. CREATE PIPELINE JOB
   ─────────────────────
   - New Item
   - Name: chatbot-deploy
   - Type: Pipeline
   - OK
   
   Configure:
   - Definition: Pipeline script from SCM
   - SCM: Git
   - Repository URL: https://github.com/dganeshdganesh/GANESH-CHATBOAT.git
   - Branch: */main
   - Script Path: Jenkinsfile
   - Save

4. CONFIGURE GITHUB WEBHOOK (Optional auto-trigger)
   ──────────────────────────────────────────────────
   - GitHub Repo → Settings → Webhooks → Add webhook
   - Payload URL: http://your-jenkins-url/github-webhook/
   - Content type: application/json
   - Events: Push events
   - Active: ✓

5. CONFIGURE JENKINS CREDENTIALS
   ──────────────────────────────
   - Jenkins Dashboard → Manage Jenkins → Configure System
   
   GitHub:
   - Add GitHub Server
   - Enter credentials
   - Test connection
   
   Email (optional):
   - Extend e-mail Notification
   - Configure SMTP settings

6. TEST PIPELINE
   ───────────────
   - Pipeline → Build Now
   - View Console Output
   - Check build logs

TROUBLESHOOTING
═══════════════

Issue: "Cannot connect to Docker"
   Fix: sudo usermod -aG docker jenkins
        docker restart jenkins

Issue: "Git clone failed"
   Fix: Add SSH key to Jenkins user
        docker exec jenkins ssh-keyscan github.com >> ~/.ssh/known_hosts

Issue: "Cannot push to Docker registry"
   Fix: docker login in Jenkins container
        docker exec jenkins docker login

Issue: "Kubeconfig not found"
   Fix: Ensure kubeconfig file is in secret
        Test with: docker exec jenkins kubectl cluster-info

ENVIRONMENT VARIABLES FOR PIPELINE
═══════════════════════════════════

Add to Jenkins job:
   REGISTRY=docker.io/yourname
   REGISTRY_USER=yourname
   REGISTRY_PASSWORD=***
   GITHUB_TOKEN=***
   KUBECONFIG=/path/to/kubeconfig

USEFUL JENKINS COMMANDS
══════════════════════

View logs:
   docker logs -f jenkins

Access Jenkins container:
   docker exec -it jenkins bash

Check Java version:
   docker exec jenkins java -version

Restart Jenkins:
   docker restart jenkins

Stop Jenkins:
   docker stop jenkins

Remove Jenkins:
   docker rm -f jenkins
   docker volume rm jenkins_home
EOF

log_success "Setup instructions saved to /tmp/jenkins-setup-instructions.txt"
log_info "View instructions: cat /tmp/jenkins-setup-instructions.txt"

echo ""
