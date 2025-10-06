# Postopus2 Auto Setup Script for PowerShell
# Автоматическая настройка VPS сервера для Postopus2

param(
    [string]$VPS_HOST = "217.107.34.231",
    [int]$VPS_PORT = 49290,
    [string]$VPS_USER = "root",
    [string]$VPS_PASSWORD = "Nitro@1941",
    [string]$PROJECT_DIR = "/opt/postopus2"
)

Write-Host "🚀 Postopus2 Auto Setup Script" -ForegroundColor Green
Write-Host "==============================" -ForegroundColor Green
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
    Write-Host "Убедитесь, что:" -ForegroundColor Yellow
    Write-Host "1. Сервер доступен по указанному IP и порту" -ForegroundColor Yellow
    Write-Host "2. SSH сервис запущен" -ForegroundColor Yellow
    Write-Host "3. Данные для подключения корректны" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "📦 Обновляем систему..." -ForegroundColor Yellow
Invoke-RemoteCommand "apt update && apt upgrade -y"

Write-Host ""
Write-Host "🔧 Устанавливаем необходимые пакеты..." -ForegroundColor Yellow
Invoke-RemoteCommand "apt install -y curl wget git vim htop tree unzip software-properties-common apt-transport-https ca-certificates gnupg lsb-release"

Write-Host ""
Write-Host "🐳 Устанавливаем Docker..." -ForegroundColor Yellow
Invoke-RemoteCommand "curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg"
Invoke-RemoteCommand "echo 'deb [arch=\$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu \$(lsb_release -cs) stable' | tee /etc/apt/sources.list.d/docker.list > /dev/null"
Invoke-RemoteCommand "apt update"
Invoke-RemoteCommand "apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin"

Write-Host ""
Write-Host "🔧 Устанавливаем Docker Compose..." -ForegroundColor Yellow
Invoke-RemoteCommand "curl -L 'https://github.com/docker/compose/releases/latest/download/docker-compose-\$(uname -s)-\$(uname -m)' -o /usr/local/bin/docker-compose"
Invoke-RemoteCommand "chmod +x /usr/local/bin/docker-compose"

Write-Host ""
Write-Host "📁 Создаем структуру директорий..." -ForegroundColor Yellow
Invoke-RemoteCommand "mkdir -p $PROJECT_DIR"
Invoke-RemoteCommand "mkdir -p $PROJECT_DIR/{data,logs,backups,configs}"
Invoke-RemoteCommand "mkdir -p $PROJECT_DIR/data/{postgres,redis,uploads}"
Invoke-RemoteCommand "mkdir -p $PROJECT_DIR/logs/{app,nginx,monitoring}"
Invoke-RemoteCommand "mkdir -p $PROJECT_DIR/backups/{db,files}"
Invoke-RemoteCommand "mkdir -p $PROJECT_DIR/configs/{nginx,postgres,ssl,monitoring}"

Write-Host ""
Write-Host "🤖 Устанавливаем Ollama для ИИ..." -ForegroundColor Yellow
Invoke-RemoteCommand "curl -fsSL https://ollama.ai/install.sh | sh"

Write-Host ""
Write-Host "👤 Создаем пользователя для приложения..." -ForegroundColor Yellow
Invoke-RemoteCommand "useradd -r -s /bin/false postopus || echo 'Пользователь уже существует'"

Write-Host ""
Write-Host "🔥 Настраиваем firewall..." -ForegroundColor Yellow
Invoke-RemoteCommand "ufw allow 22/tcp"
Invoke-RemoteCommand "ufw allow 80/tcp"
Invoke-RemoteCommand "ufw allow 443/tcp"
Invoke-RemoteCommand "ufw allow 49290/tcp"
Invoke-RemoteCommand "ufw --force enable"

Write-Host ""
Write-Host "🌐 Создаем Docker сеть..." -ForegroundColor Yellow
Invoke-RemoteCommand "docker network create postopus-network || echo 'Сеть уже существует'"

