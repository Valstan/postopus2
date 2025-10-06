#!/bin/bash

# Postopus2 File Upload Script
# Скрипт для загрузки файлов проекта на VPS

VPS_HOST="217.107.34.231"
VPS_PORT="49290"
VPS_USER="root"
VPS_PASSWORD="Nitro@1941"
PROJECT_DIR="/opt/postopus2"

echo "📤 Postopus2 File Upload Script"
echo "==============================="
echo ""

# Проверяем наличие sshpass
if ! command -v sshpass &> /dev/null; then
    echo "❌ sshpass не установлен. Установите его:"
    echo "Ubuntu/Debian: sudo apt install sshpass"
    echo "CentOS/RHEL: sudo yum install sshpass"
    echo "macOS: brew install sshpass"
    exit 1
fi

# Функция для загрузки файлов
upload_file() {
    local local_file="$1"
    local remote_file="$2"
    
    if [ -f "$local_file" ]; then
        echo "📁 Загружаем: $local_file -> $remote_file"
        sshpass -p "$VPS_PASSWORD" scp -o StrictHostKeyChecking=no -P "$VPS_PORT" "$local_file" "$VPS_USER@$VPS_HOST:$remote_file"
        if [ $? -eq 0 ]; then
            echo "✅ Успешно загружено"
        else
            echo "❌ Ошибка загрузки"
        fi
    else
        echo "⚠️  Файл не найден: $local_file"
    fi
}

# Функция для загрузки директорий
upload_directory() {
    local local_dir="$1"
    local remote_dir="$2"
    
    if [ -d "$local_dir" ]; then
        echo "📁 Загружаем директорию: $local_dir -> $remote_dir"
        sshpass -p "$VPS_PASSWORD" scp -o StrictHostKeyChecking=no -P "$VPS_PORT" -r "$local_dir" "$VPS_USER@$VPS_HOST:$remote_dir"
        if [ $? -eq 0 ]; then
            echo "✅ Успешно загружено"
        else
            echo "❌ Ошибка загрузки"
        fi
    else
        echo "⚠️  Директория не найдена: $local_dir"
    fi
}

echo "🔍 Проверяем подключение к серверу..."
if sshpass -p "$VPS_PASSWORD" ssh -o StrictHostKeyChecking=no -p "$VPS_PORT" "$VPS_USER@$VPS_HOST" "echo 'Connection successful'"; then
    echo "✅ Подключение к серверу установлено"
else
    echo "❌ Не удалось подключиться к серверу"
    exit 1
fi

echo ""
echo "📤 Загружаем файлы проекта..."

# Загружаем основные файлы
upload_file "docker-compose.yml" "$PROJECT_DIR/docker-compose.yml"
upload_file "env.example" "$PROJECT_DIR/.env"
upload_file "README.md" "$PROJECT_DIR/README.md"
upload_file "DEPLOYMENT.md" "$PROJECT_DIR/DEPLOYMENT.md"

# Загружаем конфигурационные файлы
upload_directory "configs" "$PROJECT_DIR/"

# Загружаем backend
upload_directory "backend" "$PROJECT_DIR/"

# Загружаем frontend
upload_directory "frontend" "$PROJECT_DIR/"

echo ""
echo "🔐 Устанавливаем права доступа..."
sshpass -p "$VPS_PASSWORD" ssh -o StrictHostKeyChecking=no -p "$VPS_PORT" "$VPS_USER@$VPS_HOST" "chown -R root:root $PROJECT_DIR && chmod -R 755 $PROJECT_DIR"

echo ""
echo "✅ Загрузка файлов завершена!"
echo ""
echo "📋 Следующие шаги:"
echo "1. Подключитесь к серверу: ssh -p $VPS_PORT $VPS_USER@$VPS_HOST"
echo "2. Перейдите в директорию проекта: cd $PROJECT_DIR"
echo "3. Настройте переменные окружения: nano .env"
echo "4. Запустите проект: docker-compose up -d"
echo "5. Загрузите ИИ модель: ollama pull qwen2.5:7b"
