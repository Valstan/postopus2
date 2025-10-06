#!/bin/bash

# Postopus2 VPS Setup Script
# Автоматическая настройка VPS для проекта Postopus2

set -e

echo "🚀 Начинаем настройку VPS для Postopus2..."

# Обновляем систему
echo "📦 Обновляем систему..."
sudo apt update && sudo apt upgrade -y

# Устанавливаем необходимые пакеты
echo "🔧 Устанавливаем необходимые пакеты..."
sudo apt install -y curl wget git vim htop tree unzip software-properties-common apt-transport-https ca-certificates gnupg lsb-release

# Устанавливаем Docker
echo "🐳 Устанавливаем Docker..."
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# Добавляем пользователя в группу docker
sudo usermod -aG docker $USER

# Устанавливаем Docker Compose
echo "🔧 Устанавливаем Docker Compose..."
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Создаем структуру директорий
echo "📁 Создаем структуру директорий..."
sudo mkdir -p /opt/postopus2
sudo mkdir -p /opt/postopus2/{data,logs,backups,configs}
sudo mkdir -p /opt/postopus2/data/{postgres,redis,uploads}
sudo mkdir -p /opt/postopus2/logs/{app,nginx,monitoring}
sudo mkdir -p /opt/postopus2/backups/{db,files}
sudo mkdir -p /opt/postopus2/configs/{nginx,ssl,monitoring}

# Устанавливаем права доступа
sudo chown -R $USER:$USER /opt/postopus2

# Создаем сеть Docker
echo "🌐 Создаем Docker сеть..."
docker network create postopus-network || echo "Сеть уже существует"

# Устанавливаем Ollama для ИИ
echo "🤖 Устанавливаем Ollama для ИИ..."
curl -fsSL https://ollama.ai/install.sh | sh

# Создаем пользователя для приложения
echo "👤 Создаем пользователя для приложения..."
sudo useradd -r -s /bin/false postopus || echo "Пользователь уже существует"

# Настраиваем firewall
echo "🔥 Настраиваем firewall..."
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable

# Создаем systemd сервис для мониторинга
echo "⚙️ Создаем systemd сервисы..."
sudo tee /etc/systemd/system/postopus2.service > /dev/null <<EOF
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
EOF

# Создаем cron задачу для бэкапов
echo "💾 Настраиваем автоматические бэкапы..."
sudo tee /etc/cron.d/postopus2-backup > /dev/null <<EOF
# Postopus2 автоматические бэкапы
0 2 * * * root /opt/postopus2/scripts/backup.sh
EOF

# Создаем скрипт бэкапа
sudo mkdir -p /opt/postopus2/scripts
sudo tee /opt/postopus2/scripts/backup.sh > /dev/null <<'EOF'
#!/bin/bash
BACKUP_DIR="/opt/postopus2/backups"
DATE=$(date +%Y%m%d_%H%M%S)

# Бэкап базы данных
docker exec postopus2-postgres pg_dump -U postopus postopus > $BACKUP_DIR/db/postopus_$DATE.sql

# Бэкап файлов
tar -czf $BACKUP_DIR/files/postopus_files_$DATE.tar.gz /opt/postopus2/data/uploads

# Удаляем старые бэкапы (старше 7 дней)
find $BACKUP_DIR -name "*.sql" -mtime +7 -delete
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete

echo "Бэкап завершен: $DATE"
EOF

sudo chmod +x /opt/postopus2/scripts/backup.sh

echo "✅ Настройка VPS завершена!"
echo ""
echo "📋 Следующие шаги:"
echo "1. Перезагрузите сервер: sudo reboot"
echo "2. После перезагрузки выполните: cd /opt/postopus2"
echo "3. Запустите проект: docker-compose up -d"
echo ""
echo "🔗 Полезные команды:"
echo "- Просмотр логов: docker-compose logs -f"
echo "- Остановка: docker-compose down"
echo "- Перезапуск: docker-compose restart"
echo ""
echo "⚠️  Не забудьте настроить переменные окружения в .env файле!"
