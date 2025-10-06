#!/bin/bash

# Postopus2 Auto Setup Script
# Автоматическая настройка VPS сервера для Postopus2

set -e

# Конфигурация подключения
VPS_HOST="217.107.34.231"
VPS_PORT="49290"
VPS_USER="root"
VPS_PASSWORD="Nitro@1941"
PROJECT_DIR="/opt/postopus2"

echo "🚀 Postopus2 Auto Setup Script"
echo "=============================="
echo ""

# Функция для выполнения команд на сервере
run_remote() {
    echo "📡 Выполняем: $1"
    sshpass -p "$VPS_PASSWORD" ssh -o StrictHostKeyChecking=no -p "$VPS_PORT" "$VPS_USER@$VPS_HOST" "$1"
}

# Функция для загрузки файлов
upload_file() {
    local local_file="$1"
    local remote_file="$2"
    
    if [ -f "$local_file" ]; then
        echo "📤 Загружаем: $local_file -> $remote_file"
        sshpass -p "$VPS_PASSWORD" scp -o StrictHostKeyChecking=no -P "$VPS_PORT" "$local_file" "$VPS_USER@$VPS_HOST:$remote_file"
    else
        echo "⚠️  Файл не найден: $local_file"
    fi
}

# Функция для загрузки директорий
upload_directory() {
    local local_dir="$1"
    local remote_dir="$2"
    
    if [ -d "$local_dir" ]; then
        echo "📤 Загружаем директорию: $local_dir -> $remote_dir"
        sshpass -p "$VPS_PASSWORD" scp -o StrictHostKeyChecking=no -P "$VPS_PORT" -r "$local_dir" "$VPS_USER@$VPS_HOST:$remote_dir"
    else
        echo "⚠️  Директория не найдена: $local_dir"
    fi
}

echo "🔍 Проверяем подключение к серверу..."
if run_remote "echo 'Connection successful'"; then
    echo "✅ Подключение к серверу установлено"
else
    echo "❌ Не удалось подключиться к серверу"
    echo "Убедитесь, что:"
    echo "1. Сервер доступен по указанному IP и порту"
    echo "2. SSH сервис запущен"
    echo "3. Данные для подключения корректны"
    exit 1
fi

echo ""
echo "📦 Обновляем систему..."
run_remote "apt update && apt upgrade -y"

echo ""
echo "🔧 Устанавливаем необходимые пакеты..."
run_remote "apt install -y curl wget git vim htop tree unzip software-properties-common apt-transport-https ca-certificates gnupg lsb-release sshpass"

echo ""
echo "🐳 Устанавливаем Docker..."
run_remote "curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg"
run_remote "echo 'deb [arch=\$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu \$(lsb_release -cs) stable' | tee /etc/apt/sources.list.d/docker.list > /dev/null"
run_remote "apt update"
run_remote "apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin"

echo ""
echo "🔧 Устанавливаем Docker Compose..."
run_remote "curl -L 'https://github.com/docker/compose/releases/latest/download/docker-compose-\$(uname -s)-\$(uname -m)' -o /usr/local/bin/docker-compose"
run_remote "chmod +x /usr/local/bin/docker-compose"

echo ""
echo "📁 Создаем структуру директорий..."
run_remote "mkdir -p $PROJECT_DIR"
run_remote "mkdir -p $PROJECT_DIR/{data,logs,backups,configs}"
run_remote "mkdir -p $PROJECT_DIR/data/{postgres,redis,uploads}"
run_remote "mkdir -p $PROJECT_DIR/logs/{app,nginx,monitoring}"
run_remote "mkdir -p $PROJECT_DIR/backups/{db,files}"
run_remote "mkdir -p $PROJECT_DIR/configs/{nginx,postgres,ssl,monitoring}"

echo ""
echo "🤖 Устанавливаем Ollama для ИИ..."
run_remote "curl -fsSL https://ollama.ai/install.sh | sh"

echo ""
echo "👤 Создаем пользователя для приложения..."
run_remote "useradd -r -s /bin/false postopus || echo 'Пользователь уже существует'"

