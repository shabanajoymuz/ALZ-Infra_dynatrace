#!/bin/bash

# Dynatrace OneAgent Installation Script
# This script installs and configures Dynatrace OneAgent on Ubuntu Linux

set -e

# Variables from Terraform
DYNATRACE_ENVIRONMENT_ID="${dynatrace_environment_id}"
DYNATRACE_API_TOKEN="${dynatrace_api_token}"
VM_ROLE="${vm_role}"

# Logging function
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a /var/log/dynatrace-install.log
}

log "Starting Dynatrace OneAgent installation for role: $VM_ROLE"

# Update system packages
log "Updating system packages..."
apt-get update -y
apt-get upgrade -y

# Install required packages
log "Installing required packages..."
apt-get install -y curl wget unzip htop

# Create dynatrace user and directories
log "Creating Dynatrace user and directories..."
useradd -r -s /bin/false dynatrace || true
mkdir -p /opt/dynatrace
mkdir -p /var/log/dynatrace
chown -R dynatrace:dynatrace /opt/dynatrace
chown -R dynatrace:dynatrace /var/log/dynatrace

# Download and install Dynatrace OneAgent
log "Downloading Dynatrace OneAgent..."
cd /tmp

# Construct the download URL
DOWNLOAD_URL="https://$DYNATRACE_ENVIRONMENT_ID.live.dynatrace.com/api/v1/deployment/installer/agent/unix/default/latest?arch=x86&flavor=default"

# Download the OneAgent installer
log "Downloading OneAgent installer..."
wget -O dynatrace-oneagent.sh --header="Authorization: Api-Token $DYNATRACE_API_TOKEN" "$DOWNLOAD_URL"

# Make the installer executable
chmod +x dynatrace-oneagent.sh

# Install OneAgent
log "Installing Dynatrace OneAgent..."
/bin/sh dynatrace-oneagent.sh --set-app-log-content-access=true --set-infra-only=false

# Configure OneAgent for specific role
log "Configuring OneAgent for $VM_ROLE role..."

# Create OneAgent configuration
cat > /var/lib/dynatrace/oneagent/agent/conf/custom.properties << EOF
# OneAgent Configuration for $VM_ROLE
[collector]
role=$VM_ROLE
hostgroup=$VM_ROLE-group

[connectivity]
networkzone=$VM_ROLE-zone

[host]
tags=Environment:production,Role:$VM_ROLE,Component:dynatrace
EOF

# Set proper permissions
chown dynatrace:dynatrace /var/lib/dynatrace/oneagent/agent/conf/custom.properties

# Start and enable OneAgent service
log "Starting OneAgent service..."
systemctl enable oneagent
systemctl start oneagent

# Verify installation
log "Verifying OneAgent installation..."
sleep 30

if systemctl is-active --quiet oneagent; then
    log "OneAgent service is running successfully"
else
    log "ERROR: OneAgent service failed to start"
    systemctl status oneagent
    exit 1
fi

# Install monitoring tools
log "Installing additional monitoring tools..."
apt-get install -y htop iotop nethogs

# Configure log rotation for OneAgent logs
cat > /etc/logrotate.d/dynatrace << EOF
/var/log/dynatrace/*.log {
    daily
    missingok
    rotate 14
    compress
    delaycompress
    notifempty
    copytruncate
}
EOF

# Create health check script
cat > /opt/dynatrace/health-check.sh << 'EOF'
#!/bin/bash
# Health check script for OneAgent

if systemctl is-active --quiet oneagent; then
    echo "OneAgent is running"
    exit 0
else
    echo "OneAgent is not running"
    exit 1
fi
EOF

chmod +x /opt/dynatrace/health-check.sh

# Setup simple web server for health checks
log "Setting up health check endpoint..."
apt-get install -y nginx

# Create health check endpoint
cat > /var/www/html/health << EOF
{
  "status": "healthy",
  "service": "dynatrace-oneagent",
  "timestamp": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "role": "$VM_ROLE"
}
EOF

# Configure nginx for health checks
cat > /etc/nginx/sites-available/health << EOF
server {
    listen 80;
    server_name _;
    
    location /health {
        root /var/www/html;
        add_header Content-Type application/json;
    }
    
    location / {
        return 404;
    }
}
EOF

# Enable health check site
ln -sf /etc/nginx/sites-available/health /etc/nginx/sites-enabled/health
rm -f /etc/nginx/sites-enabled/default

# Start nginx
systemctl enable nginx
systemctl restart nginx

# Final verification
log "Performing final verification..."
sleep 10

# Check OneAgent status
if ! systemctl is-active --quiet oneagent; then
    log "ERROR: OneAgent is not running after installation"
    exit 1
fi

# Check nginx status
if ! systemctl is-active --quiet nginx; then
    log "ERROR: Nginx is not running after installation"
    exit 1
fi

# Test health endpoint
if curl -f http://localhost/health > /dev/null 2>&1; then
    log "Health check endpoint is working"
else
    log "WARNING: Health check endpoint is not responding"
fi

log "Dynatrace OneAgent installation completed successfully"
log "OneAgent is configured for role: $VM_ROLE"
log "Health check available at: http://[VM_IP]/health"

# Clean up
rm -f /tmp/dynatrace-oneagent.sh

exit 0
