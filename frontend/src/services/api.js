import axios from 'axios'

const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:3001/api/v1'

const apiClient = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  },
})

apiClient.interceptors.request.use((config) => {
  const token = localStorage.getItem('taxi_borosy_token')
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
}, (error) => {
  return Promise.reject(error)
})

apiClient.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response && error.response.status === 401) {
      // Don't auto-redirect if checking auth or on login page
      const isAuthRoute = window.location.pathname.includes('/login') || window.location.pathname.includes('/register')
      if (!isAuthRoute && !error.config.url.includes('/auth/me')) {
        localStorage.removeItem('taxi_borosy_token')
        localStorage.removeItem('taxi_borosy_user')
      }
    }
    return Promise.reject(error)
  }
)

export default apiClient
