#!/bin/bash

# Postopus2 VPS Setup Script
# Скрипт для настройки VPS сервера

VPS_HOST="217.107.34.231"
VPS_PORT="49290"
VPS_USER="root"
VPS_PASSWORD="Nitro@1941"

echo "🚀 Подключаемся к VPS серверу..."

# Функция для выполнения команд на сервере
run_remote() {
    sshpass -p "$VPS_PASSWORD" ssh -o StrictHostKeyChecking=no -p "$VPS_PORT" "$VPS_USER@$VPS_HOST" "$1"
}

# Проверяем подключение
echo "📡 Проверяем подключение к серверу..."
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

# Проверяем систему
echo "🔍 Проверяем информацию о системе..."
run_remote "uname -a && cat /etc/os-release"

# Обновляем систему
echo "📦 Обновляем систему..."
run_remote "apt update && apt upgrade -y"

# Устанавливаем необходимые пакеты
echo "🔧 Устанавливаем необходимые пакеты..."
run_remote "apt install -y curl wget git vim htop tree unzip software-properties-common apt-transport-https ca-certificates gnupg lsb-release sshpass"

# Устанавливаем Docker
echo "🐳 Устанавливаем Docker..."
run_remote "curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg"
run_remote "echo 'deb [arch=\$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu \$(lsb_release -cs) stable' | tee /etc/apt/sources.list.d/docker.list > /dev/null"
run_remote "apt update"
run_remote "apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin"

# Добавляем пользователя в группу docker
run_remote "usermod -aG docker root"

# Устанавливаем Docker Compose
echo "🔧 Устанавливаем Docker Compose..."
run_remote "curl -L 'https://github.com/docker/compose/releases/latest/download/docker-compose-\$(uname -s)-\$(uname -m)' -o /usr/local/bin/docker-compose"
run_remote "chmod +x /usr/local/bin/docker-compose"

# Создаем структуру директорий
echo "📁 Создаем структуру директорий..."
run_remote "mkdir -p /opt/postopus2"
run_remote "mkdir -p /opt/postopus2/{data,logs,backups,configs}"
run_remote "mkdir -p /opt/postopus2/data/{postgres,redis,uploads}"
run_remote "mkdir -p /opt/postopus2/logs/{app,nginx,monitoring}"
run_remote "mkdir -p /opt/postopus2/backups/{db,files}"
run_remote "mkdir -p /opt/postopus2/configs/{nginx,postgres,ssl,monitoring}"

# Устанавливаем Ollama для ИИ
echo "🤖 Устанавливаем Ollama для ИИ..."
run_remote "curl -fsSL https://ollama.ai/install.sh | sh"

# Создаем пользователя для приложения
echo "👤 Создаем пользователя для приложения..."
run_remote "useradd -r -s /bin/false postopus || echo 'Пользователь уже существует'"

# Настраиваем firewall
echo "🔥 Настраиваем firewall..."
run_remote "ufw allow 22/tcp"
run_remote "ufw allow 80/tcp"
run_remote "ufw allow 443/tcp"
run_remote "ufw allow 49290/tcp"
run_remote "ufw --force enable"

# Создаем Docker сеть
echo "🌐 Создаем Docker сеть..."
run_remote "docker network create postopus-network || echo 'Сеть уже существует'"

# Создаем systemd сервис
echo "⚙️ Создаем systemd сервис..."
run_remote "cat > /etc/systemd/system/postopus2.service << 'EOF'
[Unit]
Description=Postopus2 Application
Requires=docker.service
After=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/opt/postopus2
ExecStart=/usr/local/bin/docker-compose up -d
ExecStop=/usr/local/bin/docker-compose down
TimeoutStartSec=0

[Install]
WantedBy=multi-user.target
EOF"

# Создаем скрипт бэкапа
echo "💾 Создаем скрипт бэкапа..."
run_remote "mkdir -p /opt/postopus2/scripts"
run_remote "cat > /opt/postopus2/scripts/backup.sh << 'EOF'
#!/bin/bash
BACKUP_DIR=\"/opt/postopus2/backups\"
DATE=\$(date +%Y%m%d_%H%M%S)

# Бэкап базы данных
docker exec postopus2-postgres pg_dump -U postopus postopus > \$BACKUP_DIR/db/postopus_\$DATE.sql

# Бэкап файлов
tar -czf \$BACKUP_DIR/files/postopus_files_\$DATE.tar.gz /opt/postopus2/data/uploads

# Удаляем старые бэкапы (старше 7 дней)
find \$BACKUP_DIR -name \"*.sql\" -mtime +7 -delete
find \$BACKUP_DIR -name \"*.tar.gz\" -mtime +7 -delete

echo \"Бэкап завершен: \$DATE\"
EOF"

run_remote "chmod +x /opt/postopus2/scripts/backup.sh"

# Настраиваем cron для бэкапов
echo "⏰ Настраиваем автоматические бэкапы..."
run_remote "echo '0 2 * * * root /opt/postopus2/scripts/backup.sh' > /etc/cron.d/postopus2-backup"

echo "✅ Настройка VPS завершена!"
echo ""
echo "📋 Следующие шаги:"
echo "1. Перезагрузите сервер: reboot"
echo "2. После перезагрузки перейдите в директорию: cd /opt/postopus2"
echo "3. Скопируйте файлы проекта на сервер"
echo "4. Запустите проект: docker-compose up -d"
echo ""
echo "🔗 Полезные команды:"
echo "- Просмотр логов: docker-compose logs -f"
echo "- Остановка: docker-compose down"
echo "- Перезапуск: docker-compose restart"
echo ""
echo "⚠️  Не забудьте настроить переменные окружения в .env файле!"
