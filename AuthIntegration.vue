<template>
  <div class="auth-integration">
    <!-- Компонент для интеграции с системой авторизации -->
    <div v-if="!isAuthenticated" class="auth-required">
      <div class="auth-card">
        <h3>Требуется авторизация</h3>
        <p>Для доступа к системе необходимо войти в систему</p>
        <button @click="redirectToLogin" class="login-button">
          Войти в систему
        </button>
      </div>
    </div>
    
    <div v-else class="auth-info">
      <div class="user-info">
        <h4>Добро пожаловать, {{ userInfo.username }}!</h4>
        <p>Email: {{ userInfo.email }}</p>
        <p>Роль: {{ userInfo.role }}</p>
        <p v-if="userInfo.groups && userInfo.groups.length">
          Группы: {{ userInfo.groups.map(g => g.name).join(', ') }}
        </p>
        <button @click="logout" class="logout-button">Выйти</button>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, onMounted } from 'vue'
import Cookies from 'js-cookie'

export default {
  name: 'AuthIntegration',
  setup() {
    const isAuthenticated = ref(false)
    const userInfo = ref({})

    const checkAuth = async () => {
      // Проверяем куки авторизации от Flask приложения
      const sessionCookie = Cookies.get('session')
      
      if (sessionCookie) {
        try {
          // Проверяем валидность сессии через API
          const response = await fetch('/api/check-auth', {
            method: 'GET',
            credentials: 'include',
            headers: {
              'Content-Type': 'application/json'
            }
          })
          
          if (response.ok) {
            const data = await response.json()
            isAuthenticated.value = true
            userInfo.value = {
              username: data.user.username,
              email: data.user.email,
              role: data.user.role,
              groups: data.groups
            }
            localStorage.setItem('userInfo', JSON.stringify(userInfo.value))
          } else {
            // Сессия недействительна
            isAuthenticated.value = false
            Cookies.remove('session')
            localStorage.removeItem('userInfo')
          }
        } catch (error) {
          console.error('Ошибка проверки авторизации:', error)
          // В случае ошибки проверяем localStorage
          const savedUserInfo = localStorage.getItem('userInfo')
          if (savedUserInfo) {
            isAuthenticated.value = true
            userInfo.value = JSON.parse(savedUserInfo)
          } else {
            isAuthenticated.value = false
          }
        }
      } else {
        isAuthenticated.value = false
        localStorage.removeItem('userInfo')
      }
    }

    const redirectToLogin = () => {
      // Перенаправляем на страницу логина бэкенда
      window.location.href = '/auth/login'
    }

    const logout = () => {
      // Очищаем куки и localStorage
      Cookies.remove('session')
      localStorage.removeItem('userInfo')
      isAuthenticated.value = false
      userInfo.value = {}
      // Перенаправляем на страницу логаута бэкенда
      window.location.href = '/auth/logout'
    }

    onMounted(() => {
      checkAuth()
      // Проверяем авторизацию каждые 30 секунд
      setInterval(checkAuth, 30000)
    })

    return {
      isAuthenticated,
      userInfo,
      redirectToLogin,
      logout
    }
  }
}
</script>

<style scoped>
.auth-integration {
  margin: 1rem 0;
}

.auth-required {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 200px;
}

.auth-card {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 16px;
  padding: 2rem;
  text-align: center;
  color: white;
  max-width: 400px;
}

.auth-card h3 {
  margin-bottom: 1rem;
  font-size: 1.5rem;
}

.auth-card p {
  margin-bottom: 1.5rem;
  opacity: 0.9;
}

.login-button, .logout-button {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  border: none;
  padding: 1rem 2rem;
  border-radius: 12px;
  font-size: 1rem;
  font-weight: 600;
  cursor: pointer;
  transition: transform 0.3s, box-shadow 0.3s;
}

.login-button:hover, .logout-button:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.3);
}

.auth-info {
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 16px;
  padding: 1.5rem;
  color: white;
}

.user-info h4 {
  margin-bottom: 0.5rem;
  font-size: 1.25rem;
}

.user-info p {
  margin-bottom: 0.5rem;
  opacity: 0.9;
}

.logout-button {
  margin-top: 1rem;
  padding: 0.5rem 1rem;
  font-size: 0.9rem;
}
</style>