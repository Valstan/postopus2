# Postopus2 Project Deployment Script for PowerShell
# Скрипт для развертывания проекта Postopus2 на сервере

param(
    [string]$VPS_HOST = "217.107.34.231",
    [int]$VPS_PORT = 49290,
    [string]$VPS_USER = "root",
    [string]$VPS_PASSWORD = "Nitro@1941",
    [string]$PROJECT_DIR = "/opt/projects/postopus2"
)

Write-Host "🚀 Postopus2 Project Deployment" -ForegroundColor Green
Write-Host "===============================" -ForegroundColor Green
Write-Host ""

# Функция для выполнения команд на сервере
function Invoke-RemoteCommand {
    param([string]$Command)
    
    $securePassword = ConvertTo-SecureString $VPS_PASSWORD -AsPlainText -Force
    $credential = New-Object System.Management.Automation.PSCredential($VPS_USER, $securePassword)
    
    try {
        Write-Host "📡 Выполняем: $Command" -ForegroundColor Yellow
        $session = New-PSSession -ComputerName $VPS_HOST -Port $VPS_PORT -Credential $credential -ErrorAction Stop
        $result = Invoke-Command -Session $session -ScriptBlock { Invoke-Expression $using:Command }
        Remove-PSSession $session
        return $result
    }
    catch {
        Write-Host "❌ Ошибка выполнения команды: $($_.Exception.Message)" -ForegroundColor Red
        return $null
    }
}

