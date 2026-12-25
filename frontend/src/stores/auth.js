import { defineStore } from 'pinia'
import apiClient from '../services/api'

export const useAuthStore = defineStore('auth', {
  state: () => ({
    user: JSON.parse(localStorage.getItem('taxi_borosy_user') || 'null'),
    token: localStorage.getItem('taxi_borosy_token') || null,
    loading: false,
    error: null,
  }),

  getters: {
    isAuthenticated: (state) => !!state.token && !!state.user,
    isPassenger: (state) => state.user?.role === 'passenger',
    isOwner: (state) => state.user?.role === 'vehicle_owner',
    isManager: (state) => state.user?.role === 'manager',
    userRole: (state) => state.user?.role || 'guest',
    userName: (state) => state.user?.full_name || state.user?.first_name || 'Utilisateur',
  },

  actions: {
    async login(phoneNumber, password) {
      this.loading = true
      this.error = null
      try {
        const response = await apiClient.post('/auth/login', { phone_number: phoneNumber, password })
        this.setAuth(response.data.token, response.data.user)
        return response.data
      } catch (err) {
        this.error = err.response?.data?.error || 'Erreur lors de la connexion'
        throw err
      } finally {
        this.loading = false
      }
    },

    async quickDemoLogin(role = 'passenger') {
      this.loading = true
      this.error = null
      try {
        const response = await apiClient.post('/auth/quick_demo_login', { role })
        this.setAuth(response.data.token, response.data.user)
        return response.data
      } catch (err) {
        this.error = err.response?.data?.error || 'Erreur lors de la connexion démo'
        throw err
      } finally {
        this.loading = false
      }
    },

    async register(userData) {
      this.loading = true
      this.error = null
      try {
        const response = await apiClient.post('/auth/register', { user: userData })
        this.setAuth(response.data.token, response.data.user)
        return response.data
      } catch (err) {
        this.error = err.response?.data?.error || "Erreur lors de l'inscription"
        throw err
      } finally {
        this.loading = false
      }
    },

    async fetchMe() {
      if (!this.token) return null
      try {
        const response = await apiClient.get('/auth/me')
        this.user = response.data.user
        localStorage.setItem('taxi_borosy_user', JSON.stringify(this.user))
        return this.user
      } catch (err) {
        this.logout()
        return null
      }
    },

    setAuth(token, user) {
      this.token = token
      this.user = user
      localStorage.setItem('taxi_borosy_token', token)
      localStorage.setItem('taxi_borosy_user', JSON.stringify(user))
    },

    logout() {
      this.token = null
      this.user = null
      localStorage.removeItem('taxi_borosy_token')
      localStorage.removeItem('taxi_borosy_user')
    },
  },
})
