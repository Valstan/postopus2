#!/bin/bash

# Postopus2 Project Upload Script
# Скрипт для загрузки файлов проекта на VPS

VPS_HOST="217.107.34.231"
VPS_PORT="49290"
VPS_USER="root"
VPS_PASSWORD="Nitro@1941"
PROJECT_DIR="/opt/postopus2"

echo "📤 Загружаем файлы проекта на VPS сервер..."

# Функция для загрузки файлов
upload_file() {
    local local_file="$1"
    local remote_file="$2"
    
    if [ -f "$local_file" ]; then
        echo "📁 Загружаем: $local_file -> $remote_file"
        sshpass -p "$VPS_PASSWORD" scp -o StrictHostKeyChecking=no -P "$VPS_PORT" "$local_file" "$VPS_USER@$VPS_HOST:$remote_file"
    else
        echo "⚠️  Файл не найден: $local_file"
    fi
}

# Функция для загрузки директории
upload_directory() {
    local local_dir="$1"
    local remote_dir="$2"
    
    if [ -d "$local_dir" ]; then
        echo "📁 Загружаем директорию: $local_dir -> $remote_dir"
        sshpass -p "$VPS_PASSWORD" scp -o StrictHostKeyChecking=no -P "$VPS_PORT" -r "$local_dir" "$VPS_USER@$VPS_HOST:$remote_dir"
    else
        echo "⚠️  Директория не найдена: $local_dir"
    fi
}

# Создаем директории на сервере
echo "📁 Создаем структуру директорий на сервере..."
sshpass -p "$VPS_PASSWORD" ssh -o StrictHostKeyChecking=no -p "$VPS_PORT" "$VPS_USER@$VPS_HOST" "mkdir -p $PROJECT_DIR/{backend,frontend,configs,data,logs,backups,scripts}"

# Загружаем основные файлы
upload_file "docker-compose.yml" "$PROJECT_DIR/docker-compose.yml"
upload_file "env.example" "$PROJECT_DIR/.env"

# Загружаем конфигурационные файлы
upload_directory "configs" "$PROJECT_DIR/"

# Загружаем backend
upload_directory "backend" "$PROJECT_DIR/"

# Загружаем frontend
upload_directory "frontend" "$PROJECT_DIR/"

# Загружаем скрипты
upload_directory "scripts" "$PROJECT_DIR/"

# Создаем .env файл на сервере
echo "⚙️ Создаем .env файл на сервере..."
sshpass -p "$VPS_PASSWORD" ssh -o StrictHostKeyChecking=no -p "$VPS_PORT" "$VPS_USER@$VPS_HOST" "cat > $PROJECT_DIR/.env << 'EOF'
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

# Устанавливаем права доступа
echo "🔐 Устанавливаем права доступа..."
sshpass -p "$VPS_PASSWORD" ssh -o StrictHostKeyChecking=no -p "$VPS_PORT" "$VPS_USER@$VPS_HOST" "chown -R root:root $PROJECT_DIR && chmod -R 755 $PROJECT_DIR"

echo "✅ Загрузка файлов завершена!"
echo ""
echo "📋 Следующие шаги:"
echo "1. Подключитесь к серверу: ssh -p $VPS_PORT $VPS_USER@$VPS_HOST"
echo "2. Перейдите в директорию проекта: cd $PROJECT_DIR"
echo "3. Настройте переменные окружения в .env файле"
echo "4. Запустите проект: docker-compose up -d"
echo ""
echo "🔗 Полезные команды:"
echo "- Просмотр логов: docker-compose logs -f"
echo "- Остановка: docker-compose down"
echo "- Перезапуск: docker-compose restart"
