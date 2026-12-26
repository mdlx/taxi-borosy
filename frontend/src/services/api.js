import axios from 'axios'

// En dev, on passe par le proxy Vite (voir vite.config.js) : pas d'hôte codé en dur.
// Pour un build mobile (Capacitor), définir VITE_API_URL avec l'URL absolue de l'API.
const API_BASE_URL = import.meta.env.VITE_API_URL || '/api/v1'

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
      // /auth/me et /auth/logout gèrent leur propre purge (fetchMe et
      // logout()) : pas de rechargement de page en leur place.
      const gereLaSession =
        error.config.url.includes('/auth/me') || error.config.url.includes('/auth/logout')
      if (!isAuthRoute && !gereLaSession) {
        const etaitConnecte = !!localStorage.getItem('taxi_borosy_token')
        localStorage.removeItem('taxi_borosy_token')
        localStorage.removeItem('taxi_borosy_user')
        // Session expirée : sans ce renvoi, l'écran restait ouvert et chaque
        // action échouait sans dire pourquoi.
        if (etaitConnecte) window.location.assign('/login')
      }
    }
    return Promise.reject(error)
  }
)

export default apiClient
