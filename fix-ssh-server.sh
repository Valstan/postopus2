#!/bin/bash
# SSH Fix Script for VPS
# Скрипт для исправления SSH на VPS

echo "=== SSH Fix Script ==="
echo "Fixing SSH configuration on VPS..."

# Check SSH service status
echo "Checking SSH service status..."
systemctl status ssh

# Start SSH service if not running
echo "Starting SSH service..."
systemctl start ssh
systemctl enable ssh

# Check SSH configuration
echo "Checking SSH configuration..."
cat /etc/ssh/sshd_config | grep -E "Port|PermitRootLogin|PasswordAuthentication"

# Fix SSH configuration if needed
echo "Updating SSH configuration..."
cat > /etc/ssh/sshd_config << 'EOF'
# SSH Configuration for Postopus2 VPS
Port 49290
Protocol 2
HostKey /etc/ssh/ssh_host_rsa_key
HostKey /etc/ssh/ssh_host_ecdsa_key
HostKey /etc/ssh/ssh_host_ed25519_key

# Authentication
LoginGraceTime 120
PermitRootLogin yes
StrictModes yes
PubkeyAuthentication yes
PasswordAuthentication yes
PermitEmptyPasswords no
ChallengeResponseAuthentication no

# Logging
SyslogFacility AUTH
LogLevel INFO

# Security
X11Forwarding no
X11DisplayOffset 10
PrintMotd no
PrintLastLog yes
TCPKeepAlive yes
UsePrivilegeSeparation yes
MaxStartups 10:30:60
Banner /etc/ssh/banner

# Allow client to pass locale environment variables
AcceptEnv LANG LC_*

# Subsystem for SFTP
Subsystem sftp /usr/lib/openssh/sftp-server

# UsePAM
UsePAM yes
EOF

# Restart SSH service
echo "Restarting SSH service..."
systemctl restart ssh

# Check firewall status
echo "Checking firewall status..."
ufw status

# Allow SSH port in firewall
echo "Allowing SSH port in firewall..."
ufw allow 49290/tcp

# Check if SSH is listening
echo "Checking if SSH is listening on port 49290..."
netstat -tlnp | grep :49290
ss -tlnp | grep :49290

# Test SSH connection locally
echo "Testing SSH connection locally..."
ssh -o ConnectTimeout=5 -p 49290 root@localhost "echo 'SSH test successful'" || echo "SSH test failed"

echo "=== SSH Fix Complete ==="
echo "SSH should now be accessible on port 49290"
echo "Try connecting from Cursor now!"
