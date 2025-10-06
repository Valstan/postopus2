# Установка OpenSSH клиента для Windows

Write-Host "🔧 Установка OpenSSH клиента для Windows..." -ForegroundColor Green
Write-Host ""

# Проверяем, установлен ли OpenSSH
Write-Host "🔍 Проверяем наличие OpenSSH..." -ForegroundColor Yellow

try {
    $sshVersion = & ssh -V 2>&1
    Write-Host "✅ OpenSSH уже установлен: $sshVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ OpenSSH не установлен. Устанавливаем..." -ForegroundColor Red
    
    # Проверяем, есть ли Windows Features
    Write-Host "📦 Проверяем Windows Features..." -ForegroundColor Yellow
    
    try {
        # Пытаемся установить через Windows Features
        $result = & dism /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart 2>&1
        Write-Host "✅ WSL включен" -ForegroundColor Green
    } catch {
        Write-Host "⚠️  Не удалось включить WSL автоматически" -ForegroundColor Yellow
    }
    
    # Альтернативный способ - через winget
    Write-Host "📦 Пытаемся установить через winget..." -ForegroundColor Yellow
    try {
        & winget install Microsoft.OpenSSH.Beta
        Write-Host "✅ OpenSSH установлен через winget" -ForegroundColor Green
    } catch {
        Write-Host "❌ Не удалось установить через winget" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "📋 Ручная установка OpenSSH:" -ForegroundColor Yellow
Write-Host "1. Откройте 'Параметры Windows' (Win + I)" -ForegroundColor White
Write-Host "2. Перейдите в 'Приложения' > 'Дополнительные компоненты'" -ForegroundColor White
Write-Host "3. Нажмите 'Добавить компонент'" -ForegroundColor White
Write-Host "4. Найдите 'OpenSSH Client' и установите" -ForegroundColor White
Write-Host "5. Перезапустите компьютер" -ForegroundColor White
Write-Host ""
Write-Host "🔗 Альтернативный способ:" -ForegroundColor Yellow
Write-Host "1. Скачайте OpenSSH с GitHub: https://github.com/PowerShell/Win32-OpenSSH/releases" -ForegroundColor White
Write-Host "2. Распакуйте в C:\Program Files\OpenSSH\" -ForegroundColor White
Write-Host "3. Добавьте в PATH" -ForegroundColor White
Write-Host ""
Write-Host "🧪 После установки проверьте:" -ForegroundColor Yellow
Write-Host "ssh -V" -ForegroundColor White
Write-Host ""
Write-Host "📝 Затем выполните:" -ForegroundColor Yellow
Write-Host "powershell -ExecutionPolicy Bypass -File fix-ssh-config.ps1" -ForegroundColor White

