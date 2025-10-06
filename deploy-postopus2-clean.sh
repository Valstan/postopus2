#!/bin/bash

# Postopus2 Project Deployment Script
# Script for deploying Postopus2 project to server

set -e

PROJECT_DIR="/opt/projects/postopus2"
VPS_HOST="217.107.34.231"
VPS_PORT="49290"
VPS_USER="root"
VPS_PASSWORD="Nitro@1941"

echo "Postopus2 Project Deployment"
echo "============================"
echo ""

# Function to execute commands on server
run_remote() {
    echo "Executing: $1"
    sshpass -p "$VPS_PASSWORD" ssh -o StrictHostKeyChecking=no -p "$VPS_PORT" "$VPS_USER@$VPS_HOST" "$1"
}

# Function to upload files
upload_file() {
    local local_file="$1"
    local remote_file="$2"
    
    if [ -f "$local_file" ]; then
        echo "Uploading: $local_file -> $remote_file"
        sshpass -p "$VPS_PASSWORD" scp -o StrictHostKeyChecking=no -P "$VPS_PORT" "$local_file" "$VPS_USER@$VPS_HOST:$remote_file"
    else
        echo "File not found: $local_file"
    fi
}

# Function to upload directories
upload_directory() {
    local local_dir="$1"
    local remote_dir="$2"
    
    if [ -d "$local_dir" ]; then
        echo "Uploading directory: $local_dir -> $remote_dir"
        sshpass -p "$VPS_PASSWORD" scp -o StrictHostKeyChecking=no -P "$VPS_PORT" -r "$local_dir" "$VPS_USER@$VPS_HOST:$remote_dir"
    else
        echo "Directory not found: $local_dir"
    fi
}

echo "Checking server connection..."
if run_remote "echo 'Connection successful'"; then
    echo "SUCCESS: Server connection established"
else
    echo "ERROR: Could not connect to server"
    echo "Make sure server is configured and accessible"
    exit 1
fi

echo ""
echo "Creating project structure on server..."
run_remote "mkdir -p $PROJECT_DIR"
run_remote "mkdir -p $PROJECT_DIR/{data,logs,backups,configs}"
run_remote "mkdir -p $PROJECT_DIR/data/{postgres,redis,uploads}"
run_remote "mkdir -p $PROJECT_DIR/logs/{app,nginx,monitoring}"
run_remote "mkdir -p $PROJECT_DIR/backups/{db,files}"
run_remote "mkdir -p $PROJECT_DIR/configs/{nginx,postgres,ssl,monitoring}"

echo ""
echo "Uploading project files..."

# Upload main files
upload_file "docker-compose-postopus2.yml" "$PROJECT_DIR/docker-compose.yml"
upload_file "env.example" "$PROJECT_DIR/.env"
upload_file "README.md" "$PROJECT_DIR/README.md"
upload_file "DEPLOYMENT.md" "$PROJECT_DIR/DEPLOYMENT.md"
upload_file "MULTI_PROJECT_ARCHITECTURE.md" "$PROJECT_DIR/MULTI_PROJECT_ARCHITECTURE.md"

# Upload configuration files
upload_directory "configs" "$PROJECT_DIR/"

# Upload backend
upload_directory "backend" "$PROJECT_DIR/"

# Upload frontend
upload_directory "frontend" "$PROJECT_DIR/"

echo ""
echo "Creating .env file on server..."
run_remote "cat > $PROJECT_DIR/.env << 'EOF'
# Postopus2 Environment Configuration
POSTGRES_PASSWORD=postopus_secure_password_change_this
REDIS_PASSWORD=redis_secure_password_change_this
SECRET_KEY=your-super-secret-key-change-this-in-production
VK_ACCESS_TOKEN=your_vk_access_token_here
VK_API_VERSION=5.131
TELEGRAM_BOT_TOKEN=your_telegram_bot_token_here
TELEGRAM_ADMIN_CHAT_ID=your_telegram_chat_id_here
OLLAMA_MODEL=qwen2.5:7b
AI_CONFIDENCE_THRESHOLD=0.7
DEBUG=false
LOG_LEVEL=INFO
MAX_POSTS_PER_REGION=20
POSTS_CHECK_INTERVAL=300
GRAFANA_PASSWORD=admin_password_change_this
PROMETHEUS_RETENTION=7d
BACKUP_RETENTION_DAYS=7
BACKUP_SCHEDULE=0 2 * * *
SSL_EMAIL=your-email@example.com
DOMAIN_NAME=your-domain.com
CELERY_WORKER_CONCURRENCY=2
MAX_MEMORY_USAGE=1G
MAX_CPU_USAGE=80%
EOF"

echo ""
echo "Setting permissions..."
run_remote "chown -R root:root $PROJECT_DIR && chmod -R 755 $PROJECT_DIR"

echo ""
echo "Creating Docker network for Postopus2..."
run_remote "docker network create postopus2-network || echo 'Network already exists'"

echo ""
echo "Starting project..."
run_remote "cd $PROJECT_DIR && docker-compose up -d"

echo ""
echo "Waiting for services to start..."
sleep 30

echo ""
echo "Loading AI model..."
run_remote "ollama pull qwen2.5:7b"

echo ""
echo "Checking service status..."
run_remote "cd $PROJECT_DIR && docker-compose ps"

echo ""
echo "SUCCESS: Project deployment completed!"
echo ""
echo "Access URLs:"
echo "- API: http://$VPS_HOST:8000"
echo "- Frontend: http://$VPS_HOST:3000"
echo "- Nginx: http://$VPS_HOST:8080"
echo "- Grafana: http://$VPS_HOST:3001"
echo "- Prometheus: http://$VPS_HOST:9090"
echo ""
echo "Next steps:"
echo "1. Configure environment variables in .env file"
echo "2. Restart project: docker-compose restart"
echo "3. Check logs: docker-compose logs -f"
echo ""
echo "Useful commands:"
echo "- View logs: docker-compose logs -f"
echo "- Stop: docker-compose down"
echo "- Restart: docker-compose restart"
echo "- Update: docker-compose pull && docker-compose up -d"
