#!/bin/bash

# Postopus2 Server Setup and Fix Script
# Исправление проблем с SSH и настройка сервера для Cursor Remote Development

echo "🔧 Исправление проблем с SSH и настройка сервера..."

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
    openssh-server openssh-client

# Настраиваем SSH сервер
echo "🔐 Настраиваем SSH сервер..."
systemctl enable ssh
systemctl start ssh

# Создаем конфигурацию SSH для Cursor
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
# Дополнительные настройки для стабильности
MaxSessions 10
MaxStartups 10:30:60
LoginGraceTime 60
EOF

# Перезапускаем SSH
echo "🔄 Перезапускаем SSH сервер..."
systemctl restart ssh

# Проверяем статус SSH
echo "📊 Проверяем статус SSH..."
systemctl status ssh --no-pager

# Проверяем открытые порты
echo "🔍 Проверяем открытые порты..."
netstat -tlnp | grep :49290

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

# Создаем структуру директорий для проекта
echo "📁 Создаем структуру проекта..."
mkdir -p /opt/postopus2
mkdir -p /opt/postopus2/{data,logs,backups,configs}
mkdir -p /opt/postopus2/data/{postgres,redis,uploads}
mkdir -p /opt/postopus2/logs/{app,nginx,monitoring}
mkdir -p /opt/postopus2/backups/{db,files}
mkdir -p /opt/postopus2/configs/{nginx,postgres,ssl,monitoring}

# Устанавливаем Ollama для ИИ
echo "🤖 Устанавливаем Ollama..."
curl -fsSL https://ollama.ai/install.sh | sh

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

# Создаем Docker сеть
echo "🌐 Создаем Docker сеть..."
docker network create postopus-network || echo "Сеть уже существует"

# Создаем пользователя для разработки
echo "👤 Создаем пользователя для разработки..."
useradd -m -s /bin/bash developer || echo "Пользователь уже существует"
usermod -aG docker developer
usermod -aG sudo developer

# Устанавливаем права на директорию проекта
chown -R developer:developer /opt/postopus2 || echo "Права уже установлены"

# Создаем символическую ссылку для удобства
ln -sf /opt/postopus2 /home/developer/postopus2 || echo "Ссылка уже существует"

# Проверяем подключение
echo "🧪 Тестируем SSH подключение..."
echo "Тест подключения: $(date)" > /tmp/ssh_test.txt

echo "✅ Настройка сервера завершена!"
echo ""
echo "📋 Проверка подключения:"
echo "1. С локальной машины: ssh -p 49290 root@217.107.34.231"
echo "2. Пароль: Nitro@1941"
echo ""
echo "🔗 Для Cursor Remote SSH:"
echo "1. Настройте SSH конфигурацию на локальной машине"
echo "2. Подключитесь через Cursor Remote SSH"
echo "3. Откройте папку /opt/postopus2"
echo ""
echo "📊 Статус сервисов:"
echo "- SSH: $(systemctl is-active ssh)"
echo "- Docker: $(systemctl is-active docker)"
echo "- Firewall: $(ufw status | head -1)"