echo ""
echo "🔥 Настраиваем firewall..."
run_remote "ufw allow 22/tcp"
run_remote "ufw allow 80/tcp"
run_remote "ufw allow 443/tcp"
run_remote "ufw allow 49290/tcp"
run_remote "ufw --force enable"

echo ""
echo "🌐 Создаем Docker сеть..."
run_remote "docker network create postopus-network || echo 'Сеть уже существует'"

echo ""
echo "📤 Загружаем файлы проекта..."

# Загружаем основные файлы
upload_file "docker-compose.yml" "$PROJECT_DIR/docker-compose.yml"
upload_file "env.example" "$PROJECT_DIR/.env"

# Загружаем конфигурационные файлы
upload_directory "configs" "$PROJECT_DIR/"

# Загружаем backend
upload_directory "backend" "$PROJECT_DIR/"

# Загружаем frontend
upload_directory "frontend" "$PROJECT_DIR/"

echo ""
echo "⚙️ Создаем systemd сервис..."
run_remote "cat > /etc/systemd/system/postopus2.service << 'EOF'
[Unit]
Description=Postopus2 Application
Requires=docker.service
After=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=$PROJECT_DIR
ExecStart=/usr/local/bin/docker-compose up -d
ExecStop=/usr/local/bin/docker-compose down
TimeoutStartSec=0

[Install]
WantedBy=multi-user.target
EOF"

echo ""
echo "💾 Создаем скрипт бэкапа..."
run_remote "mkdir -p $PROJECT_DIR/scripts"
run_remote "cat > $PROJECT_DIR/scripts/backup.sh << 'EOF'
#!/bin/bash
BACKUP_DIR=\"$PROJECT_DIR/backups\"
DATE=\$(date +%Y%m%d_%H%M%S)

# Бэкап базы данных
docker exec postopus2-postgres pg_dump -U postopus postopus > \$BACKUP_DIR/db/postopus_\$DATE.sql

# Бэкап файлов
tar -czf \$BACKUP_DIR/files/postopus_files_\$DATE.tar.gz $PROJECT_DIR/data/uploads

# Удаляем старые бэкапы (старше 7 дней)
find \$BACKUP_DIR -name \"*.sql\" -mtime +7 -delete
find \$BACKUP_DIR -name \"*.tar.gz\" -mtime +7 -delete

echo \"Бэкап завершен: \$DATE\"
EOF"

run_remote "chmod +x $PROJECT_DIR/scripts/backup.sh"

echo ""
echo "⏰ Настраиваем автоматические бэкапы..."
run_remote "echo '0 2 * * * root $PROJECT_DIR/scripts/backup.sh' > /etc/cron.d/postopus2-backup"

echo ""
echo "🔐 Устанавливаем права доступа..."
run_remote "chown -R root:root $PROJECT_DIR && chmod -R 755 $PROJECT_DIR"

echo ""
echo "🚀 Запускаем проект..."
run_remote "cd $PROJECT_DIR && docker-compose up -d"

echo ""
echo "⏳ Ждем запуска сервисов..."
sleep 30

echo ""
echo "🤖 Загружаем ИИ модель..."
run_remote "ollama pull qwen2.5:7b"

echo ""
echo "✅ Настройка завершена!"
echo ""
echo "📋 Проверяем статус сервисов..."
run_remote "cd $PROJECT_DIR && docker-compose ps"

echo ""
echo "🔗 Доступ к сервисам:"
echo "- API: http://$VPS_HOST:8000"
echo "- Frontend: http://$VPS_HOST:3000"
echo "- Grafana: http://$VPS_HOST:3001"
echo "- Prometheus: http://$VPS_HOST:9090"
echo ""
echo "📝 Полезные команды:"
echo "- Просмотр логов: docker-compose logs -f"
echo "- Остановка: docker-compose down"
echo "- Перезапуск: docker-compose restart"
echo ""
echo "⚠️  Не забудьте настроить переменные окружения в .env файле!"
echo "   nano $PROJECT_DIR/.env"
