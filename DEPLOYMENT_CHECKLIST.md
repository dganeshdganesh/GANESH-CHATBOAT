# Production Deployment Checklist

## Pre-Deployment

### Infrastructure Setup
- [ ] AWS EC2 instance provisioned (t3.medium or larger)
- [ ] Security group configured (ports 22, 80, 443 open)
- [ ] Elastic IP assigned
- [ ] EBS volume configured (50GB+)
- [ ] Key pair (LOWDA.pem) securely stored
- [ ] Domain name configured with DNS
- [ ] SSL certificate obtained (Let's Encrypt or purchased)

### Code & Repository
- [ ] Code committed and pushed to `main` branch
- [ ] `.env.prod` template created
- [ ] `.gitignore` includes `.env.prod`
- [ ] No credentials in repository
- [ ] README.md updated
- [ ] DEPLOYMENT.md created

### Build Artifacts
- [ ] Docker images build successfully
- [ ] Docker Compose file tested locally
- [ ] Kubernetes manifests validated
- [ ] Jenkins Jenkinsfile created
- [ ] Scripts are executable

## Deployment

### EC2 Instance Setup
- [ ] SSH access verified with LOWDA.pem
- [ ] System updated: `sudo apt update && sudo apt upgrade -y`
- [ ] Docker installed and running
- [ ] Docker Compose installed
- [ ] Git cloned to `/opt/chatbot`
- [ ] Directory permissions set correctly

### Environment Configuration
- [ ] `.env.prod` file created from template
- [ ] Database password changed (strong, 32+ chars)
- [ ] Redis password changed (strong, 32+ chars)
- [ ] OPENAI_API_KEY configured
- [ ] JWT_SECRET changed (strong, 32+ chars)
- [ ] VITE_API_URL set to production domain
- [ ] Email configuration verified (if applicable)
- [ ] AWS credentials configured (if using S3)

### Database Setup
- [ ] Database initialized successfully
- [ ] `schema.sql` executed
- [ ] Admin user created
- [ ] Database backups scheduled
- [ ] Database replication configured (if HA)

### SSL/TLS Setup
- [ ] SSL certificates placed in `docker/ssl/`
- [ ] Certificate expiry date noted
- [ ] Nginx SSL configuration verified
- [ ] Certificate auto-renewal configured (Let's Encrypt)
- [ ] HTTPS redirect working
- [ ] Security headers configured in Nginx

### Services Startup
- [ ] PostgreSQL running and healthy
- [ ] Redis running and healthy
- [ ] Backend running and responding to health checks
- [ ] Frontend accessible
- [ ] Nginx reverse proxy working
- [ ] All services set to restart automatically

### Verification
- [ ] Backend health endpoint responds: `curl http://localhost:8000/health`
- [ ] Frontend loads: `curl http://localhost:3000`
- [ ] API endpoint works: `curl http://localhost/api/...`
- [ ] SSL certificate valid: `openssl s_client -connect domain.com:443`
- [ ] No errors in container logs
- [ ] Docker volumes mounted correctly
- [ ] Network connectivity verified

## Security Hardening

### Server Security
- [ ] SSH key-based authentication only
- [ ] SSH password authentication disabled
- [ ] Firewall configured (UFW/ufw)
- [ ] Fail2ban installed for brute-force protection
- [ ] SELinux/AppArmor configured (if applicable)
- [ ] System clock synchronized (NTP)

### Application Security
- [ ] CORS properly configured
- [ ] CSRF protection enabled
- [ ] Rate limiting enabled
- [ ] Input validation in place
- [ ] SQL injection protection verified
- [ ] XSS protection enabled
- [ ] Security headers set (HSTS, CSP, etc.)
- [ ] Debug mode disabled
- [ ] Sensitive logs not exposed

### Data Security
- [ ] Database encrypted (at rest and in transit)
- [ ] Sensitive data not logged
- [ ] API keys not in logs
- [ ] Credentials stored in `.env.prod` (not in code)
- [ ] Database backups encrypted
- [ ] Backups stored securely

### Network Security
- [ ] VPC configured
- [ ] Security groups restrict traffic
- [ ] NACLs configured
- [ ] No public access to database/cache
- [ ] VPN or bastion host for admin access

## Monitoring & Alerting

### Logging Setup
- [ ] Application logs captured
- [ ] Access logs enabled (Nginx)
- [ ] Error logs monitored
- [ ] Log rotation configured
- [ ] Logs not containing sensitive data
- [ ] Centralized logging configured (ELK, etc.)

### Monitoring Setup
- [ ] Prometheus/Datadog configured
- [ ] CPU monitoring enabled
- [ ] Memory monitoring enabled
- [ ] Disk space monitoring enabled
- [ ] Database performance monitoring
- [ ] Uptime monitoring configured

### Alerting Setup
- [ ] High CPU alert configured
- [ ] High memory alert configured
- [ ] Disk space alert configured
- [ ] Service down alert configured
- [ ] Database connection alert configured
- [ ] Email/Slack notifications configured

## Backup & Recovery

### Backup Configuration
- [ ] Database backup automated (daily)
- [ ] Application data backup automated
- [ ] Backup retention policy set (30+ days)
- [ ] Backup storage location confirmed
- [ ] Backup encryption enabled
- [ ] Backup verification script running

### Recovery Testing
- [ ] Database restore tested
- [ ] Restore time documented
- [ ] Recovery runbook created
- [ ] Disaster recovery plan documented
- [ ] Alternate servers identified

## CI/CD Pipeline

### Jenkins Setup
- [ ] Jenkins server running
- [ ] Docker registry credentials configured
- [ ] GitHub credentials configured
- [ ] Kubeconfig (if using K8s) configured
- [ ] Pipeline job created from Jenkinsfile

### Pipeline Testing
- [ ] Webhook trigger working
- [ ] Build stage completes successfully
- [ ] Test stage passes
- [ ] Security scan passes
- [ ] Image push succeeds
- [ ] Deployment stage succeeds
- [ ] Health checks pass post-deployment
- [ ] Rollback works on failure

## Performance

### Optimization
- [ ] Gzip compression enabled
- [ ] Caching headers configured
- [ ] Database indexes optimized
- [ ] Connection pooling configured
- [ ] CDN configured for static files
- [ ] Load balancing configured (if multiple instances)

### Scaling
- [ ] Horizontal pod autoscaler configured (K8s)
- [ ] Auto-scaling groups configured (EC2)
- [ ] Load testing performed
- [ ] Bottlenecks identified and addressed

## Documentation

### Documentation Complete
- [ ] Deployment guide created
- [ ] Architecture diagram created
- [ ] Runbook for common tasks created
- [ ] Troubleshooting guide created
- [ ] Disaster recovery plan documented
- [ ] Team trained on deployment

### Knowledge Transfer
- [ ] Team can SSH to instance
- [ ] Team understands Docker Compose setup
- [ ] Team knows how to view logs
- [ ] Team knows how to restart services
- [ ] Team knows backup/restore procedure
- [ ] On-call procedures documented

## Post-Deployment

### First 24 Hours
- [ ] Monitor for errors continuously
- [ ] Check logs regularly
- [ ] Monitor resource usage
- [ ] Verify data integrity
- [ ] Test backup restoration
- [ ] Run smoke tests

### First Week
- [ ] Performance baseline established
- [ ] Cost analysis completed
- [ ] User feedback collected
- [ ] Bug fixes applied
- [ ] Optimization tweaks made
- [ ] Team support rotation established

### Ongoing
- [ ] Weekly security updates applied
- [ ] Monthly performance review
- [ ] Quarterly disaster recovery drill
- [ ] Annual capacity planning
- [ ] Continuous monitoring maintained
- [ ] Backup integrity verified monthly

## Compliance & Compliance

### Data Protection
- [ ] GDPR compliance verified (if EU users)
- [ ] Data privacy policy available
- [ ] User data handling documented
- [ ] Data retention policy enforced

### Security Compliance
- [ ] Security audit completed
- [ ] Penetration testing scheduled
- [ ] Vulnerability scanning enabled
- [ ] Incident response plan documented

### Operational Compliance
- [ ] SLA documented
- [ ] Maintenance windows scheduled
- [ ] Change management process established
- [ ] Approval workflow for production changes

## Team Sign-Off

- [ ] Development Team Lead: _________________ Date: _______
- [ ] DevOps/Infrastructure Lead: _________________ Date: _______
- [ ] Security Team Lead: _________________ Date: _______
- [ ] Product Owner: _________________ Date: _______

## Notes

```
_________________________________________________________________
_________________________________________________________________
_________________________________________________________________
_________________________________________________________________
```

---

**Deployment Date**: _______________
**Deployed By**: _______________
**Version**: _______________
**Environment**: Production
