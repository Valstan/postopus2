# Проверка подключения к VPS серверу

Write-Host "🔍 Проверка подключения к VPS серверу..." -ForegroundColor Green
Write-Host ""

$VPS_HOST = "217.107.34.231"
$VPS_PORT = 49290

Write-Host "Сервер: $VPS_HOST" -ForegroundColor Yellow
Write-Host "Порт: $VPS_PORT" -ForegroundColor Yellow
Write-Host ""

# Проверяем доступность порта
Write-Host "📡 Проверяем доступность порта..." -ForegroundColor Yellow
try {
    $tcpClient = New-Object System.Net.Sockets.TcpClient
    $connect = $tcpClient.BeginConnect($VPS_HOST, $VPS_PORT, $null, $null)
    $wait = $connect.AsyncWaitHandle.WaitOne(5000, $false)
    
    if ($wait) {
        $tcpClient.EndConnect($connect)
        Write-Host "✅ Порт $VPS_PORT доступен" -ForegroundColor Green
        $tcpClient.Close()
    } else {
        Write-Host "❌ Порт $VPS_PORT недоступен" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ Ошибка подключения: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "🔧 Для настройки удаленной разработки:" -ForegroundColor Yellow
Write-Host "1. Следуйте инструкциям в CURSOR_SETUP_GUIDE.md" -ForegroundColor White
Write-Host "2. Настройте SSH конфигурацию" -ForegroundColor White
Write-Host "3. Подключитесь через Cursor Remote SSH" -ForegroundColor White
Write-Host ""
Write-Host "📋 Команды для подключения:" -ForegroundColor Yellow
Write-Host "ssh -p $VPS_PORT root@$VPS_HOST" -ForegroundColor White
Write-Host "Пароль: Nitro@1941" -ForegroundColor White
