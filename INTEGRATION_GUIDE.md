# 🔗 Полная инструкция по интеграции авторизации в ZarinitNew

## 📁 Файлы для копирования

Все необходимые файлы находятся в папке `/home/armen/Документы/cloud-auth/integration/`:

1. `useAuth.js` - composable для работы с авторизацией
2. `AuthStatus.vue` - готовый компонент для отображения статуса авторизации

## 🔄 Команды для копирования (выполните в терминале)

```bash
# 1. Создаем папку для composables
mkdir -p /home/armen/Документы/ZarinitNew/ZarinitNew/src/composables

# 2. Копируем composable
cp /home/armen/Документы/cloud-auth/integration/useAuth.js /home/armen/Документы/ZarinitNew/ZarinitNew/src/composables/

# 3. Копируем компонент
cp /home/armen/Документы/cloud-auth/integration/AuthStatus.vue /home/armen/Документы/ZarinitNew/ZarinitNew/src/components/
```

## 🎯 Быстрая интеграция

### Вариант 1: Добавить в App.vue

Откройте файл `/home/armen/Документы/ZarinitNew/ZarinitNew/src/App.vue` и измените его:

```vue
<script setup>
import { RouterView } from 'vue-router';
import SuperUserPage from './pages/superuser/ui/SuperUserPage.vue';
import AuthStatus from './components/AuthStatus.vue'; // ← Добавить эту строку
</script>

<template>
  <main>
    <!-- Добавить компонент авторизации -->
    <AuthStatus />
    
    <RouterView />
  </main>
</template>

<style scoped>
</style>
```

### Вариант 2: Добавить в любую страницу

Например, в `/home/armen/Документы/ZarinitNew/ZarinitNew/src/pages/superuser/ui/SuperUserPage.vue`:

```vue
<script setup>
// Ваши существующие импорты...
import AuthStatus from '@/components/AuthStatus.vue'; // ← Добавить
</script>

<template>
  <div>
    <!-- Добавить в начало шаблона -->
    <AuthStatus />
    
    <!-- Ваш существующий контент -->
  </div>
</template>
```

## 🚀 Продвинутая интеграция с useAuth

Если хотите больше контроля, используйте composable напрямую:

```vue
<script setup>
import { onMounted, computed } from 'vue'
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

// Показывать контент только авторизованным
const canViewContent = computed(() => {
  return isAuthenticated.value
})

// Показывать админские функции
const canManage = computed(() => {
  return isAdmin.value || hasGroup('Менеджеры')
})
</script>

<template>
  <div>
    <!-- Индикатор загрузки -->
    <div v-if="loading" class="loading">
      Проверка авторизации...
    </div>
    
    <!-- Контент для авторизованных -->
    <div v-else-if="canViewContent">
      <div class="user-bar">
        <span>Привет, {{ userInfo.username }}!</span>
        <button @click="logout">Выйти</button>
      </div>
      
      <!-- Админские функции -->
      <div v-if="canManage" class="admin-panel">
        <h3>Панель управления</h3>
        <a href="/auth/admin/users">Управление пользователями</a>
      </div>
      
      <!-- Ваш основной контент -->
      <RouterView />
    </div>
    
    <!-- Предложение авторизоваться -->
    <div v-else class="auth-required">
      <h2>Требуется авторизация</h2>
      <p>Для доступа к системе необходимо войти в аккаунт</p>
      <a href="/auth/login" class="login-btn">Войти в систему</a>
    </div>
  </div>
</template>

<style scoped>
.loading {
  text-align: center;
  padding: 20px;
  color: #666;
}

.user-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px;
  background: #f5f5f5;
  border-radius: 4px;
  margin-bottom: 20px;
}

.admin-panel {
  background: #fff3cd;
  border: 1px solid #ffeaa7;
  padding: 15px;
  border-radius: 4px;
  margin-bottom: 20px;
}

.auth-required {
  text-align: center;
  padding: 40px;
}

.login-btn {
  display: inline-block;
  padding: 12px 24px;
  background: #007bff;
  color: white;
  text-decoration: none;
  border-radius: 4px;
  margin-top: 20px;
}

.login-btn:hover {
  background: #0056b3;
}
</style>
```

## 🔧 Доступные методы и свойства

### Состояние:
- `isAuthenticated` - авторизован ли пользователь (boolean)
- `userInfo` - объект с данными пользователя (username, email, role, groups)
- `loading` - идет ли проверка авторизации (boolean)
- `isAdmin` - является ли пользователь администратором (computed boolean)

### Методы:
- `checkAuth()` - проверить статус авторизации
- `logout()` - выйти из системы
- `hasRole(role)` - проверить роль ('admin' или 'user')
- `hasGroup(groupName)` - проверить принадлежность к группе
- `checkGroupPassword(groupName, password)` - проверить пароль группы
- `generateGroupPassword(groupName)` - сгенерировать пароль для группы (только админы)
- `requireAuth()` - перенаправить на авторизацию если не авторизован
- `requireAdmin()` - проверить права администратора

## 🎨 Кастомизация стилей

Компонент `AuthStatus` имеет базовые стили. Вы можете:

1. Переопределить CSS классы в своих стилях
2. Создать свой компонент, используя `useAuth` composable
3. Изменить стили прямо в файле `AuthStatus.vue`

## ✅ Проверка работы

После интеграции:

1. Запустите `docker compose up -d` в папке cloud-auth
2. Откройте `http://localhost` в браузере
3. Вы должны увидеть блок авторизации
4. Войдите с данными: `root@admin.com` / `1`
5. После входа вы увидите информацию о пользователе

## 🔗 Полезные ссылки

- **Вход**: http://localhost/auth/login
- **Профиль**: http://localhost/auth/profile  
- **Админка**: http://localhost/auth/admin/users
- **API**: http://localhost/api/check-auth

## 🆘 Решение проблем

### Проблема: "Файл не найден"
Убедитесь, что скопировали файлы в правильные папки и пути импорта корректны.

### Проблема: "CORS ошибки"
Убедитесь, что используете `credentials: 'include'` в fetch запросах.

### Проблема: "Куки не сохраняются"
Проверьте, что фронтенд и бэкенд работают на одном домене (localhost).

### Проблема: "Компонент не отображается"
Проверьте консоль браузера на ошибки импорта и убедитесь, что файлы скопированы.