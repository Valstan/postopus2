# Пошаговая инструкция по настройке удаленной разработки в Cursor

## 🎯 Что нужно сделать:

### 1. Настройка SSH конфигурации

**Windows:**
1. Откройте папку `C:\Users\YourName\.ssh\`
2. Если папки нет - создайте её
3. Создайте файл `config` (без расширения)
4. Добавьте в него:

```
Host postopus2-vps
    HostName 217.107.34.231
    Port 49290
    User root
    PreferredAuthentications password
    PubkeyAuthentication no
    ServerAliveInterval 60
    ServerAliveCountMax 3
    TCPKeepAlive yes
```

### 2. Настройка сервера

Выполните на сервере:

```bash
# Подключитесь к серверу
ssh -p 49290 root@217.107.34.231

# Выполните настройку (скопируйте и вставьте весь блок)
apt update && apt upgrade -y
apt install -y curl wget git vim nano htop tree unzip software-properties-common apt-transport-https ca-certificates gnupg lsb-release build-essential python3-dev python3-pip nodejs npm openssh-server
systemctl enable ssh
systemctl start ssh
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt update
apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose
mkdir -p /opt/postopus2/{data,logs,backups,configs}
mkdir -p /opt/postopus2/data/{postgres,redis,uploads}
mkdir -p /opt/postopus2/logs/{app,nginx,monitoring}
mkdir -p /opt/postopus2/backups/{db,files}
mkdir -p /opt/postopus2/configs/{nginx,postgres,ssl,monitoring}
curl -fsSL https://ollama.ai/install.sh | sh
ufw allow 22/tcp
ufw allow 49290/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 3000/tcp
ufw allow 8000/tcp
ufw allow 3001/tcp
ufw allow 9090/tcp
ufw allow 11434/tcp
ufw --force enable
docker network create postopus-network || echo "Сеть уже существует"
echo "✅ Настройка сервера завершена!"
```

### 3. Подключение через Cursor

1. **Откройте Cursor**
2. **Нажмите Ctrl+Shift+P**
3. **Введите "Remote-SSH: Connect to Host"**
4. **Выберите "postopus2-vps"**
5. **Введите пароль: Nitro@1941**
6. **Дождитесь подключения**

### 4. Открытие проекта

1. **После подключения нажмите Ctrl+Shift+P**
2. **Введите "File: Open Folder"**
3. **Выберите папку: /opt/postopus2**
4. **Нажмите OK**

### 5. Установка расширений

Cursor предложит установить:
- Remote - SSH
- Python
- TypeScript
- Docker

Нажмите "Install" для всех.

### 6. Загрузка файлов проекта

После подключения скопируйте все файлы проекта в папку `/opt/postopus2/` на сервере.

### 7. Запуск проекта

В терминале Cursor выполните:

```bash
cd /opt/postopus2
nano .env  # Настройте переменные окружения
docker-compose up -d
ollama pull qwen2.5:7b
```

## 🔍 Проверка подключения

После настройки проверьте:

```bash
# Проверьте SSH
systemctl status ssh

# Проверьте Docker
docker --version
docker-compose --version

# Проверьте порты
netstat -tlnp | grep :49290
```

## 🚨 Если что-то не работает:

1. **Перезапустите Cursor**
2. **Проверьте SSH конфигурацию**
3. **Попробуйте подключиться через обычный SSH:**
   ```bash
   ssh -p 49290 root@217.107.34.231
   ```
4. **Проверьте логи SSH на сервере:**
   ```bash
   journalctl -u ssh -f
   ```

## 📊 После успешного подключения:

- **API**: http://217.107.34.231:8000
- **Frontend**: http://217.107.34.231:3000
- **Grafana**: http://217.107.34.231:3001
- **Prometheus**: http://217.107.34.231:9090
