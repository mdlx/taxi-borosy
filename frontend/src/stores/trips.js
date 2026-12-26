import { defineStore } from 'pinia'
import apiClient from '../services/api'

export const useTripsStore = defineStore('trips', {
  state: () => ({
    trips: [],
    currentTrip: null,
    cities: [],
    manifest: null,
    loading: false,
    error: null,
  }),

  actions: {
    async fetchTrips(filters = {}) {
      this.loading = true
      this.error = null
      try {
        const response = await apiClient.get('/trips', { params: filters })
        this.trips = response.data
        return this.trips
      } catch (err) {
        this.error = err.response?.data?.error || 'Erreur chargement des trajets'
        throw err
      } finally {
        this.loading = false
      }
    },

    async fetchTripById(id) {
      this.loading = true
      this.error = null
      try {
        const response = await apiClient.get(`/trips/${id}`)
        this.currentTrip = response.data
        return this.currentTrip
      } catch (err) {
        this.error = err.response?.data?.error || 'Départ non trouvé'
        throw err
      } finally {
        this.loading = false
      }
    },

    async fetchCities() {
      try {
        const response = await apiClient.get('/trips/cities')
        this.cities = response.data.cities
        return this.cities
      } catch (err) {
        // On ne journalise que le statut : l'erreur Axios contient le header
        // Authorization, donc le JWT.
        console.error('Error fetching cities', err.response?.status ?? 'erreur réseau')
      }
    },

    async createTrip(tripData) {
      this.loading = true
      this.error = null
      try {
        const response = await apiClient.post('/trips', { trip: tripData, vehicle_id: tripData.vehicle_id })
        this.trips.unshift(response.data)
        return response.data
      } catch (err) {
        this.error = err.response?.data?.error || 'Erreur lors de la programmation du départ'
        throw err
      } finally {
        this.loading = false
      }
    },

    async changerStatut(id, status) {
      const response = await apiClient.patch(`/trips/${id}`, { trip: { status } })
      if (this.manifest?.trip?.id === id) this.manifest.trip = response.data
      return response.data
    },

    async cancelTrip(id) {
      try {
        const response = await apiClient.delete(`/trips/${id}`)
        const index = this.trips.findIndex((t) => t.id === id)
        if (index !== -1) {
          this.trips[index].status = 'cancelled'
        }
        return response.data
      } catch (err) {
        throw err
      }
    },

    async fetchManifest(tripId) {
      this.loading = true
      this.error = null
      try {
        const response = await apiClient.get(`/trips/${tripId}/manifest`)
        this.manifest = response.data
        return this.manifest
      } catch (err) {
        this.error = err.response?.data?.error || 'Erreur chargement du manifeste'
        throw err
      } finally {
        this.loading = false
      }
    },
  },
})
