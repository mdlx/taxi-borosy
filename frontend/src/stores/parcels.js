import { defineStore } from 'pinia'
import apiClient from '../services/api'

export const useParcelsStore = defineStore('parcels', {
  state: () => ({
    parcels: [],
    trackedParcel: null,
    loading: false,
    error: null,
  }),

  actions: {
    async fetchParcels(filters = {}) {
      this.loading = true
      this.error = null
      try {
        const response = await apiClient.get('/parcels', { params: filters })
        this.parcels = response.data
        return this.parcels
      } catch (err) {
        this.error = err.response?.data?.error || 'Erreur chargement des colis'
        throw err
      } finally {
        this.loading = false
      }
    },

    async trackParcel(trackingNumber) {
      this.loading = true
      this.error = null
      this.trackedParcel = null
      try {
        const response = await apiClient.get(`/parcels/track/${trackingNumber}`)
        this.trackedParcel = response.data.parcel
        return this.trackedParcel
      } catch (err) {
        this.error = err.response?.data?.error || 'Numéro de suivi introuvable'
        throw err
      } finally {
        this.loading = false
      }
    },

    async registerParcel(parcelData) {
      this.loading = true
      this.error = null
      try {
        const response = await apiClient.post('/parcels', { parcel: parcelData })
        this.parcels.unshift(response.data.parcel)
        return response.data
      } catch (err) {
        this.error = err.response?.data?.error || "Erreur lors de l'enregistrement du colis"
        throw err
      } finally {
        this.loading = false
      }
    },

    async updateStatus(parcelId, status) {
      this.loading = true
      try {
        const response = await apiClient.patch(`/parcels/${parcelId}/status`, { status })
        const index = this.parcels.findIndex(p => p.id === parcelId)
        if (index !== -1) {
          this.parcels[index] = response.data.parcel
        }
        return response.data
      } catch (err) {
        throw err
      } finally {
        this.loading = false
      }
    }
  }
})
