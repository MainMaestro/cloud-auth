#!/bin/bash

echo "🔄 Копирование файлов авторизации в ZarinitNew..."

# Создаем папки если их нет
echo "📁 Создание папок..."
mkdir -p /home/armen/Документы/ZarinitNew/ZarinitNew/src/composables
mkdir -p /home/armen/Документы/ZarinitNew/ZarinitNew/src/components

# Копируем файлы
echo "📋 Копирование useAuth.js..."
cp /home/armen/Документы/cloud-auth/integration/useAuth.js /home/armen/Документы/ZarinitNew/ZarinitNew/src/composables/

echo "📋 Копирование AuthStatus.vue..."
cp /home/armen/Документы/cloud-auth/integration/AuthStatus.vue /home/armen/Документы/ZarinitNew/ZarinitNew/src/components/

# Проверяем результат
echo "✅ Проверка результата..."
if [ -f "/home/armen/Документы/ZarinitNew/ZarinitNew/src/composables/useAuth.js" ]; then
    echo "✅ useAuth.js скопирован успешно"
else
    echo "❌ Ошибка копирования useAuth.js"
fi

if [ -f "/home/armen/Документы/ZarinitNew/ZarinitNew/src/components/AuthStatus.vue" ]; then
    echo "✅ AuthStatus.vue скопирован успешно"
else
    echo "❌ Ошибка копирования AuthStatus.vue"
fi

echo ""
echo "🎯 Следующие шаги:"
echo "1. Откройте файл /home/armen/Документы/ZarinitNew/ZarinitNew/src/App.vue"
echo "2. Добавьте импорт: import AuthStatus from './components/AuthStatus.vue'"
echo "3. Добавьте компонент в template: <AuthStatus />"
echo "4. Сохраните файл и перезапустите фронтенд"
echo ""
echo "📖 Подробная инструкция: /home/armen/Документы/cloud-auth/INTEGRATION_GUIDE.md"