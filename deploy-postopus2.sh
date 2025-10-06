#!/bin/bash
# Postopus2 Deployment Script
# Скрипт для развертывания проекта Postopus2

set -e

echo "=== Postopus2 Deployment Script ==="
echo "Starting deployment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
PROJECT_DIR="/opt/projects/postopus2"
COMPOSE_FILE="docker-compose.yml"
ENV_FILE=".env"

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    print_error "Please run as root or with sudo"
    exit 1
fi

# Navigate to project directory
cd "$PROJECT_DIR" || {
    print_error "Project directory not found: $PROJECT_DIR"
    exit 1
}

print_status "Working directory: $(pwd)"

# Check if Docker is running
if ! docker info >/dev/null 2>&1; then
    print_error "Docker is not running"
    exit 1
fi

print_status "Docker is running"

# Check if docker-compose file exists
if [ ! -f "$COMPOSE_FILE" ]; then
    print_error "Docker Compose file not found: $COMPOSE_FILE"
    exit 1
fi

print_status "Docker Compose file found"

# Check if .env file exists
if [ ! -f "$ENV_FILE" ]; then
    print_warning "Environment file not found: $ENV_FILE"
    print_status "Creating default environment file..."
    
    cat > "$ENV_FILE" << 'EOF'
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
REGIONS_COUNT=50
TELEGRAM_CHANNELS_COUNT=10
WORDPRESS_SITES_COUNT=10
PROMETHEUS_ENABLED=true
GRAFANA_ENABLED=true
EOF
    
    print_warning "Please update the .env file with your actual configuration"
fi

# Stop existing containers
print_status "Stopping existing containers..."
docker-compose down --remove-orphans || true

# Pull latest images
print_status "Pulling latest Docker images..."
docker-compose pull

# Build custom images
print_status "Building custom images..."
docker-compose build --no-cache

# Start services in order
print_status "Starting database services..."
docker-compose up -d postgres redis

# Wait for database to be ready
print_status "Waiting for database to be ready..."
sleep 10

# Check database health
print_status "Checking database health..."
for i in {1..30}; do
    if docker-compose exec -T postgres pg_isready -U postopus >/dev/null 2>&1; then
        print_status "Database is ready"
        break
    fi
    if [ $i -eq 30 ]; then
        print_error "Database failed to start"
        exit 1
    fi
    sleep 2
done

# Start Ollama
print_status "Starting Ollama service..."
docker-compose up -d ollama

# Wait for Ollama to be ready
print_status "Waiting for Ollama to be ready..."
sleep 15

# Download AI model
print_status "Downloading AI model..."
docker-compose exec -T ollama ollama pull qwen2.5:7b || {
    print_warning "Failed to download AI model, continuing without it"
}

# Start backend
print_status "Starting backend service..."
docker-compose up -d backend

# Wait for backend to be ready
print_status "Waiting for backend to be ready..."
sleep 10

# Check backend health
print_status "Checking backend health..."
for i in {1..30}; do
    if curl -f http://localhost:8000/health >/dev/null 2>&1; then
        print_status "Backend is ready"
        break
    fi
    if [ $i -eq 30 ]; then
        print_warning "Backend health check failed, continuing..."
    fi
    sleep 2
done

# Start frontend
print_status "Starting frontend service..."
docker-compose up -d frontend

# Start nginx
print_status "Starting nginx service..."
docker-compose up -d nginx

# Wait for all services to be ready
print_status "Waiting for all services to be ready..."
sleep 10

# Check service status
print_status "Checking service status..."
docker-compose ps

# Show logs
print_status "Recent logs:"
docker-compose logs --tail=20

# Show access information
print_status "=== Deployment Complete ==="
echo ""
print_status "Services are running:"
echo "  - Backend API: http://localhost:8000"
echo "  - Frontend: http://localhost:3000"
echo "  - Nginx: http://localhost:80"
echo "  - Database: localhost:5432"
echo "  - Redis: localhost:6379"
echo "  - Ollama: http://localhost:11434"
echo ""
print_status "API Documentation: http://localhost:8000/docs"
print_status "Health Check: http://localhost:8000/health"
echo ""
print_warning "Don't forget to:"
echo "  1. Update .env file with your API keys"
echo "  2. Configure SSL certificates"
echo "  3. Set up monitoring alerts"
echo "  4. Configure backup schedules"
echo ""
print_status "Deployment completed successfully!"