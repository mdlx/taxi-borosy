import { defineStore } from 'pinia'
import apiClient from '../services/api'

export const useVehiclesStore = defineStore('vehicles', {
  state: () => ({
    vehicles: [],
    currentVehicle: null,
    loading: false,
    error: null,
  }),

  actions: {
    async fetchVehicles() {
      this.loading = true
      this.error = null
      try {
        const response = await apiClient.get('/vehicles')
        this.vehicles = response.data
        return this.vehicles
      } catch (err) {
        this.error = err.response?.data?.error || 'Erreur lors du chargement des véhicules'
        throw err
      } finally {
        this.loading = false
      }
    },

    async createVehicle(vehicleData) {
      this.loading = true
      this.error = null
      try {
        const response = await apiClient.post('/vehicles', { vehicle: vehicleData, owner_id: vehicleData.owner_id })
        this.vehicles.unshift(response.data)
        return response.data
      } catch (err) {
        this.error = err.response?.data?.error || "Erreur lors de l'ajout du véhicule"
        throw err
      } finally {
        this.loading = false
      }
    },

    async updateVehicle(id, vehicleData) {
      this.loading = true
      try {
        const response = await apiClient.patch(`/vehicles/${id}`, { vehicle: vehicleData })
        const index = this.vehicles.findIndex(v => v.id === id)
        if (index !== -1) {
          this.vehicles[index] = response.data
        }
        return response.data
      } catch (err) {
        throw err
      } finally {
        this.loading = false
      }
    },

    async deleteVehicle(id) {
      try {
        await apiClient.delete(`/vehicles/${id}`)
        this.vehicles = this.vehicles.filter(v => v.id !== id)
      } catch (err) {
        throw err
      }
    },

    async fetchLayoutTemplate(type) {
      try {
        const response = await apiClient.get('/vehicles/layout_template', { params: { type } })
        return response.data
      } catch (err) {
        // On ne journalise que le statut : l'erreur Axios contient le header
        // Authorization, donc le JWT.
        console.error('Error fetching layout template', err.response?.status ?? 'erreur réseau')
      }
    }
  }
})
