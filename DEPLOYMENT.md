# Deployment Guide

Complete deployment setup for the Chatbot application on AWS EC2 and Kubernetes.

## Table of Contents

- [Quick Start](#quick-start)
- [Prerequisites](#prerequisites)
- [Docker Deployment (EC2)](#docker-deployment-ec2)
- [Kubernetes Deployment](#kubernetes-deployment)
- [Jenkins CI/CD Setup](#jenkins-cicd-setup)
- [Monitoring & Maintenance](#monitoring--maintenance)
- [Troubleshooting](#troubleshooting)

## Quick Start

### Docker Compose (Fastest)

```bash
# 1. SSH into EC2 instance
ssh -i "LOWDA.pem" ubuntu@ec2-51-21-194-137.eu-north-1.compute.amazonaws.com

# 2. Run deployment script
curl -fsSL https://raw.githubusercontent.com/dganeshdganesh/GANESH-CHATBOAT/main/scripts/deploy.sh | bash

# 3. Update environment variables
nano .env.prod  # Edit database password, API keys, etc.

# 4. Check status
bash scripts/maintain.sh status
```

## Prerequisites

### For EC2 Deployment

- EC2 instance with Ubuntu 20.04+
- Minimum 4GB RAM, 2 CPU cores
- 50GB+ storage
- Ports 22, 80, 443 open
- LOWDA.pem key file

### For Kubernetes Deployment

- Kubernetes cluster (1.24+)
- kubectl configured
- Docker registry access
- LoadBalancer or Ingress controller

### Required Tools

- Docker & Docker Compose
- Git
- OpenSSL (for SSL certificates)
- curl or wget
- nano or vim

## Installation

### 1. Install Docker & Docker Compose

```bash
# Ubuntu/Debian
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
newgrp docker

# Install Docker Compose v2
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

### 2. Install Kubernetes Tools (for K8s deployment)

```bash
# Install kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# Install kubeadm, kubelet, kubeadm (for cluster setup)
# See: https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/
```

### 3. Install Jenkins (optional, for CI/CD)

```bash
# Using Docker
docker run -d \
  --name jenkins \
  -p 8080:8080 \
  -p 50000:50000 \
  -v jenkins_home:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  jenkins/jenkins:lts

# Access Jenkins at http://localhost:8080
# Initial password: docker logs jenkins | grep "Password is"
```

## Docker Deployment (EC2)

### Step 1: Clone Repository

```bash
git clone https://github.com/dganeshdganesh/GANESH-CHATBOAT.git
cd GANESH-CHATBOAT
```

### Step 2: Configure Environment

```bash
# Copy template to actual env file
cp .env.prod.template .env.prod

# Edit with your values
nano .env.prod

# IMPORTANT: Change these values!
# - DB_PASSWORD
# - REDIS_PASSWORD
# - OPENAI_API_KEY
# - JWT_SECRET
# - VITE_API_URL (your domain)
```

### Step 3: Build & Start Services

```bash
# Build images
docker-compose -f docker-compose.prod.yml build

# Start all services
docker-compose -f docker-compose.prod.yml up -d

# Check status
docker-compose -f docker-compose.prod.yml ps
```

### Step 4: Configure Nginx with SSL

```bash
# Generate self-signed certificate (for testing)
mkdir -p docker/ssl
openssl req -x509 -newkey rsa:4096 -nodes \
  -out docker/ssl/cert.pem -keyout docker/ssl/key.pem -days 365

# For production, use Let's Encrypt:
sudo apt install certbot python3-certbot-nginx
sudo certbot certonly --standalone -d your-domain.com
sudo cp /etc/letsencrypt/live/your-domain.com/fullchain.pem docker/ssl/cert.pem
sudo cp /etc/letsencrypt/live/your-domain.com/privkey.pem docker/ssl/key.pem
```

### Step 5: Verify Deployment

```bash
# Check services
bash scripts/maintain.sh status

# Health check
bash scripts/maintain.sh health

# View logs
docker-compose -f docker-compose.prod.yml logs -f backend
```

### Service URLs

- **Frontend**: http://your-domain.com or https://your-domain.com
- **Backend API**: http://your-domain.com/api or https://your-domain.com/api
- **Nginx**: Running on ports 80 (HTTP) and 443 (HTTPS)

## Kubernetes Deployment

### Step 1: Prepare Cluster

```bash
# Configure kubeconfig
export KUBECONFIG=/path/to/kubeconfig.yaml

# Verify cluster
kubectl cluster-info
kubectl get nodes
```

### Step 2: Push Images to Registry

```bash
# Build images
docker build -f docker/Dockerfile.backend.prod -t your-registry/chatbot-backend:latest .
docker build -f docker/Dockerfile.frontend.prod -t your-registry/chatbot-frontend:latest .

# Push to registry
docker push your-registry/chatbot-backend:latest
docker push your-registry/chatbot-frontend:latest

# Update image names in k8s/deployment.yaml
sed -i 's/your-registry/your-actual-registry/g' k8s/deployment.yaml
```

### Step 3: Deploy to Kubernetes

```bash
# Run deployment script
bash scripts/deploy-k8s.sh

# Or manually:
kubectl apply -f k8s/deployment.yaml

# Verify deployment
kubectl get pods -n chatbot
kubectl get services -n chatbot
```

### Step 4: Configure Ingress

```bash
# Update domain in k8s/deployment.yaml
# Then apply:
kubectl apply -f k8s/deployment.yaml

# Get ingress IP
kubectl get ingress -n chatbot
```

## Jenkins CI/CD Setup

### Step 1: Create Jenkins Pipeline

1. New Item → Pipeline
2. Name: `chatbot-deploy`
3. Pipeline → Script: Copy content from `Jenkinsfile`

### Step 2: Configure Jenkins Credentials

```bash
Jenkins Dashboard → Credentials → System → Global credentials

Add:
- docker-registry-url: Your Docker registry URL
- docker-registry-credentials: Docker login credentials
- github-credentials: GitHub API token
- kubeconfig: Your kubeconfig file
```

### Step 3: Trigger Pipeline

```bash
# Manual trigger
# Or configure webhook in GitHub:
# Settings → Webhooks → Add webhook
# Payload URL: http://jenkins-url/github-webhook/
# Events: Push events
```

### Step 4: Monitor Build

```bash
# View logs in Jenkins Dashboard
# Or via CLI:
curl http://jenkins-url/job/chatbot-deploy/lastBuild/consoleText
```

## Monitoring & Maintenance

### Backup Database

```bash
# Manual backup
bash scripts/backup.sh

# Automated (cron)
0 2 * * * bash /opt/chatbot/scripts/backup.sh
```

### View Logs

```bash
# Backend logs
docker-compose -f docker-compose.prod.yml logs -f backend

# All services
docker-compose -f docker-compose.prod.yml logs -f

# Nginx access logs
docker exec chatbot-nginx tail -f /var/log/nginx/access.log
```

### Monitor Resources

```bash
# Docker stats
docker stats

# Container status
bash scripts/maintain.sh status

# Health check
bash scripts/maintain.sh health
```

### Restart Services

```bash
# Restart all
docker-compose -f docker-compose.prod.yml restart

# Restart specific service
docker-compose -f docker-compose.prod.yml restart backend

# Or via script
bash scripts/maintain.sh restart backend
```

### Update Services

```bash
# Pull latest changes
git pull

# Rebuild images
docker-compose -f docker-compose.prod.yml build

# Restart services
docker-compose -f docker-compose.prod.yml up -d
```

### Scale Services

```bash
# Scale backend to 3 replicas
docker-compose -f docker-compose.prod.yml up -d --scale backend=3

# Or via script
bash scripts/maintain.sh scale backend 3
```

## Troubleshooting

### Services Won't Start

```bash
# Check logs
docker-compose -f docker-compose.prod.yml logs

# Verify environment variables
cat .env.prod

# Check port availability
netstat -tulpn | grep -E ':80|:443|:8000|:3000|:5432|:6379'

# Check disk space
df -h
```

### Database Connection Issues

```bash
# Test database
docker exec chatbot-postgres psql -U postgres -d chatbot

# Check logs
docker-compose -f docker-compose.prod.yml logs postgres

# Verify network
docker network inspect chatbot-network
```

### SSL Certificate Issues

```bash
# Check certificate validity
openssl x509 -in docker/ssl/cert.pem -text -noout

# Renew Let's Encrypt certificate
sudo certbot renew

# Copy to Docker directory
sudo cp /etc/letsencrypt/live/your-domain.com/fullchain.pem docker/ssl/cert.pem
sudo cp /etc/letsencrypt/live/your-domain.com/privkey.pem docker/ssl/key.pem
```

### High CPU/Memory Usage

```bash
# Check which container uses resources
docker stats

# Limit resources in docker-compose.prod.yml:
# services:
#   backend:
#     resources:
#       limits:
#         cpus: '1'
#         memory: 512M

# Restart services
docker-compose -f docker-compose.prod.yml up -d
```

### Nginx Errors

```bash
# Check configuration
docker exec chatbot-nginx nginx -t

# View error logs
docker exec chatbot-nginx tail -f /var/log/nginx/error.log

# Reload Nginx
docker exec chatbot-nginx nginx -s reload
```

## Security Best Practices

1. **Change all default passwords** in `.env.prod`
2. **Use strong JWT_SECRET** (minimum 32 characters)
3. **Enable HTTPS** with valid SSL certificate
4. **Restrict firewall** to only required ports
5. **Regular backups** (daily)
6. **Keep Docker images updated**
7. **Use non-root users** in containers
8. **Monitor access logs** regularly
9. **Enable rate limiting** in Nginx
10. **Disable debug mode** in production

## Performance Optimization

1. **Enable Redis caching** for frequently accessed data
2. **Use CDN** for static assets
3. **Implement database indexing** on frequently queried fields
4. **Scale backend** horizontally based on load
5. **Use horizontal pod autoscaling** in Kubernetes
6. **Implement connection pooling** in database
7. **Use Gzip compression** in Nginx
8. **Optimize Docker images** (multi-stage builds)

## Backup & Recovery

### Automated Backups

```bash
# Add to crontab
crontab -e

# Add line:
0 2 * * * cd /opt/chatbot && bash scripts/backup.sh
```

### Manual Restore

```bash
# List backups
ls backups/

# Restore from backup
bash scripts/maintain.sh restore backups/database_backup_20240101_020000.sql.gz
```

## Cost Optimization (AWS)

1. Use **t3.medium** or **t3.small** instances (cost-effective)
2. Use **EBS gp3** volumes instead of gp2
3. Enable **auto-scaling** for variable loads
4. Use **Spot Instances** for non-critical workloads
5. Set up **CloudFront** for CDN
6. Use **RDS** instead of self-managed PostgreSQL
7. Enable **S3** for file storage

## Next Steps

1. Set up monitoring (Prometheus, Grafana)
2. Configure log aggregation (ELK, Datadog)
3. Set up automated alerts
4. Implement rate limiting
5. Configure SSL certificate auto-renewal
6. Set up disaster recovery plan

## Support & Documentation

- [Docker Documentation](https://docs.docker.com/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Jenkins Documentation](https://jenkins.io/doc/)
- [Nginx Documentation](https://nginx.org/en/docs/)

---

**Last Updated**: 2024
**Maintained by**: Your Team
