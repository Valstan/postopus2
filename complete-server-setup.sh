#!/bin/bash

# Postopus2 Complete Server Setup
# Полная настройка сервера для проекта Postopus2

set -e

echo "🚀 Postopus2 Complete Server Setup"
echo "=================================="
echo ""

# Проверяем, что мы root
if [ "$EUID" -ne 0 ]; then
    echo "❌ Запустите скрипт от имени root"
    exit 1
fi

# Обновляем систему
echo "📦 Обновляем систему..."
apt update && apt upgrade -y

# Устанавливаем необходимые пакеты
echo "🛠️ Устанавливаем необходимые пакеты..."
apt install -y \
    curl wget git vim nano htop tree unzip \
    software-properties-common apt-transport-https ca-certificates gnupg lsb-release \
    build-essential python3-dev python3-pip nodejs npm \
    openssh-server openssh-client \
    ufw fail2ban

# Настраиваем SSH сервер
echo "🔐 Настраиваем SSH сервер..."
systemctl enable ssh
systemctl start ssh

# Создаем конфигурацию SSH
cat > /etc/ssh/sshd_config.d/cursor.conf << 'EOF'
# Настройки для Cursor Remote Development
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

# Перезапускаем SSH
echo "🔄 Перезапускаем SSH сервер..."
systemctl restart ssh

# Настраиваем firewall
echo "🔥 Настраиваем firewall..."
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

# Устанавливаем Docker
echo "🐳 Устанавливаем Docker..."
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt update
apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# Устанавливаем Docker Compose
echo "🔧 Устанавливаем Docker Compose..."
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Создаем структуру для проектов
echo "📁 Создаем структуру для проектов..."
mkdir -p /opt/projects
mkdir -p /opt/projects/postopus2
mkdir -p /opt/projects/postopus2/{data,logs,backups,configs}
mkdir -p /opt/projects/postopus2/data/{postgres,redis,uploads}
mkdir -p /opt/projects/postopus2/logs/{app,nginx,monitoring}
mkdir -p /opt/projects/postopus2/backups/{db,files}
mkdir -p /opt/projects/postopus2/configs/{nginx,postgres,ssl,monitoring}

# Устанавливаем Ollama для ИИ
echo "🤖 Устанавливаем Ollama..."
curl -fsSL https://ollama.ai/install.sh | sh

# Создаем пользователя для разработки
echo "👤 Создаем пользователя для разработки..."
useradd -m -s /bin/bash developer || echo "Пользователь уже существует"
usermod -aG docker developer
usermod -aG sudo developer

# Устанавливаем права
chown -R developer:developer /opt/projects

# Создаем символические ссылки для удобства
ln -sf /opt/projects/postopus2 /home/developer/postopus2 || echo "Ссылка уже существует"

# Создаем Docker сеть для Postopus2
echo "🌐 Создаем Docker сеть..."
docker network create postopus2-network || echo "Сеть уже существует"

# Создаем общую Docker сеть для всех проектов
docker network create projects-network || echo "Сеть уже существует"

# Настраиваем fail2ban для безопасности
echo "🛡️ Настраиваем fail2ban..."
systemctl enable fail2ban
systemctl start fail2ban

# Создаем systemd сервис для Postopus2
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

# Создаем скрипт бэкапа
mkdir -p /opt/projects/postopus2/scripts
cat > /opt/projects/postopus2/scripts/backup.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="/opt/projects/postopus2/backups"
DATE=$(date +%Y%m%d_%H%M%S)

# Бэкап базы данных
docker exec postopus2-postgres pg_dump -U postopus postopus > $BACKUP_DIR/db/postopus_$DATE.sql

# Бэкап файлов
tar -czf $BACKUP_DIR/files/postopus_files_$DATE.tar.gz /opt/projects/postopus2/data/uploads

# Удаляем старые бэкапы (старше 7 дней)
find $BACKUP_DIR -name "*.sql" -mtime +7 -delete
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete

echo "Бэкап завершен: $DATE"
EOF

chmod +x /opt/projects/postopus2/scripts/backup.sh

# Настраиваем cron для бэкапов
echo "⏰ Настраиваем автоматические бэкапы..."
echo "0 2 * * * root /opt/projects/postopus2/scripts/backup.sh" > /etc/cron.d/postopus2-backup

echo "✅ Настройка сервера завершена!"
echo ""
echo "📊 Статус сервисов:"
echo "- SSH: $(systemctl is-active ssh)"
echo "- Docker: $(systemctl is-active docker)"
echo "- Firewall: $(ufw status | head -1)"
echo "- Fail2ban: $(systemctl is-active fail2ban)"
echo ""
echo "🔗 Проверка подключения:"
echo "ssh -p 49290 root@217.107.34.231"
echo "Пароль: Nitro@1941"
echo ""
echo "📁 Структура проектов:"
echo "/opt/projects/"
echo "├── postopus2/          # Проект Postopus2"
echo "├── future-project1/   # Будущий проект 1"
echo "└── future-project2/   # Будущий проект 2"
echo ""
echo "🌐 Docker сети:"
echo "- postopus2-network     # Сеть для Postopus2"
echo "- projects-network      # Общая сеть для всех проектов"
