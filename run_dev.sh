#!/bin/bash

# Скрипт для запуска системы в режиме разработки без Docker

echo "🚀 Запуск системы в режиме разработки"

# Проверяем наличие Python
if ! command -v python3 &> /dev/null; then
    echo "❌ Python3 не найден. Установите Python3."
    exit 1
fi

# Проверяем наличие Node.js
if ! command -v node &> /dev/null; then
    echo "❌ Node.js не найден. Установите Node.js."
    exit 1
fi

# Проверяем наличие PostgreSQL
if ! command -v psql &> /dev/null; then
    echo "⚠️  PostgreSQL не найден. Убедитесь, что PostgreSQL запущен на localhost:5432"
fi

echo "📦 Установка зависимостей Python..."
pip3 install -r requirements.txt

echo "📦 Установка зависимостей Node.js..."
cd frontend
npm install
cd ..

echo "🗄️  Настройка базы данных..."
export DATABASE_URL="postgresql://postgres:1@localhost/adminka"
export ROOT_USER_EMAIL="root@admin.com"
export ROOT_USER_PASSWORD="1"
export FLASK_ENV="development"

echo "🌐 Запуск фронтенда..."
cd frontend
npm run dev &
FRONTEND_PID=$!
cd ..

echo "⚙️  Запуск бэкенда..."
python3 app.py &
BACKEND_PID=$!

echo "✅ Система запущена!"
echo "🌐 Фронтенд: http://localhost:8080"
echo "⚙️  Бэкенд: http://localhost:5001"
echo ""
echo "Для остановки нажмите Ctrl+C"

# Функция для корректного завершения процессов
cleanup() {
    echo "🛑 Остановка сервисов..."
    kill $FRONTEND_PID 2>/dev/null
    kill $BACKEND_PID 2>/dev/null
    exit 0
}

# Обработчик сигнала завершения
trap cleanup SIGINT SIGTERM

# Ожидание завершения
wait