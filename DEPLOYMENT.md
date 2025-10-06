# Postopus2 - Инструкции по развертыванию на VPS

## 🚀 Быстрый старт

### 1. Подключение к серверу
```bash
ssh -p 49290 root@217.107.34.231
```

### 2. Настройка сервера
Выполните команды на сервере:

```bash
# Обновляем систему
apt update && apt upgrade -y

# Устанавливаем необходимые пакеты
apt install -y curl wget git vim htop tree unzip software-properties-common apt-transport-https ca-certificates gnupg lsb-release

# Устанавливаем Docker
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo 'deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable' | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt update
apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# Устанавливаем Docker Compose
curl -L 'https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)' -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Создаем структуру директорий
mkdir -p /opt/postopus2
mkdir -p /opt/postopus2/{data,logs,backups,configs}
mkdir -p /opt/postopus2/data/{postgres,redis,uploads}
mkdir -p /opt/postopus2/logs/{app,nginx,monitoring}
mkdir -p /opt/postopus2/backups/{db,files}
mkdir -p /opt/postopus2/configs/{nginx,postgres,ssl,monitoring}

# Устанавливаем Ollama для ИИ
curl -fsSL https://ollama.ai/install.sh | sh

# Настраиваем firewall
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 49290/tcp
ufw --force enable

# Создаем Docker сеть
docker network create postopus-network
```

### 3. Загрузка файлов проекта

Скопируйте все файлы проекта в директорию `/opt/postopus2/` на сервере:

```bash
# Переходим в директорию проекта
cd /opt/postopus2

# Создаем .env файл
cat > .env << 'EOF'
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
EOF
```

### 4. Настройка переменных окружения

Отредактируйте файл `.env` и укажите ваши данные:

```bash
nano .env
```

**Обязательно измените:**
- `POSTGRES_PASSWORD` - пароль для PostgreSQL
- `REDIS_PASSWORD` - пароль для Redis
- `SECRET_KEY` - секретный ключ приложения
- `VK_ACCESS_TOKEN` - токен доступа VK API
- `TELEGRAM_BOT_TOKEN` - токен Telegram бота
- `TELEGRAM_ADMIN_CHAT_ID` - ваш Telegram chat ID

### 5. Запуск проекта

```bash
# Переходим в директорию проекта
cd /opt/postopus2

# Запускаем проект
docker-compose up -d

# Проверяем статус
docker-compose ps

# Просматриваем логи
docker-compose logs -f
```

### 6. Инициализация ИИ модели

```bash
# Загружаем модель Qwen2.5
ollama pull qwen2.5:7b

# Проверяем доступные модели
ollama list
```

## 📊 Мониторинг

### Доступ к сервисам:
- **API**: http://217.107.34.231:8000
- **Frontend**: http://217.107.34.231:3000
- **Grafana**: http://217.107.34.231:3001
- **Prometheus**: http://217.107.34.231:9090

### Полезные команды:

```bash
# Просмотр логов
docker-compose logs -f backend
docker-compose logs -f celery-worker

# Перезапуск сервисов
docker-compose restart backend
docker-compose restart celery-worker

# Остановка проекта
docker-compose down

# Обновление проекта
docker-compose pull
docker-compose up -d

# Просмотр использования ресурсов
docker stats
```

## 🔧 Настройка

### Создание первого региона:

1. Откройте веб-интерфейс: http://217.107.34.231:3000
2. Перейдите в раздел "Регионы"
3. Создайте новый регион
4. Добавьте сообщества для мониторинга
5. Настройте параметры ИИ

### Настройка VK API:

1. Получите токен доступа VK API
2. Укажите его в файле `.env`
3. Перезапустите сервисы: `docker-compose restart`

### Настройка Telegram бота:

1. Создайте бота через @BotFather
2. Получите токен бота
3. Укажите токен и ваш chat ID в `.env`
4. Перезапустите сервисы

## 🚨 Устранение неполадок

### Проблемы с памятью:
```bash
# Проверяем использование памяти
free -h
docker stats

# Очищаем неиспользуемые образы
docker system prune -a
```

### Проблемы с базой данных:
```bash
# Проверяем подключение к PostgreSQL
docker-compose exec postgres psql -U postopus -d postopus -c "SELECT 1;"

# Просматриваем логи PostgreSQL
docker-compose logs postgres
```

### Проблемы с Redis:
```bash
# Проверяем подключение к Redis
docker-compose exec redis redis-cli ping

# Просматриваем логи Redis
docker-compose logs redis
```

### Проблемы с ИИ:
```bash
# Проверяем статус Ollama
curl http://localhost:11434/api/tags

# Перезапускаем Ollama
docker-compose restart ollama
```

## 📝 Логи и отладка

### Просмотр логов:
```bash
# Все логи
docker-compose logs -f

# Конкретный сервис
docker-compose logs -f backend
docker-compose logs -f celery-worker
docker-compose logs -f ollama

# Последние 100 строк
docker-compose logs --tail=100 backend
```

### Отладка:
```bash
# Включаем режим отладки
echo "DEBUG=true" >> .env
docker-compose restart backend

# Просматриваем переменные окружения
docker-compose exec backend env
```

## 🔄 Обновление

### Обновление проекта:
```bash
# Останавливаем проект
docker-compose down

# Обновляем образы
docker-compose pull

# Запускаем заново
docker-compose up -d
```

### Резервное копирование:
```bash
# Создаем бэкап базы данных
docker-compose exec postgres pg_dump -U postopus postopus > backup_$(date +%Y%m%d_%H%M%S).sql

# Создаем бэкап файлов
tar -czf files_backup_$(date +%Y%m%d_%H%M%S).tar.gz data/uploads/
```

## 📞 Поддержка

При возникновении проблем:
1. Проверьте логи: `docker-compose logs -f`
2. Проверьте статус сервисов: `docker-compose ps`
3. Проверьте использование ресурсов: `docker stats`
4. Проверьте подключения к внешним сервисам

**Важно**: Не забудьте изменить все пароли и токены в файле `.env` перед запуском в продакшене!
