# Исправление SSH конфигурации для Cursor Remote Development

Write-Host "🔧 Исправление SSH конфигурации..." -ForegroundColor Green

# Определяем путь к SSH конфигурации
$sshConfigPath = "$env:USERPROFILE\.ssh\config"

# Создаем директорию .ssh если её нет
if (!(Test-Path "$env:USERPROFILE\.ssh")) {
    New-Item -ItemType Directory -Path "$env:USERPROFILE\.ssh" -Force
    Write-Host "✅ Создана директория .ssh" -ForegroundColor Green
}

# Исправленная SSH конфигурация для Postopus2 VPS
$sshConfig = @"
Host postopus2-vps
    HostName 217.107.34.231
    Port 49290
    User root
    PreferredAuthentications password
    PubkeyAuthentication no
    PasswordAuthentication yes
    ServerAliveInterval 60
    ServerAliveCountMax 3
    TCPKeepAlive yes
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null
    LogLevel ERROR
    # Настройки для Cursor
    RemoteCommand cd /opt/postopus2
    RequestTTY yes
    # Дополнительные настройки для стабильности
    ControlMaster auto
    ControlPath ~/.ssh/control-%r@%h:%p
    ControlPersist 10m

"@

# Удаляем старую конфигурацию и создаем новую
if (Test-Path $sshConfigPath) {
    $lines = Get-Content $sshConfigPath
    $newLines = @()
    $skipLines = $false
    
    foreach ($line in $lines) {
        if ($line -match "^Host postopus2-vps$") {
            $skipLines = $true
            continue
        }
        if ($skipLines -and $line -match "^Host ") {
            $skipLines = $false
        }
        if (!$skipLines) {
            $newLines += $line
        }
    }
    
    # Добавляем новую конфигурацию
    $newLines += $sshConfig
    $newLines | Set-Content $sshConfigPath -Encoding UTF8
    Write-Host "✅ Конфигурация обновлена" -ForegroundColor Green
} else {
    # Создаем новый файл конфигурации
    Set-Content -Path $sshConfigPath -Value $sshConfig -Encoding UTF8
    Write-Host "✅ Создан файл SSH конфигурации" -ForegroundColor Green
}

# Создаем директорию для control sockets
$controlDir = "$env:USERPROFILE\.ssh"
if (!(Test-Path "$controlDir")) {
    New-Item -ItemType Directory -Path "$controlDir" -Force
}

Write-Host ""
Write-Host "🔍 Проверяем SSH..." -ForegroundColor Yellow

# Проверяем наличие SSH клиента
try {
    $sshVersion = & ssh -V 2>&1
    Write-Host "✅ SSH клиент найден: $sshVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ SSH клиент не найден. Установите OpenSSH:" -ForegroundColor Red
    Write-Host "1. Откройте 'Параметры Windows'" -ForegroundColor White
    Write-Host "2. Перейдите в 'Приложения' > 'Дополнительные компоненты'" -ForegroundColor White
    Write-Host "3. Найдите 'OpenSSH Client' и установите" -ForegroundColor White
}

Write-Host ""
Write-Host "🧪 Тестируем подключение..." -ForegroundColor Yellow

# Тестируем подключение
try {
    $testCommand = "echo 'SSH connection test successful'"
    $result = & ssh -o ConnectTimeout=10 -o BatchMode=yes postopus2-vps $testCommand 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ SSH подключение работает!" -ForegroundColor Green
    } else {
        Write-Host "⚠️  SSH подключение требует пароль" -ForegroundColor Yellow
        Write-Host "Пароль: Nitro@1941" -ForegroundColor White
    }
} catch {
    Write-Host "❌ Ошибка SSH подключения: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "📋 Следующие шаги:" -ForegroundColor Yellow
Write-Host "1. Перезапустите Cursor" -ForegroundColor White
Write-Host "2. Нажмите Ctrl+Shift+P" -ForegroundColor White
Write-Host "3. Введите 'Remote-SSH: Connect to Host'" -ForegroundColor White
Write-Host "4. Выберите 'postopus2-vps'" -ForegroundColor White
Write-Host "5. Введите пароль: Nitro@1941" -ForegroundColor White
Write-Host ""
Write-Host "🔧 Если проблема сохраняется:" -ForegroundColor Yellow
Write-Host "1. Проверьте, что сервер доступен: Test-NetConnection -ComputerName 217.107.34.231 -Port 49290" -ForegroundColor White
Write-Host "2. Попробуйте подключиться через обычный SSH: ssh -p 49290 root@217.107.34.231" -ForegroundColor White
Write-Host "3. Проверьте логи SSH на сервере" -ForegroundColor White

