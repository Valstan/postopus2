# Решение проблемы с Cursor Remote SSH

## 🚨 Проблема
Ошибка: `"ssh" не является внутренней или внешней командой, исполняемой программой или пакетным файлом.`

## 🔧 Решение

### Шаг 1: Установка OpenSSH клиента

**Способ 1 - Через Windows Features:**
1. Нажмите `Win + R`, введите `appwiz.cpl`
2. Нажмите "Включение или отключение компонентов Windows"
3. Найдите "OpenSSH Client" и поставьте галочку
4. Нажмите "OK" и перезагрузите компьютер

**Способ 2 - Через PowerShell (от имени администратора):**
```powershell
# Установка OpenSSH через Windows Features
Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0
```

**Способ 3 - Через winget:**
```powershell
winget install Microsoft.OpenSSH.Beta
```

### Шаг 2: Проверка установки

Откройте PowerShell и выполните:
```powershell
ssh -V
```

Должно показать версию OpenSSH.

### Шаг 3: Исправление SSH конфигурации

После установки OpenSSH выполните:
```powershell
powershell -ExecutionPolicy Bypass -File fix-ssh-config.ps1
```

### Шаг 4: Настройка сервера

Подключитесь к серверу и выполните настройку:
```bash
ssh -p 49290 root@217.107.34.231
# Пароль: Nitro@1941

# Выполните команды из fix-server-setup.sh
```

### Шаг 5: Подключение через Cursor

1. Перезапустите Cursor
2. Нажмите `Ctrl+Shift+P`
3. Введите "Remote-SSH: Connect to Host"
4. Выберите "postopus2-vps"
5. Введите пароль: `Nitro@1941`

## 🔍 Диагностика

### Проверка подключения:
```powershell
Test-NetConnection -ComputerName 217.107.34.231 -Port 49290
```

### Тест SSH подключения:
```powershell
ssh -p 49290 root@217.107.34.231
```

### Проверка SSH конфигурации:
```powershell
Get-Content $env:USERPROFILE\.ssh\config
```

## 📋 Альтернативные решения

### Если OpenSSH не устанавливается:

1. **Используйте Git Bash** (если установлен Git)
2. **Установите WSL** и используйте SSH из Linux
3. **Используйте PuTTY** с плагином для Cursor

### Если проблема с кодировкой:

1. Установите переменную окружения:
   ```powershell
   [Environment]::SetEnvironmentVariable("LANG", "en_US.UTF-8", "User")
   ```

2. Перезапустите Cursor

## 🎯 Ожидаемый результат

После выполнения всех шагов:
- SSH клиент будет работать
- Cursor сможет подключиться к серверу
- Вы сможете работать с файлами проекта на VPS
- Docker контейнеры будут запускаться на сервере

## 🆘 Если ничего не помогает

1. Попробуйте использовать **VS Code** вместо Cursor (у них одинаковый Remote SSH)
2. Используйте **SFTP** расширение для загрузки файлов
3. Работайте через **обычный SSH** терминал

