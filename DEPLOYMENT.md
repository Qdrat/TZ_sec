# 🚀 Руководство по развертыванию

## Обзор проекта

Полнофункциональное приложение "Сервис ремонта и чистки" включает:
- **Backend**: FastAPI + PostgreSQL + Redis
- **Frontend**: Flutter мобильное приложение
- **Infrastructure**: Docker + Nginx
- **Роли**: Клиент, Сервис, ПВЗ, Админ

## 🏗️ Архитектура

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Flutter App   │    │   PWA (Web)     │    │   Admin Panel   │
└─────────┬───────┘    └─────────┬───────┘    └─────────┬───────┘
          │                      │                      │
          └──────────────────────┼──────────────────────┘
                                 │
                    ┌─────────────▼─────────────┐
                    │        Nginx Proxy        │
                    └─────────────┬─────────────┘
                                  │
                    ┌─────────────▼─────────────┐
                    │     FastAPI Backend       │
                    └─────────────┬─────────────┘
                                  │
          ┌───────────────────────┼───────────────────────┐
          │                       │                       │
┌─────────▼─────────┐    ┌─────────▼─────────┐    ┌─────────▼─────────┐
│   PostgreSQL      │    │      Redis        │    │   File Storage    │
│   (Database)      │    │    (Cache/SMS)    │    │   (Uploads)       │
└───────────────────┘    └───────────────────┘    └───────────────────┘
```

## 📋 Предварительные требования

### На сервере:
- Linux (Ubuntu 20.04+)
- Docker & Docker Compose
- 2GB RAM минимум
- 10GB свободного места
- Порты 80, 443, 5432, 6379

### Для разработки:
- Python 3.11+
- Flutter 3.16+
- Android SDK
- PostgreSQL 15+
- Redis 7+

## 🚀 Быстрое развертывание

### 1. Клонирование и настройка
```bash
# Клонируйте репозиторий
git clone <your-repo-url>
cd repair_service_app

# Сделайте скрипты исполняемыми
chmod +x deployment/deploy.sh
chmod +x build_apk.sh
```

### 2. Развертывание backend
```bash
# Запуск автоматического развертывания
./deployment/deploy.sh
```

Скрипт автоматически:
- Установит Docker и Docker Compose
- Настроит PostgreSQL и Redis
- Соберет и запустит FastAPI
- Настроит Nginx reverse proxy
- Создаст SSL сертификаты

### 3. Сборка Flutter APK
```bash
# Автоматическая сборка APK
./build_apk.sh
```

## 🔧 Ручное развертывание

### Backend (FastAPI + PostgreSQL + Redis)

```bash
cd backend

# Создание виртуального окружения
python -m venv venv
source venv/bin/activate

# Установка зависимостей
pip install -r requirements.txt

# Настройка переменных окружения
cp config.py .env
# Отредактируйте .env файл

# Запуск миграций
alembic upgrade head

# Запуск сервера
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

### Frontend (Flutter)

```bash
cd frontend

# Получение зависимостей
flutter pub get

# Настройка API URL в lib/services/auth_service.dart
# Замените localhost на ваш сервер

# Сборка APK
flutter build apk --release
```

## 🌐 Доступ к приложению

После развертывания:

- **API**: `http://your-server/`
- **API Docs**: `http://your-server/docs`
- **Health Check**: `http://your-server/health`
- **Flutter APK**: `repair_service_app.apk`

## 📊 Мониторинг и логи

```bash
# Просмотр логов всех сервисов
docker-compose logs -f

# Логи конкретного сервиса
docker-compose logs -f backend
docker-compose logs -f postgres

# Статус сервисов
docker-compose ps

# Использование ресурсов
docker stats
```

## 🔐 Безопасность

### Production настройки:

1. **Измените пароли** в `docker-compose.yml`:
```yaml
environment:
  POSTGRES_PASSWORD: your-secure-password
  SECRET_KEY: your-super-secret-key
```

2. **Настройте SSL сертификаты**:
```bash
# Замените самоподписанные сертификаты
cp your-cert.crt deployment/ssl/server.crt
cp your-key.key deployment/ssl/server.key
```

3. **Настройте firewall**:
```bash
sudo ufw allow 80
sudo ufw allow 443
sudo ufw deny 5432  # Закройте прямой доступ к PostgreSQL
sudo ufw deny 6379  # Закройте прямой доступ к Redis
```

4. **Обновите CORS настройки** в `main.py`:
```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=["https://yourdomain.com"],  # Только ваш домен
    allow_credentials=True,
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)
```

## 📱 Тестирование приложения

### 1. Тестовые данные
После развертывания доступны тестовые аккаунты:
- **Клиент**: `+7 900 123-45-67`
- **Сервис**: `+7 900 234-56-78`
- **ПВЗ**: `+7 900 345-67-89`

### 2. API тестирование
```bash
# Проверка health check
curl http://localhost/health

# Отправка SMS (заглушка)
curl -X POST http://localhost/auth/send-sms \
  -H "Content-Type: application/json" \
  -d '{"phone_number": "+7 900 123-45-67"}'

# Проверка SMS кода (используйте код из логов)
curl -X POST http://localhost/auth/verify \
  -H "Content-Type: application/json" \
  -d '{"phone_number": "+7 900 123-45-67", "code": "1234"}'
```

### 3. Flutter приложение
1. Установите APK на Android устройство
2. Обновите API URL в настройках
3. Протестируйте вход по номеру телефона

## 🛠️ Разработка

### Структура проекта:
```
repair_service_app/
├── backend/              # FastAPI сервер
│   ├── routers/         # API endpoints
│   ├── models.py        # SQLAlchemy модели
│   ├── schemas.py       # Pydantic схемы
│   └── auth.py          # Аутентификация
├── frontend/            # Flutter приложение
│   ├── lib/
│   │   ├── screens/     # Экраны приложения
│   │   ├── services/    # API сервисы
│   │   └── models/      # Модели данных
│   └── pubspec.yaml     # Зависимости
├── deployment/          # Docker конфигурация
│   ├── docker-compose.yml
│   ├── nginx.conf
│   └── deploy.sh
└── docs/               # Документация
```

### Добавление новых функций:

1. **Backend**: Добавьте endpoints в `routers/`
2. **Models**: Обновите модели в `models.py`
3. **Frontend**: Создайте экраны в `lib/screens/`
4. **API**: Обновите сервисы в `lib/services/`

## 📞 Поддержка

При возникновении проблем:

1. Проверьте логи: `docker-compose logs -f`
2. Убедитесь в доступности портов
3. Проверьте конфигурацию в `.env` файлах
4. Перезапустите сервисы: `docker-compose restart`

## 🎯 Следующие шаги

После успешного развертывания:

1. **Интеграция с SMS провайдером** (сейчас заглушка)
2. **Добавление платежной системы**
3. **Настройка push-уведомлений**
4. **Добавление аналитики**
5. **Оптимизация производительности**

---

**Проект готов к использованию!** 🎉
