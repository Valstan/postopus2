# Исправление кодировки файлов для сервера

## Проблема
При копировании файлов на сервер кириллица отображается как кракозябры из-за неправильной кодировки.

## Решение

### Вариант 1: Использовать файл без кириллицы (рекомендуется)
Используйте файл `complete-server-setup-clean.sh` - он содержит только английский текст и будет корректно отображаться на сервере.

### Вариант 2: Правильное копирование файла

#### На Windows (перед загрузкой на сервер):
```powershell
# Конвертируем файл в UTF-8 без BOM
Get-Content complete-server-setup.sh -Encoding UTF8 | Set-Content complete-server-setup-utf8.sh -Encoding UTF8
```

#### На сервере (после загрузки):
```bash
# Устанавливаем правильную кодировку
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# Или для текущей сессии
locale-gen en_US.UTF-8
update-locale LANG=en_US.UTF-8
```

### Вариант 3: Создать файл прямо на сервере

Подключитесь к серверу и создайте файл напрямую:

```bash
# Подключитесь к серверу
ssh -p 49290 root@217.107.34.231

# Создайте файл
nano /tmp/server-setup.sh

# Скопируйте содержимое из complete-server-setup-clean.sh
# Сохраните файл (Ctrl+X, Y, Enter)

# Сделайте файл исполняемым
chmod +x /tmp/server-setup.sh

# Запустите
/tmp/server-setup.sh
```

## Рекомендуемые файлы для использования:

1. **`complete-server-setup-clean.sh`** - без эмодзи и кириллицы (лучший вариант)
2. **`complete-server-setup-utf8.sh`** - с эмодзи, но в UTF-8
3. **`complete-server-setup.sh`** - оригинальный файл (может быть проблемы с кодировкой)

## Проверка кодировки на сервере:

```bash
# Проверить кодировку файла
file server-setup.sh

# Проверить содержимое
head -5 server-setup.sh

# Если видите кракозябры, используйте:
iconv -f UTF-8 -t ASCII//IGNORE server-setup.sh > server-setup-clean.sh
```

## Быстрый способ:

1. Используйте файл `complete-server-setup-clean.sh`
2. Загрузите его на сервер
3. Запустите: `chmod +x complete-server-setup-clean.sh && ./complete-server-setup-clean.sh`

Этот файл гарантированно будет работать без проблем с кодировкой!
