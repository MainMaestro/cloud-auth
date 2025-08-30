# Cloud Auth System

Система авторизации с фронтендом и бэкендом, работающая через Docker Compose с reverse proxy.

## Архитектура

- **Backend**: Flask MVC приложение авторизации (порт 5001)
- **Frontend**: Vue.js SPA приложение (порт 8080)
- **Database**: PostgreSQL (порт 5432)
- **Reverse Proxy**: Nginx (порт 80)

## Маршрутизация

- `/` - Главная страница фронтенда
- `/dashboard` - Панель управления фронтенда
- `/auth/*` - Все запросы авторизации идут на Flask бэкенд
- `/api/*` - API запросы идут на Flask бэкенд
- `/static/*` - Статические файлы бэкенда

## Быстрый старт

### 1. Запуск всей системы

```bash
# Сборка и запуск всех сервисов
docker-compose up --build

# Или в фоновом режиме
docker-compose up --build -d
```

### 2. Доступ к приложению

- **Главная страница**: http://localhost
- **Авторизация**: http://localhost/auth/login
- **API**: http://localhost/api/
- **Админка бэкенда**: http://localhost/auth/admin/users

### 3. Учетные данные по умолчанию

- **Email**: root@admin.com
- **Пароль**: 1

## Разработка

### Запуск отдельных сервисов для разработки

#### Backend (Flask)
```bash
# Установка зависимостей
pip install -r requirements.txt

# Запуск базы данных
docker-compose up db -d

# Запуск Flask приложения
python app.py
```

#### Frontend (Vue.js)
```bash
cd frontend

# Установка зависимостей
npm install

# Запуск dev сервера
npm run dev
```

### Структура проекта

```
cloud-auth/
├── app.py                 # Flask приложение
├── models.py             # Модели базы данных
├── requirements.txt      # Python зависимости
├── Dockerfile           # Docker образ для бэкенда
├── docker-compose.yml   # Конфигурация всех сервисов
├── nginx/
│   └── nginx.conf       # Конфигурация reverse proxy
├── frontend/
│   ├── src/
│   │   ├── App.vue      # Главный компонент
│   │   ├── main.js      # Точка входа
│   │   └── components/  # Vue компоненты
│   ├── package.json     # Node.js зависимости
│   ├── Dockerfile       # Docker образ для фронтенда
│   └── nginx.conf       # Nginx для фронтенда
└── templates/           # Flask шаблоны
```

## Особенности интеграции

### Работа с куками авторизации

Фронтенд автоматически:
1. Проверяет наличие куки `session` от Flask
2. Делает запрос к `/api/check-auth` для валидации сессии
3. Получает информацию о пользователе и его группах
4. Сохраняет данные в localStorage для быстрого доступа
5. Автоматически перенаправляет на страницу авторизации при отсутствии сессии

### API Endpoints

- `GET /api/check-auth` - Проверка авторизации и получение данных пользователя
- `POST /api/check-group` - Проверка группы и пароля
- `POST /api/generate-password` - Генерация пароля для группы

### Reverse Proxy конфигурация

Nginx автоматически маршрутизирует запросы:
- Запросы к `/auth/*` → Flask backend
- Запросы к `/api/*` → Flask backend  
- Запросы к `/static/*` → Flask backend
- Все остальные запросы → Vue.js frontend

## Команды Docker

```bash
# Сборка и запуск
docker-compose up --build

# Запуск в фоне
docker-compose up -d

# Остановка
docker-compose down

# Просмотр логов
docker-compose logs -f

# Пересборка конкретного сервиса
docker-compose build frontend
docker-compose build auth-backend

# Запуск конкретного сервиса
docker-compose up frontend
```

## Отладка

### Проверка сервисов
```bash
# Статус контейнеров
docker-compose ps

# Логи конкретного сервиса
docker-compose logs frontend
docker-compose logs auth-backend
docker-compose logs reverse-proxy

# Подключение к контейнеру
docker-compose exec frontend sh
docker-compose exec auth-backend bash
```

### Проверка сети
```bash
# Проверка доступности сервисов
curl http://localhost/
curl http://localhost/auth/login
curl http://localhost/api/check-auth
```

## Производственное развертывание

Для продакшена рекомендуется:

1. Использовать переменные окружения для секретов
2. Настроить SSL/TLS сертификаты
3. Использовать внешнюю базу данных
4. Настроить мониторинг и логирование
5. Добавить health checks

Пример для продакшена:
```yaml
# docker-compose.prod.yml
services:
  auth-backend:
    environment:
      - FLASK_ENV=production
      - SECRET_KEY=${SECRET_KEY}
      - DATABASE_URL=${DATABASE_URL}
```