Write-Host ""
Write-Host "📤 Загружаем файлы проекта..." -ForegroundColor Yellow

# Загружаем основные файлы
Upload-File "docker-compose.yml" "$PROJECT_DIR/docker-compose.yml"
Upload-File "env.example" "$PROJECT_DIR/.env"

# Загружаем конфигурационные файлы
Upload-Directory "configs" "$PROJECT_DIR/"

# Загружаем backend
Upload-Directory "backend" "$PROJECT_DIR/"

# Загружаем frontend
Upload-Directory "frontend" "$PROJECT_DIR/"

Write-Host ""
Write-Host "⚙️ Создаем systemd сервис..." -ForegroundColor Yellow
$serviceContent = @"
[Unit]
Description=Postopus2 Application
Requires=docker.service
After=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=$PROJECT_DIR
ExecStart=/usr/local/bin/docker-compose up -d
ExecStop=/usr/local/bin/docker-compose down
TimeoutStartSec=0

[Install]
WantedBy=multi-user.target
"@

Invoke-RemoteCommand "echo '$serviceContent' > /etc/systemd/system/postopus2.service"

Write-Host ""
Write-Host "💾 Создаем скрипт бэкапа..." -ForegroundColor Yellow
Invoke-RemoteCommand "mkdir -p $PROJECT_DIR/scripts"

$backupScript = @"
#!/bin/bash
BACKUP_DIR=\"$PROJECT_DIR/backups\"
DATE=\$(date +%Y%m%d_%H%M%S)

# Бэкап базы данных
docker exec postopus2-postgres pg_dump -U postopus postopus > \$BACKUP_DIR/db/postopus_\$DATE.sql

# Бэкап файлов
tar -czf \$BACKUP_DIR/files/postopus_files_\$DATE.tar.gz $PROJECT_DIR/data/uploads

# Удаляем старые бэкапы (старше 7 дней)
find \$BACKUP_DIR -name \"*.sql\" -mtime +7 -delete
find \$BACKUP_DIR -name \"*.tar.gz\" -mtime +7 -delete

echo \"Бэкап завершен: \$DATE\"
"@

Invoke-RemoteCommand "echo '$backupScript' > $PROJECT_DIR/scripts/backup.sh"
Invoke-RemoteCommand "chmod +x $PROJECT_DIR/scripts/backup.sh"

Write-Host ""
Write-Host "⏰ Настраиваем автоматические бэкапы..." -ForegroundColor Yellow
Invoke-RemoteCommand "echo '0 2 * * * root $PROJECT_DIR/scripts/backup.sh' > /etc/cron.d/postopus2-backup"

Write-Host ""
Write-Host "🔐 Устанавливаем права доступа..." -ForegroundColor Yellow
Invoke-RemoteCommand "chown -R root:root $PROJECT_DIR && chmod -R 755 $PROJECT_DIR"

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
Write-Host "✅ Настройка завершена!" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Проверяем статус сервисов..." -ForegroundColor Yellow
Invoke-RemoteCommand "cd $PROJECT_DIR && docker-compose ps"

Write-Host ""
Write-Host "🔗 Доступ к сервисам:" -ForegroundColor Green
Write-Host "- API: http://$VPS_HOST:8000" -ForegroundColor White
Write-Host "- Frontend: http://$VPS_HOST:3000" -ForegroundColor White
Write-Host "- Grafana: http://$VPS_HOST:3001" -ForegroundColor White
Write-Host "- Prometheus: http://$VPS_HOST:9090" -ForegroundColor White
Write-Host ""
Write-Host "📝 Полезные команды:" -ForegroundColor Green
Write-Host "- Просмотр логов: docker-compose logs -f" -ForegroundColor White
Write-Host "- Остановка: docker-compose down" -ForegroundColor White
Write-Host "- Перезапуск: docker-compose restart" -ForegroundColor White
Write-Host ""
Write-Host "⚠️  Не забудьте настроить переменные окружения в .env файле!" -ForegroundColor Yellow
Write-Host "   nano $PROJECT_DIR/.env" -ForegroundColor White
