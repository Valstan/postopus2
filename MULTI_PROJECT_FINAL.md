# 🎯 Архитектура мультипроектности на VPS

## 📋 Ответ на ваш вопрос

**Да, каждый проект будет в отдельной папке с собственными Docker контейнерами!**

### 🏗️ Структура сервера:

```
/opt/projects/
├── postopus2/                    # Проект Postopus2
│   ├── docker-compose.yml        # Собственные контейнеры
│   ├── backend/                  # Backend код
│   ├── frontend/                 # Frontend код
│   ├── data/                     # Данные (БД, файлы)
│   └── logs/                     # Логи
│
├── news-sites/                   # Будущий проект новостных сайтов
│   ├── docker-compose.yml        # Собственные контейнеры
│   ├── wordpress/               # WordPress сайты
│   └── nginx/                   # Nginx конфигурации
│
└── interactive-apps/             # Будущий проект интерактивных приложений
    ├── docker-compose.yml        # Собственные контейнеры
    └── apps/                    # Приложения
```

## 🐳 Docker архитектура

### Каждый проект имеет:
- **Отдельную Docker сеть** (postopus2-network, news-sites-network, etc.)
- **Отдельные порты** (Postopus2: 8000, 3000, 8080; News Sites: 8081, 8082, etc.)
- **Отдельные контейнеры** (postopus2-backend, news-sites-wordpress, etc.)
- **Отдельные данные** (postgres_data, redis_data для каждого проекта)

### Порты по проектам:
- **Postopus2**: 8000 (API), 3000 (Frontend), 8080 (Nginx), 3001 (Grafana), 9090 (Prometheus)
- **News Sites**: 8081, 8082, 8083... (разные сайты)
- **Interactive Apps**: 5000, 5001, 5002... (разные приложения)

## 🔧 Работа с проектами в Cursor

### Для Postopus2:
1. **SSH конфигурация**: `postopus2-vps`
2. **Папка проекта**: `/opt/projects/postopus2`
3. **Docker команды**: `cd /opt/projects/postopus2 && docker-compose up -d`

### Для нового проекта (например, News Sites):
1. **SSH конфигурация**: `postopus2-vps` (тот же сервер)
2. **Папка проекта**: `/opt/projects/news-sites`
3. **Docker команды**: `cd /opt/projects/news-sites && docker-compose up -d`

## 🚀 Создание нового проекта

### Шаг 1: Создать директорию
```bash
mkdir -p /opt/projects/new-project
cd /opt/projects/new-project
```

### Шаг 2: Создать docker-compose.yml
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
    name: new-project-network
```

### Шаг 3: Создать .env файл
```bash
echo "PROJECT_NAME=new-project" > .env
```

### Шаг 4: Запустить проект
```bash
docker-compose up -d
```

## 🌐 Общий Nginx прокси (опционально)

Можно настроить общий Nginx для всех проектов:

```nginx
# /opt/projects/shared/nginx/nginx.conf
upstream postopus2_backend {
    server 127.0.0.1:8000;
}

upstream news_sites {
    server 127.0.0.1:8081;
}

server {
    listen 80;
    server_name postopus2.yourdomain.com;
    
    location / {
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
- **Prometheus**: порт 9090 (собирает метрики со всех проектов)
- **Grafana**: порт 3001 (дашборды для всех проектов)

### Отдельный мониторинг для каждого проекта:
- Каждый проект может иметь свои метрики
- Отдельные логи в `/opt/projects/project-name/logs/`

## 🔒 Безопасность и изоляция

### Изоляция проектов:
1. **Отдельные Docker сети** - проекты не могут взаимодействовать напрямую
2. **Отдельные порты** - нет конфликтов портов
3. **Отдельные данные** - каждый проект имеет свою БД и файлы
4. **Отдельные пользователи** (опционально) - для каждого проекта

### Общая безопасность:
- **Общий fail2ban** - защита SSH
- **Общий firewall** - настройка портов
- **Общие SSL сертификаты** (опционально)

## 💡 Преимущества такой архитектуры:

1. **Изоляция** - проекты не влияют друг на друга
2. **Масштабируемость** - легко добавлять новые проекты
3. **Безопасность** - отдельные сети и данные
4. **Удобство** - один сервер для всех проектов
5. **Экономия** - не нужно покупать отдельные VPS
6. **Мониторинг** - централизованный мониторинг
7. **Бэкапы** - централизованные бэкапы

## 🎯 Практический пример:

### Сейчас у вас:
- **Postopus2** на портах 8000, 3000, 8080, 3001, 9090

### В будущем можете добавить:
- **News Sites** на портах 8081, 8082, 8083
- **Interactive Apps** на портах 5000, 5001, 5002
- **E-commerce** на портах 4000, 4001, 4002

### В Cursor:
- Открываете новое окно Cursor
- Подключаетесь к тому же серверу (`postopus2-vps`)
- Открываете папку `/opt/projects/news-sites`
- Работаете с новым проектом независимо

## 🚀 Готово к развертыванию!

Все файлы созданы и готовы:
- ✅ **complete-server-setup.sh** - настройка сервера
- ✅ **docker-compose-postopus2.yml** - конфигурация Postopus2
- ✅ **deploy-postopus2.sh** - развертывание проекта
- ✅ **MULTI_PROJECT_ARCHITECTURE.md** - подробная архитектура

**Следующий шаг**: Подключитесь к серверу и выполните настройку! 🎉
