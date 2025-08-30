import { ref, computed } from 'vue'

// Глобальное состояние авторизации
const isAuthenticated = ref(false)
const userInfo = ref(null)
const loading = ref(false)

export function useAuth() {
  // Проверка авторизации
  const checkAuth = async () => {
    loading.value = true
    try {
      const response = await fetch('/api/check-auth', {
        credentials: 'include'
      })
      
      if (response.ok) {
        const data = await response.json()
        isAuthenticated.value = true
        userInfo.value = data.user
        return data.user
      } else {
        isAuthenticated.value = false
        userInfo.value = null
        return null
      }
    } catch (error) {
      console.error('Ошибка проверки авторизации:', error)
      isAuthenticated.value = false
      userInfo.value = null
      return null
    } finally {
      loading.value = false
    }
  }

  // Выход из системы
  const logout = async () => {
    try {
      await fetch('/auth/logout', {
        method: 'GET',
        credentials: 'include'
      })
      
      isAuthenticated.value = false
      userInfo.value = null
      
      // Перенаправляем на страницу входа
      window.location.href = '/auth/login'
    } catch (error) {
      console.error('Ошибка при выходе:', error)
    }
  }

  // Проверка роли пользователя
  const hasRole = (role) => {
    return userInfo.value?.role === role
  }

  // Проверка принадлежности к группе
  const hasGroup = (groupName) => {
    return userInfo.value?.groups?.some(group => group.name === groupName) || false
  }

  // Проверка, является ли пользователь администратором
  const isAdmin = computed(() => {
    return userInfo.value?.role === 'admin'
  })

  // Проверка группы с паролем
  const checkGroupPassword = async (groupName, password) => {
    try {
      const response = await fetch('/api/check-group', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        credentials: 'include',
        body: JSON.stringify({
          group_name: groupName,
          password: password
        })
      })
      
      const data = await response.json()
      return {
        success: response.ok,
        message: data.message || (response.ok ? 'Доступ разрешен' : 'Доступ запрещен')
      }
    } catch (error) {
      console.error('Ошибка проверки группы:', error)
      return {
        success: false,
        message: 'Ошибка сети'
      }
    }
  }

  // Генерация пароля для группы (только для админов)
  const generateGroupPassword = async (groupName) => {
    try {
      const response = await fetch('/api/generate-password', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        credentials: 'include',
        body: JSON.stringify({
          group_name: groupName
        })
      })
      
      const data = await response.json()
      return {
        success: response.ok,
        password: data.password,
        message: data.message
      }
    } catch (error) {
      console.error('Ошибка генерации пароля:', error)
      return {
        success: false,
        message: 'Ошибка сети'
      }
    }
  }

  // Защита маршрута - перенаправление на авторизацию если не авторизован
  const requireAuth = () => {
    if (!isAuthenticated.value) {
      window.location.href = '/auth/login'
      return false
    }
    return true
  }

  // Защита маршрута для админов
  const requireAdmin = () => {
    if (!requireAuth()) return false
    
    if (!isAdmin.value) {
      alert('Доступ запрещен. Требуются права администратора.')
      return false
    }
    return true
  }

  return {
    // Состояние
    isAuthenticated,
    userInfo,
    loading,
    isAdmin,
    
    // Методы
    checkAuth,
    logout,
    hasRole,
    hasGroup,
    checkGroupPassword,
    generateGroupPassword,
    requireAuth,
    requireAdmin
  }
}