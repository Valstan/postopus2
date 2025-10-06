# Postopus2 VPS Setup Script for PowerShell
# Скрипт для настройки VPS сервера через PowerShell

$VPS_HOST = "217.107.34.231"
$VPS_PORT = "49290"
$VPS_USER = "root"
$VPS_PASSWORD = "Nitro@1941"

Write-Host "🚀 Подключаемся к VPS серверу..." -ForegroundColor Green

# Функция для выполнения команд на сервере
function Invoke-RemoteCommand {
    param([string]$Command)
    
    $securePassword = ConvertTo-SecureString $VPS_PASSWORD -AsPlainText -Force
    $credential = New-Object System.Management.Automation.PSCredential($VPS_USER, $securePassword)
    
    try {
        $session = New-PSSession -ComputerName $VPS_HOST -Port $VPS_PORT -Credential $credential -ErrorAction Stop
        $result = Invoke-Command -Session $session -ScriptBlock { Invoke-Expression $using:Command }
        Remove-PSSession $session
        return $result
    }
    catch {
        Write-Host "❌ Ошибка подключения: $($_.Exception.Message)" -ForegroundColor Red
        return $null
    }
}

# Проверяем подключение
Write-Host "📡 Проверяем подключение к серверу..." -ForegroundColor Yellow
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

# Проверяем систему
Write-Host "🔍 Проверяем информацию о системе..." -ForegroundColor Yellow
Invoke-RemoteCommand "uname -a && cat /etc/os-release"

# Обновляем систему
Write-Host "📦 Обновляем систему..." -ForegroundColor Yellow
Invoke-RemoteCommand "apt update && apt upgrade -y"

# Устанавливаем необходимые пакеты
Write-Host "🔧 Устанавливаем необходимые пакеты..." -ForegroundColor Yellow
Invoke-RemoteCommand "apt install -y curl wget git vim htop tree unzip software-properties-common apt-transport-https ca-certificates gnupg lsb-release"

# Устанавливаем Docker
Write-Host "🐳 Устанавливаем Docker..." -ForegroundColor Yellow
Invoke-RemoteCommand "curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg"
Invoke-RemoteCommand "echo 'deb [arch=\$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu \$(lsb_release -cs) stable' | tee /etc/apt/sources.list.d/docker.list > /dev/null"
Invoke-RemoteCommand "apt update"
Invoke-RemoteCommand "apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin"

# Добавляем пользователя в группу docker
Invoke-RemoteCommand "usermod -aG docker root"

# Устанавливаем Docker Compose
Write-Host "🔧 Устанавливаем Docker Compose..." -ForegroundColor Yellow
Invoke-RemoteCommand "curl -L 'https://github.com/docker/compose/releases/latest/download/docker-compose-\$(uname -s)-\$(uname -m)' -o /usr/local/bin/docker-compose"
Invoke-RemoteCommand "chmod +x /usr/local/bin/docker-compose"

# Создаем структуру директорий
Write-Host "📁 Создаем структуру директорий..." -ForegroundColor Yellow
Invoke-RemoteCommand "mkdir -p /opt/postopus2"
Invoke-RemoteCommand "mkdir -p /opt/postopus2/{data,logs,backups,configs}"
Invoke-RemoteCommand "mkdir -p /opt/postopus2/data/{postgres,redis,uploads}"
Invoke-RemoteCommand "mkdir -p /opt/postopus2/logs/{app,nginx,monitoring}"
Invoke-RemoteCommand "mkdir -p /opt/postopus2/backups/{db,files}"
Invoke-RemoteCommand "mkdir -p /opt/postopus2/configs/{nginx,postgres,ssl,monitoring}"

# Устанавливаем Ollama для ИИ
Write-Host "🤖 Устанавливаем Ollama для ИИ..." -ForegroundColor Yellow
Invoke-RemoteCommand "curl -fsSL https://ollama.ai/install.sh | sh"

# Создаем пользователя для приложения
Write-Host "👤 Создаем пользователя для приложения..." -ForegroundColor Yellow
Invoke-RemoteCommand "useradd -r -s /bin/false postopus || echo 'Пользователь уже существует'"

# Настраиваем firewall
Write-Host "🔥 Настраиваем firewall..." -ForegroundColor Yellow
Invoke-RemoteCommand "ufw allow 22/tcp"
Invoke-RemoteCommand "ufw allow 80/tcp"
Invoke-RemoteCommand "ufw allow 443/tcp"
Invoke-RemoteCommand "ufw allow 49290/tcp"
Invoke-RemoteCommand "ufw --force enable"

# Создаем Docker сеть
Write-Host "🌐 Создаем Docker сеть..." -ForegroundColor Yellow
Invoke-RemoteCommand "docker network create postopus-network || echo 'Сеть уже существует'"

Write-Host "✅ Настройка VPS завершена!" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Следующие шаги:" -ForegroundColor Yellow
Write-Host "1. Перезагрузите сервер: reboot" -ForegroundColor White
Write-Host "2. После перезагрузки перейдите в директорию: cd /opt/postopus2" -ForegroundColor White
Write-Host "3. Скопируйте файлы проекта на сервер" -ForegroundColor White
Write-Host "4. Запустите проект: docker-compose up -d" -ForegroundColor White
Write-Host ""
Write-Host "🔗 Полезные команды:" -ForegroundColor Yellow
Write-Host "- Просмотр логов: docker-compose logs -f" -ForegroundColor White
Write-Host "- Остановка: docker-compose down" -ForegroundColor White
Write-Host "- Перезапуск: docker-compose restart" -ForegroundColor White