# Функция для загрузки файлов
function Upload-File {
    param(
        [string]$LocalFile,
        [string]$RemoteFile
    )
    
    if (Test-Path $LocalFile) {
        Write-Host "📤 Загружаем: $LocalFile -> $RemoteFile" -ForegroundColor Yellow
        $securePassword = ConvertTo-SecureString $VPS_PASSWORD -AsPlainText -Force
        $credential = New-Object System.Management.Automation.PSCredential($VPS_USER, $securePassword)
        
        try {
            $session = New-PSSession -ComputerName $VPS_HOST -Port $VPS_PORT -Credential $credential
            Copy-Item -Path $LocalFile -Destination $RemoteFile -ToSession $session
            Remove-PSSession $session
            Write-Host "✅ Успешно загружено" -ForegroundColor Green
        }
        catch {
            Write-Host "❌ Ошибка загрузки файла: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    else {
        Write-Host "⚠️  Файл не найден: $LocalFile" -ForegroundColor Yellow
    }
}

# Функция для загрузки директорий
function Upload-Directory {
    param(
        [string]$LocalDir,
        [string]$RemoteDir
    )
    
    if (Test-Path $LocalDir) {
        Write-Host "📤 Загружаем директорию: $LocalDir -> $RemoteDir" -ForegroundColor Yellow
        $securePassword = ConvertTo-SecureString $VPS_PASSWORD -AsPlainText -Force
        $credential = New-Object System.Management.Automation.PSCredential($VPS_USER, $securePassword)
        
        try {
            $session = New-PSSession -ComputerName $VPS_HOST -Port $VPS_PORT -Credential $credential
            Copy-Item -Path $LocalDir -Destination $RemoteDir -ToSession $session -Recurse
            Remove-PSSession $session
            Write-Host "✅ Успешно загружено" -ForegroundColor Green
        }
        catch {
            Write-Host "❌ Ошибка загрузки директории: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    else {
        Write-Host "⚠️  Директория не найдена: $LocalDir" -ForegroundColor Yellow
    }
}

Write-Host "🔍 Проверяем подключение к серверу..." -ForegroundColor Yellow
$testResult = Invoke-RemoteCommand "echo 'Connection successful'"

if ($testResult) {
    Write-Host "✅ Подключение к серверу установлено" -ForegroundColor Green
} else {
    Write-Host "❌ Не удалось подключиться к серверу" -ForegroundColor Red
    Write-Host "Убедитесь, что сервер настроен и доступен" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "📁 Создаем структуру проекта на сервере..." -ForegroundColor Yellow
Invoke-RemoteCommand "mkdir -p $PROJECT_DIR"
Invoke-RemoteCommand "mkdir -p $PROJECT_DIR/{data,logs,backups,configs}"
Invoke-RemoteCommand "mkdir -p $PROJECT_DIR/data/{postgres,redis,uploads}"
Invoke-RemoteCommand "mkdir -p $PROJECT_DIR/logs/{app,nginx,monitoring}"
Invoke-RemoteCommand "mkdir -p $PROJECT_DIR/backups/{db,files}"
Invoke-RemoteCommand "mkdir -p $PROJECT_DIR/configs/{nginx,postgres,ssl,monitoring}"

Write-Host ""
Write-Host "📤 Загружаем файлы проекта..." -ForegroundColor Yellow

# Загружаем основные файлы
Upload-File "docker-compose-postopus2.yml" "$PROJECT_DIR/docker-compose.yml"
Upload-File "env.example" "$PROJECT_DIR/.env"
Upload-File "README.md" "$PROJECT_DIR/README.md"
Upload-File "DEPLOYMENT.md" "$PROJECT_DIR/DEPLOYMENT.md"
Upload-File "MULTI_PROJECT_ARCHITECTURE.md" "$PROJECT_DIR/MULTI_PROJECT_ARCHITECTURE.md"

# Загружаем конфигурационные файлы
Upload-Directory "configs" "$PROJECT_DIR/"

# Загружаем backend
Upload-Directory "backend" "$PROJECT_DIR/"

# Загружаем frontend
Upload-Directory "frontend" "$PROJECT_DIR/"

Write-Host ""
Write-Host "⚙️ Создаем .env файл на сервере..." -ForegroundColor Yellow
$envContent = @"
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
"@

Invoke-RemoteCommand "echo '$envContent' > $PROJECT_DIR/.env"

Write-Host ""
Write-Host "🔐 Устанавливаем права доступа..." -ForegroundColor Yellow
Invoke-RemoteCommand "chown -R root:root $PROJECT_DIR && chmod -R 755 $PROJECT_DIR"

Write-Host ""
Write-Host "🐳 Создаем Docker сеть для Postopus2..." -ForegroundColor Yellow
Invoke-RemoteCommand "docker network create postopus2-network || echo 'Сеть уже существует'"

Write-Host ""
Write-Host "🚀 Запускаем проект..." -ForegroundColor Yellow
Invoke-RemoteCommand "cd $PROJECT_DIR && docker-compose up -d"

Write-Host ""
Write-Host "⏳ Ждем запуска сервисов..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

Write-Host ""
Write-Host "🤖 Загружаем ИИ модель..." -ForegroundColor Yellow
Invoke-RemoteCommand "ollama pull qwen2.5:7b"

Write-Host ""
Write-Host "📊 Проверяем статус сервисов..." -ForegroundColor Yellow
Invoke-RemoteCommand "cd $PROJECT_DIR && docker-compose ps"

Write-Host ""
Write-Host "✅ Развертывание проекта завершено!" -ForegroundColor Green
Write-Host ""
Write-Host "🔗 Доступ к сервисам:" -ForegroundColor Yellow
Write-Host "- API: http://$VPS_HOST:8000" -ForegroundColor White
Write-Host "- Frontend: http://$VPS_HOST:3000" -ForegroundColor White
Write-Host "- Nginx: http://$VPS_HOST:8080" -ForegroundColor White
Write-Host "- Grafana: http://$VPS_HOST:3001" -ForegroundColor White
Write-Host "- Prometheus: http://$VPS_HOST:9090" -ForegroundColor White
Write-Host ""
Write-Host "📝 Следующие шаги:" -ForegroundColor Yellow
Write-Host "1. Настройте переменные окружения в .env файле" -ForegroundColor White
Write-Host "2. Перезапустите проект: docker-compose restart" -ForegroundColor White
Write-Host "3. Проверьте логи: docker-compose logs -f" -ForegroundColor White
Write-Host ""
Write-Host "🔧 Полезные команды:" -ForegroundColor Yellow
Write-Host "- Просмотр логов: docker-compose logs -f" -ForegroundColor White
Write-Host "- Остановка: docker-compose down" -ForegroundColor White
Write-Host "- Перезапуск: docker-compose restart" -ForegroundColor White
Write-Host "- Обновление: docker-compose pull && docker-compose up -d" -ForegroundColor White
