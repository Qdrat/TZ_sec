#!/bin/bash

# Скрипт для развертывания сервиса ремонта на Linux сервере

set -e

echo "🚀 Начинаем развертывание сервиса ремонта..."

# Проверка наличия Docker и Docker Compose
if ! command -v docker &> /dev/null; then
    echo "❌ Docker не установлен. Устанавливаем..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    sudo usermod -aG docker $USER
    rm get-docker.sh
    echo "✅ Docker установлен. Перезайдите в систему для применения изменений."
fi

if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose не установлен. Устанавливаем..."
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
    echo "✅ Docker Compose установлен."
fi

# Создание директорий
echo "📁 Создание необходимых директорий..."
mkdir -p uploads ssl logs

# Копирование файлов конфигурации
echo "⚙️ Настройка конфигурации..."

# Создание .env файла для backend
cat > ../backend/.env << EOF
DATABASE_URL=postgresql://user:password@postgres:5432/repair_service
SECRET_KEY=$(openssl rand -hex 32)
REDIS_HOST=redis
REDIS_PORT=6379
SMS_API_KEY=your-sms-api-key
SMS_API_URL=https://api.sms-provider.com
UPLOAD_DIR=./uploads
MAX_FILE_SIZE=10485760
API_V1_STR=/api/v1
PROJECT_NAME=Repair Service API
BACKEND_CORS_ORIGINS=["http://localhost:3000", "http://localhost:8080"]
EOF

# Генерация SSL сертификатов (самоподписанные для тестирования)
if [ ! -f ssl/server.crt ]; then
    echo "🔒 Генерация SSL сертификатов..."
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout ssl/server.key \
        -out ssl/server.crt \
        -subj "/C=RU/ST=Moscow/L=Moscow/O=RepairService/CN=localhost"
fi

# Сборка и запуск контейнеров
echo "🐳 Сборка и запуск Docker контейнеров..."
docker-compose down --remove-orphans
docker-compose build --no-cache
docker-compose up -d

# Ожидание запуска сервисов
echo "⏳ Ожидание запуска сервисов..."
sleep 30

# Проверка статуса сервисов
echo "🔍 Проверка статуса сервисов..."
docker-compose ps

# Проверка доступности API
echo "🌐 Проверка доступности API..."
if curl -f http://localhost/health > /dev/null 2>&1; then
    echo "✅ API доступен по адресу: http://localhost"
else
    echo "❌ API недоступен. Проверьте логи: docker-compose logs backend"
fi

# Создание файла с информацией о развертывании
cat > deployment_info.txt << EOF
🚀 Сервис ремонта успешно развернут!

📍 Доступные адреса:
- API: http://localhost
- API Docs: http://localhost/docs
- Health Check: http://localhost/health

🔧 Управление:
- Просмотр логов: docker-compose logs -f
- Остановка: docker-compose down
- Перезапуск: docker-compose restart
- Обновление: docker-compose pull && docker-compose up -d

📊 Мониторинг:
- PostgreSQL: localhost:5432 (user: user, password: password, db: repair_service)
- Redis: localhost:6379

🔐 Безопасность:
- Измените пароли в production
- Настройте SSL сертификаты
- Настройте firewall
- Обновите SECRET_KEY в .env файле

📱 Flutter приложение:
- Обновите API_URL в lib/services/auth_service.dart
- Скомпилируйте APK: flutter build apk --release
EOF

echo ""
echo "✅ Развертывание завершено!"
echo "📄 Информация о развертывании сохранена в deployment_info.txt"
echo ""
echo "🌐 API доступен по адресу: http://localhost"
echo "📚 Документация API: http://localhost/docs"
echo ""
echo "🔧 Для управления используйте: docker-compose [command]"
