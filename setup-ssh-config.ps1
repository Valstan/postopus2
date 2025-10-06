# Автоматическая настройка SSH конфигурации для Cursor Remote Development

Write-Host "🔧 Настройка SSH конфигурации для Cursor..." -ForegroundColor Green

# Определяем путь к SSH конфигурации
$sshConfigPath = "$env:USERPROFILE\.ssh\config"

# Создаем директорию .ssh если её нет
if (!(Test-Path "$env:USERPROFILE\.ssh")) {
    New-Item -ItemType Directory -Path "$env:USERPROFILE\.ssh" -Force
    Write-Host "✅ Создана директория .ssh" -ForegroundColor Green
}

# SSH конфигурация для Postopus2 VPS
$sshConfig = @"
Host postopus2-vps
    HostName 217.107.34.231
    Port 49290
    User root
    PreferredAuthentications password
    PubkeyAuthentication no
    ServerAliveInterval 60
    ServerAliveCountMax 3
    TCPKeepAlive yes
    RemoteCommand cd /opt/postopus2
    RequestTTY yes

"@

# Проверяем, есть ли уже конфигурация для этого хоста
if (Test-Path $sshConfigPath) {
    $existingConfig = Get-Content $sshConfigPath -Raw
    if ($existingConfig -match "Host postopus2-vps") {
        Write-Host "⚠️  Конфигурация для postopus2-vps уже существует" -ForegroundColor Yellow
        Write-Host "Хотите обновить её? (y/n): " -NoNewline
        $response = Read-Host
        if ($response -eq "y" -or $response -eq "Y") {
            # Удаляем старую конфигурацию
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
            $newLines | Set-Content $sshConfigPath
            Write-Host "✅ Конфигурация обновлена" -ForegroundColor Green
        }
    } else {
        # Добавляем новую конфигурацию
        Add-Content -Path $sshConfigPath -Value $sshConfig
        Write-Host "✅ Конфигурация добавлена" -ForegroundColor Green
    }
} else {
    # Создаем новый файл конфигурации
    Set-Content -Path $sshConfigPath -Value $sshConfig
    Write-Host "✅ Создан файл SSH конфигурации" -ForegroundColor Green
}

Write-Host ""
Write-Host "📋 Следующие шаги:" -ForegroundColor Yellow
Write-Host "1. Откройте Cursor" -ForegroundColor White
Write-Host "2. Нажмите Ctrl+Shift+P" -ForegroundColor White
Write-Host "3. Введите 'Remote-SSH: Connect to Host'" -ForegroundColor White
Write-Host "4. Выберите 'postopus2-vps'" -ForegroundColor White
Write-Host "5. Введите пароль: Nitro@1941" -ForegroundColor White
Write-Host "6. Откройте папку /opt/postopus2" -ForegroundColor White
Write-Host ""
Write-Host "🔗 Если Remote-SSH расширение не установлено:" -ForegroundColor Yellow
Write-Host "1. Откройте Extensions (Ctrl+Shift+X)" -ForegroundColor White
Write-Host "2. Найдите 'Remote - SSH'" -ForegroundColor White
Write-Host "3. Установите расширение" -ForegroundColor White
Write-Host ""
Write-Host "✅ SSH конфигурация готова!" -ForegroundColor Green
