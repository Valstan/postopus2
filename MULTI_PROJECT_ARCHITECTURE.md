# Архитектура мультипроектности на VPS

## 🏗️ Структура сервера

```
/opt/projects/
├── postopus2/                    # Проект Postopus2
│   ├── docker-compose.yml        # Docker конфигурация
│   ├── .env                      # Переменные окружения
│   ├── backend/                  # Backend код
│   ├── frontend/                 # Frontend код
│   ├── configs/                  # Конфигурации
│   ├── data/                     # Данные (БД, файлы)
│   ├── logs/                     # Логи
│   └── backups/                  # Бэкапы
│
├── news-sites/                   # Будущий проект новостных сайтов
│   ├── docker-compose.yml
│   ├── .env
│   ├── wordpress/               # WordPress сайты
│   ├── nginx/                   # Nginx конфигурации
│   └── ssl/                     # SSL сертификаты
│
├── interactive-apps/             # Будущий проект интерактивных приложений
│   ├── docker-compose.yml
│   ├── .env
│   ├── apps/                    # Приложения
│   └── shared/                  # Общие ресурсы
│
└── shared/                      # Общие ресурсы
    ├── nginx/                   # Общий Nginx
    ├── ssl/                     # Общие SSL сертификаты
    └── monitoring/              # Общий мониторинг
```

## 🐳 Docker архитектура

### Сети Docker:
- **postopus2-network** - изолированная сеть для Postopus2
- **news-sites-network** - сеть для новостных сайтов
- **interactive-apps-network** - сеть для интерактивных приложений
- **projects-network** - общая сеть для взаимодействия между проектами

### Порты:
- **Postopus2**: 8000 (API), 3000 (Frontend), 3001 (Grafana), 9090 (Prometheus)
- **News Sites**: 8080, 8081, 8082... (разные сайты)
- **Interactive Apps**: 5000, 5001, 5002... (разные приложения)
- **Shared Nginx**: 80, 443 (общий прокси)

## 🔧 Управление проектами

### Создание нового проекта:

1. **Создать директорию:**
   ```bash
   mkdir -p /opt/projects/new-project
   cd /opt/projects/new-project
   ```

2. **Создать docker-compose.yml:**
   ```yaml
   version: '3.8'
   services:
     app:
       image: nginx:alpine
       ports:
         - "8080:80"
       networks:
         - new-project-network
   
   networks:
     new-project-network:
       driver: bridge
   ```

3. **Создать .env файл:**
   ```bash
   echo "PROJECT_NAME=new-project" > .env
   ```

4. **Запустить проект:**
   ```bash
   docker-compose up -d
   ```

### Подключение через Cursor:

1. **Для Postopus2:**
   - Host: postopus2-vps
   - Folder: /opt/projects/postopus2

2. **Для нового проекта:**
   - Host: postopus2-vps  
   - Folder: /opt/projects/new-project

## 🌐 Общий Nginx прокси

### Конфигурация общего Nginx:

```nginx
# /opt/projects/shared/nginx/nginx.conf
upstream postopus2_backend {
    server 127.0.0.1:8000;
}

upstream postopus2_frontend {
    server 127.0.0.1:3000;
}

upstream news_sites {
    server 127.0.0.1:8080;
}

server {
    listen 80;
    server_name postopus2.yourdomain.com;
    
    location / {
        proxy_pass http://postopus2_frontend;
    }
    
    location /api/ {
        proxy_pass http://postopus2_backend;
    }
}

server {
    listen 80;
    server_name news.yourdomain.com;
    
    location / {
        proxy_pass http://news_sites;
    }
}
```

## 📊 Мониторинг

### Общий мониторинг для всех проектов:

```yaml
# /opt/projects/shared/monitoring/docker-compose.yml
version: '3.8'
services:
  prometheus:
    image: prom/prometheus
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml
    networks:
      - projects-network

  grafana:
    image: grafana/grafana
    ports:
      - "3001:3000"
    networks:
      - projects-network
```

## 🔒 Безопасность

### Изоляция проектов:

1. **Отдельные Docker сети** для каждого проекта
2. **Отдельные пользователи** для каждого проекта
3. **Отдельные SSL сертификаты**
4. **Общий fail2ban** для защиты SSH

### Права доступа:

```bash
# Создание пользователя для проекта
useradd -m -s /bin/bash project-user
usermod -aG docker project-user
chown -R project-user:project-user /opt/projects/new-project
```

## 🚀 Развертывание

### Скрипт для создания нового проекта:

```bash
#!/bin/bash
PROJECT_NAME=$1
PROJECT_PORT=$2

if [ -z "$PROJECT_NAME" ] || [ -z "$PROJECT_PORT" ]; then
    echo "Использование: $0 <project-name> <port>"
    exit 1
fi

# Создаем директорию
mkdir -p /opt/projects/$PROJECT_NAME
cd /opt/projects/$PROJECT_NAME

# Создаем docker-compose.yml
cat > docker-compose.yml << EOF
version: '3.8'
services:
  app:
    image: nginx:alpine
    ports:
      - "$PROJECT_PORT:80"
    networks:
      - ${PROJECT_NAME}-network

networks:
  ${PROJECT_NAME}-network:
    driver: bridge
EOF

# Создаем .env
echo "PROJECT_NAME=$PROJECT_NAME" > .env
echo "PROJECT_PORT=$PROJECT_PORT" >> .env

# Создаем пользователя
useradd -m -s /bin/bash $PROJECT_NAME-user || echo "Пользователь уже существует"
usermod -aG docker $PROJECT_NAME-user
chown -R $PROJECT_NAME-user:$PROJECT_NAME-user /opt/projects/$PROJECT_NAME

echo "✅ Проект $PROJECT_NAME создан на порту $PROJECT_PORT"
```

## 📋 Преимущества такой архитектуры:

1. **Изоляция** - каждый проект работает независимо
2. **Масштабируемость** - легко добавлять новые проекты
3. **Безопасность** - отдельные сети и пользователи
4. **Удобство** - один сервер для всех проектов
5. **Экономия** - не нужно покупать отдельные VPS
6. **Мониторинг** - общий мониторинг всех проектов
7. **Бэкапы** - централизованные бэкапы
