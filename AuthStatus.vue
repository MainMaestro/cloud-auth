<template>
  <div class="auth-status">
    <div v-if="loading" class="loading">
      Проверка авторизации...
    </div>
    
    <div v-else-if="isAuthenticated" class="authenticated">
      <div class="user-info">
        <h3>Добро пожаловать, {{ userInfo.username }}!</h3>
        <p><strong>Email:</strong> {{ userInfo.email }}</p>
        <p><strong>Роль:</strong> <span class="role-badge" :class="userInfo.role">{{ userInfo.role }}</span></p>
        <div v-if="userInfo.groups && userInfo.groups.length > 0">
          <p><strong>Группы:</strong></p>
          <div class="groups">
            <span 
              v-for="group in userInfo.groups" 
              :key="group.id" 
              class="group-badge"
            >
              {{ group.name }}
            </span>
          </div>
        </div>
      </div>
      
      <div class="auth-actions">
        <a href="/auth/profile" class="btn btn-primary">Профиль</a>
        <a v-if="isAdmin" href="/auth/admin/users" class="btn btn-admin">Админка</a>
        <button @click="logout" class="btn btn-secondary">Выйти</button>
      </div>
    </div>
    
    <div v-else class="not-authenticated">
      <p>Вы не авторизованы</p>
      <a href="/auth/login" class="btn btn-primary">Войти</a>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'

const loading = ref(true)
const isAuthenticated = ref(false)
const userInfo = ref(null)

const isAdmin = computed(() => {
  return userInfo.value?.role === 'admin'
})

const checkAuth = async () => {
  try {
    const response = await fetch('/api/check-auth', {
      credentials: 'include' // Важно для передачи куки
    })
    
    if (response.ok) {
      const data = await response.json()
      isAuthenticated.value = true
      userInfo.value = data.user
    } else {
      isAuthenticated.value = false
      userInfo.value = null
    }
  } catch (error) {
    console.error('Ошибка проверки авторизации:', error)
    isAuthenticated.value = false
    userInfo.value = null
  } finally {
    loading.value = false
  }
}

const logout = async () => {
  try {
    await fetch('/auth/logout', {
      method: 'GET',
      credentials: 'include'
    })
    
    // Перезагружаем страницу после выхода
    window.location.reload()
  } catch (error) {
    console.error('Ошибка при выходе:', error)
  }
}

onMounted(() => {
  checkAuth()
})

// Экспортируем функции для использования в других компонентах
defineExpose({
  checkAuth,
  isAuthenticated,
  userInfo,
  isAdmin
})
</script>

<style scoped>
.auth-status {
  padding: 20px;
  border: 1px solid #ddd;
  border-radius: 8px;
  margin: 20px 0;
  background: #f9f9f9;
}

.loading {
  text-align: center;
  color: #666;
}

.user-info {
  margin-bottom: 20px;
}

.user-info h3 {
  color: #2c3e50;
  margin-bottom: 10px;
}

.role-badge {
  padding: 4px 8px;
  border-radius: 4px;
  font-size: 0.9em;
  font-weight: bold;
}

.role-badge.admin {
  background: #e74c3c;
  color: white;
}

.role-badge.user {
  background: #3498db;
  color: white;
}

.groups {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
  margin-top: 5px;
}

.group-badge {
  background: #95a5a6;
  color: white;
  padding: 2px 6px;
  border-radius: 3px;
  font-size: 0.8em;
}

.auth-actions {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
}

.btn {
  padding: 8px 16px;
  border: none;
  border-radius: 4px;
  text-decoration: none;
  cursor: pointer;
  font-size: 14px;
  transition: background-color 0.3s;
}

.btn-primary {
  background: #3498db;
  color: white;
}

.btn-primary:hover {
  background: #2980b9;
}

.btn-admin {
  background: #e74c3c;
  color: white;
}

.btn-admin:hover {
  background: #c0392b;
}

.btn-secondary {
  background: #95a5a6;
  color: white;
}

.btn-secondary:hover {
  background: #7f8c8d;
}

.not-authenticated {
  text-align: center;
}

.not-authenticated p {
  margin-bottom: 15px;
  color: #666;
}
</style>