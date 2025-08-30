# 📋 Инструкция по интеграции авторизации в ZarinitNew

## 🔄 Шаг 1: Копирование файлов

Выполните следующие команды в терминале:

```bash
# Создаем папку для composables
mkdir -p /home/armen/Документы/ZarinitNew/ZarinitNew/src/composables

# Копируем composable для работы с авторизацией
cp /home/armen/Документы/cloud-auth/integration/useAuth.js /home/armen/Документы/ZarinitNew/ZarinitNew/src/composables/

# Копируем компонент статуса авторизации
cp /home/armen/Документы/cloud-auth/integration/AuthStatus.vue /home/armen/Документы/ZarinitNew/ZarinitNew/src/components/
```

## 🎯 Шаг 2: Простая интеграция

Добавьте компонент AuthStatus в любой из ваших существующих компонентов.

Например, в `App.vue`:

```vue
<script setup>
import { RouterView } from 'vue-router';
import SuperUserPage from './pages/superuser/ui/SuperUserPage.vue';
import AuthStatus from './components/AuthStatus.vue'; // Добавляем импорт
</script>

<template>
  <main>
    <!-- Добавляем компонент авторизации -->
    <AuthStatus />
    
    <RouterView />
  </main>
</template>

<style scoped>
</style>
```

## 🚀 Шаг 3: Продвинутая интеграция

Для более сложной логики используйте composable `useAuth`:

```vue
<script setup>
import { onMounted } from 'vue'
import { useAuth } from '@/composables/useAuth'

const { 
  isAuthenticated, 
  userInfo, 
  loading,
  isAdmin,
  checkAuth,
  logout, 
  hasRole, 
  hasGroup
} = useAuth()

// Проверяем авторизацию при загрузке
onMounted(() => {
  checkAuth()
})

// Пример: показывать контент только авторизованным пользователям
const showContent = computed(() => {
  return isAuthenticated.value && hasRole('admin')
})
</script>

<template>
  <div>
    <div v-if="loading">Загрузка...</div>
    
    <div v-else-if="isAuthenticated">
      <h1>Добро пожаловать, {{ userInfo.username }}!</h1>
      
      <!-- Контент только для админов -->
      <div v-if="isAdmin">
        <h2>Панель администратора</h2>
      </div>
      
      <!-- Ваш существующий контент -->
      <RouterView />
    </div>
    
    <div v-else>
      <p>Требуется авторизация</p>
      <a href="/auth/login">Войти</a>
    </div>
  </div>
</template>
```

## 🔧 API методы

### Основные методы:

- `checkAuth()` - проверить статус авторизации
- `logout()` - выйти из системы
- `hasRole(role)` - проверить роль пользователя
- `hasGroup(groupName)` - проверить принадлежность к группе
- `requireAuth()` - перенаправить на авторизацию если не авторизован
- `requireAdmin()` - проверить права администратора

### Состояние:

- `isAuthenticated` - авторизован ли пользователь
- `userInfo` - информация о пользователе
- `loading` - идет ли загрузка
- `isAdmin` - является ли пользователь администратором

## 🎨 Стилизация

Компонент `AuthStatus` имеет базовые стили. Вы можете их переопределить или создать свой компонент, используя composable `useAuth`.

## ✅ Проверка работы

После интеграции:

1. Откройте `http://localhost` в браузере
2. Вы должны увидеть блок с предложением войти
3. Нажмите "Войти" и авторизуйтесь (root@admin.com / 1)
4. После авторизации вы вернетесь на главную страницу и увидите информацию о пользователе

## 🔗 Полезные ссылки

- Авторизация: `http://localhost/auth/login`
- Профиль: `http://localhost/auth/profile`
- Админка: `http://localhost/auth/admin/users` (только для админов)
- API проверки: `http://localhost/api/check-auth`