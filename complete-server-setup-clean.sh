#!/bin/bash

# Postopus2 Complete Server Setup
# Full server setup for Postopus2 project

set -e

echo "Postopus2 Complete Server Setup"
echo "==============================="
echo ""

# Check if we are root
if [ "$EUID" -ne 0 ]; then
    echo "ERROR: Run script as root"
    exit 1
fi

# Update system
echo "INFO: Updating system..."
apt update && apt upgrade -y

# Install necessary packages
echo "INFO: Installing necessary packages..."
apt install -y \
    curl wget git vim nano htop tree unzip \
    software-properties-common apt-transport-https ca-certificates gnupg lsb-release \
    build-essential python3-dev python3-pip nodejs npm \
    openssh-server openssh-client \
    ufw fail2ban

# Configure SSH server
echo "INFO: Configuring SSH server..."
systemctl enable ssh
systemctl start ssh

# Create SSH configuration
cat > /etc/ssh/sshd_config.d/cursor.conf << 'EOF'
# Settings for Cursor Remote Development
Port 49290
PermitRootLogin yes
PasswordAuthentication yes
PubkeyAuthentication yes
X11Forwarding yes
AllowTcpForwarding yes
GatewayPorts yes
ClientAliveInterval 60
ClientAliveCountMax 3
TCPKeepAlive yes
MaxSessions 10
MaxStartups 10:30:60
LoginGraceTime 60
EOF

# Restart SSH
echo "INFO: Restarting SSH server..."
systemctl restart ssh

# Configure firewall
echo "INFO: Configuring firewall..."
ufw allow 22/tcp
ufw allow 49290/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 3000/tcp  # Frontend
ufw allow 8000/tcp  # Backend API
ufw allow 3001/tcp  # Grafana
ufw allow 9090/tcp  # Prometheus
ufw allow 11434/tcp # Ollama
ufw --force enable

# Install Docker
echo "INFO: Installing Docker..."
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt update
apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# Install Docker Compose
echo "INFO: Installing Docker Compose..."
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Create project structure
echo "INFO: Creating project structure..."
mkdir -p /opt/projects
mkdir -p /opt/projects/postopus2
mkdir -p /opt/projects/postopus2/{data,logs,backups,configs}
mkdir -p /opt/projects/postopus2/data/{postgres,redis,uploads}
mkdir -p /opt/projects/postopus2/logs/{app,nginx,monitoring}
mkdir -p /opt/projects/postopus2/backups/{db,files}
mkdir -p /opt/projects/postopus2/configs/{nginx,postgres,ssl,monitoring}

# Install Ollama for AI
echo "INFO: Installing Ollama..."
curl -fsSL https://ollama.ai/install.sh | sh

# Create development user
echo "INFO: Creating development user..."
useradd -m -s /bin/bash developer || echo "User already exists"
usermod -aG docker developer
usermod -aG sudo developer

# Set permissions
chown -R developer:developer /opt/projects

# Create symbolic links for convenience
ln -sf /opt/projects/postopus2 /home/developer/postopus2 || echo "Link already exists"

# Create Docker network for Postopus2
echo "INFO: Creating Docker network..."
docker network create postopus2-network || echo "Network already exists"

# Create shared Docker network for all projects
docker network create projects-network || echo "Network already exists"

# Configure fail2ban for security
echo "INFO: Configuring fail2ban..."
systemctl enable fail2ban
systemctl start fail2ban

# Create systemd service for Postopus2
cat > /etc/systemd/system/postopus2.service << 'EOF'
[Unit]
Description=Postopus2 Application
Requires=docker.service
After=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/opt/projects/postopus2
ExecStart=/usr/local/bin/docker-compose up -d
ExecStop=/usr/local/bin/docker-compose down
TimeoutStartSec=0

[Install]
WantedBy=multi-user.target
EOF

# Create backup script
mkdir -p /opt/projects/postopus2/scripts
cat > /opt/projects/postopus2/scripts/backup.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="/opt/projects/postopus2/backups"
DATE=$(date +%Y%m%d_%H%M%S)

# Database backup
docker exec postopus2-postgres pg_dump -U postopus postopus > $BACKUP_DIR/db/postopus_$DATE.sql

# Files backup
tar -czf $BACKUP_DIR/files/postopus_files_$DATE.tar.gz /opt/projects/postopus2/data/uploads

# Remove old backups (older than 7 days)
find $BACKUP_DIR -name "*.sql" -mtime +7 -delete
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete

echo "Backup completed: $DATE"
EOF

chmod +x /opt/projects/postopus2/scripts/backup.sh

# Configure cron for backups
echo "INFO: Configuring automatic backups..."
echo "0 2 * * * root /opt/projects/postopus2/scripts/backup.sh" > /etc/cron.d/postopus2-backup

echo "SUCCESS: Server setup completed!"
echo ""
echo "Service status:"
echo "- SSH: $(systemctl is-active ssh)"
echo "- Docker: $(systemctl is-active docker)"
echo "- Firewall: $(ufw status | head -1)"
echo "- Fail2ban: $(systemctl is-active fail2ban)"
echo ""
echo "Connection test:"
echo "ssh -p 49290 root@217.107.34.231"
echo "Password: Nitro@1941"
echo ""
echo "Project structure:"
echo "/opt/projects/"
echo "├── postopus2/          # Postopus2 project"
echo "├── future-project1/   # Future project 1"
echo "└── future-project2/   # Future project 2"
echo ""
echo "Docker networks:"
echo "- postopus2-network     # Network for Postopus2"
echo "- projects-network      # Shared network for all projects"
