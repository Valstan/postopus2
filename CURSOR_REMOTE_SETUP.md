# Настройка удаленной разработки в Cursor

## 🎯 Подключение к VPS через Cursor Remote SSH

### Шаг 1: Настройка SSH конфигурации

#### Windows:
1. Откройте папку `C:\Users\YourName\.ssh\`
2. Создайте или отредактируйте файл `config`
3. Добавьте следующую конфигурацию:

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

#### Linux/macOS:
1. Откройте файл `~/.ssh/config`
2. Добавьте ту же конфигурацию

### Шаг 2: Настройка сервера

Выполните на сервере команды из файла `setup-server-for-remote-dev.sh`:

```bash
# Подключитесь к серверу
ssh -p 49290 root@217.107.34.231

# Выполните настройку
curl -fsSL https://raw.githubusercontent.com/your-repo/setup-server-for-remote-dev.sh | bash
```

### Шаг 3: Подключение через Cursor

1. **Откройте Cursor**
2. **Нажмите Ctrl+Shift+P** (или Cmd+Shift+P на Mac)
3. **Введите "Remote-SSH: Connect to Host"**
4. **Выберите "postopus2-vps"** из списка
5. **Введите пароль:** `Nitro@1941`
6. **Дождитесь подключения**

### Шаг 4: Открытие проекта

1. **После подключения нажмите Ctrl+Shift+P**
2. **Введите "File: Open Folder"**
3. **Выберите папку:** `/opt/postopus2`
4. **Нажмите OK**

### Шаг 5: Установка расширений

Cursor автоматически предложит установить необходимые расширения для удаленной разработки:
- **Remote - SSH**
- **Python** (для backend)
- **TypeScript** (для frontend)
- **Docker** (для контейнеров)

## 🔧 Дополнительные настройки

### Настройка терминала

1. **Откройте терминал в Cursor** (Ctrl+`)
2. **Убедитесь, что вы в правильной директории:**
   ```bash
   pwd
   # Должно показать: /opt/postopus2
   ```

### Настройка Git

```bash
# Настройте Git на сервере
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

### Настройка Docker

```bash
# Проверьте Docker
docker --version
docker-compose --version

# Проверьте сеть
docker network ls | grep postopus
```

## 🚀 Запуск проекта

После настройки удаленной разработки:

1. **Загрузите файлы проекта** в `/opt/postopus2/`
2. **Настройте .env файл:**
   ```bash
   nano .env
   ```
3. **Запустите проект:**
   ```bash
   docker-compose up -d
   ```
4. **Проверьте статус:**
   ```bash
   docker-compose ps
   ```

## 🔍 Отладка подключения

### Проблемы с SSH:

```bash
# Проверьте статус SSH на сервере
systemctl status ssh

# Проверьте логи SSH
journalctl -u ssh -f

# Проверьте открытые порты
netstat -tlnp | grep :49290
```

### Проблемы с Cursor:

1. **Перезапустите Cursor**
2. **Очистите кеш SSH:** `ssh-keygen -R 217.107.34.231`
3. **Попробуйте подключиться заново**

## 📊 Мониторинг

После запуска проекта доступны:
- **API**: http://217.107.34.231:8000
- **Frontend**: http://217.107.34.231:3000
- **Grafana**: http://217.107.34.231:3001
- **Prometheus**: http://217.107.34.231:9090

## 💡 Полезные команды

```bash
# Просмотр логов
docker-compose logs -f

# Перезапуск сервисов
docker-compose restart

# Остановка проекта
docker-compose down

# Обновление проекта
docker-compose pull && docker-compose up -d
```

## 🔒 Безопасность

Для продакшена рекомендуется:
1. **Использовать SSH ключи** вместо паролей
2. **Настроить fail2ban** для защиты от брутфорса
3. **Использовать нестандартный порт SSH**
4. **Настроить VPN** для доступа к серверу
