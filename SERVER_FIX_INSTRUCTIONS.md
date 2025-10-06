# Исправление ошибки на сервере

## Проблема
Вы загрузили PowerShell скрипт вместо Bash скрипта. Сервер пытается выполнить PowerShell команды (`Write-Host`) в Bash окружении.

## Решение

### Шаг 1: Удалите неправильный файл на сервере
```bash
rm complete-server-setup.sh
```

### Шаг 2: Загрузите правильный Bash скрипт

#### Вариант A: Через scp (с вашего компьютера)
```bash
scp -P 49290 server-setup-bash.sh root@217.107.34.231:/tmp/
```

#### Вариант B: Создать файл прямо на сервере
```bash
# Подключитесь к серверу
ssh -p 49290 root@217.107.34.231

# Создайте файл
nano /tmp/server-setup.sh

# Скопируйте содержимое из server-setup-bash.sh
# Сохраните файл (Ctrl+X, Y, Enter)
```

### Шаг 3: Запустите правильный скрипт
```bash
# На сервере
chmod +x /tmp/server-setup.sh
/tmp/server-setup.sh
```

## Альтернативный способ - создать файл через curl

Если у вас есть доступ к интернету с сервера, можете создать файл через curl:

```bash
# На сервере
curl -o /tmp/server-setup.sh https://raw.githubusercontent.com/your-repo/server-setup-bash.sh
chmod +x /tmp/server-setup.sh
/tmp/server-setup.sh
```

## Проверка типа файла

Перед запуском проверьте, что файл правильный:

```bash
# Проверить первые строки
head -5 /tmp/server-setup.sh

# Должно быть:
#!/bin/bash
# Postopus2 Complete Server Setup
# Full server setup for Postopus2 project
```

Если видите `Write-Host` - это PowerShell скрипт, удалите его и загрузите правильный.
