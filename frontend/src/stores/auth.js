import { defineStore } from 'pinia'
import apiClient from '../services/api'

// Promesse mémorisée de la vérification de session : le serveur n'est
// interrogé qu'une fois au démarrage, pas à chaque navigation.
let sessionVerifiee = null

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

    // Le rôle lu dans le localStorage n'est qu'un cache : on le remplace par
    // la réponse serveur avant d'appliquer les gardes de route.
    async fetchMe() {
      if (!this.token) return null
      try {
        const response = await apiClient.get('/auth/me', {
          // Le routeur attend cette réponse : sur un réseau faible, l'écran resterait blanc.
          timeout: 8000,
        })
        this.user = response.data.user
        localStorage.setItem('taxi_borosy_user', JSON.stringify(this.user))
        return this.user
      } catch (err) {
        // 401 explicite : le serveur refuse le token, on purge la session.
        // Une erreur réseau, elle, ne doit pas déconnecter violemment :
        // on garde l'état local et le prochain appel serveur tranchera.
        if (err.response?.status === 401) {
          this.logout()
        }
        return null
      }
    },

    // Vérification unique de la session, appelée par le routeur : la promesse
    // est mémorisée pour ne pas re-demander /auth/me à chaque navigation.
    verifierSession() {
      if (!sessionVerifiee) {
        sessionVerifiee = this.fetchMe()
      }
      return sessionVerifiee
    },

    setAuth(token, user) {
      this.token = token
      this.user = user
      localStorage.setItem('taxi_borosy_token', token)
      localStorage.setItem('taxi_borosy_user', JSON.stringify(user))
    },

    logout() {
      // Déconnexion serveur (le backend invalide le token). Le token est lu
      // avant : il est effacé juste en dessous, et l'intercepteur axios ne
      // l'ajouterait plus en header. Un échec ne bloque jamais le nettoyage
      // local (API injoignable, token déjà expiré…).
      const token = this.token
      if (token) {
        apiClient
          .post('/auth/logout', null, { headers: { Authorization: `Bearer ${token}` } })
          .catch(() => {
            // La purge locale ci-dessous fait foi.
          })
      }
      this.token = null
      this.user = null
      localStorage.removeItem('taxi_borosy_token')
      localStorage.removeItem('taxi_borosy_user')
    },
  },
})
