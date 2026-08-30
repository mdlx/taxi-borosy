import { defineStore } from 'pinia'
import apiClient from '../services/api'

export const useBookingsStore = defineStore('bookings', {
  state: () => ({
    myBookings: [],
    selectedSeat: null,
    currentBooking: null,
    loading: false,
    error: null,
  }),

  actions: {
    selectSeat(seatNumber) {
      this.selectedSeat = seatNumber
    },

    clearSelectedSeat() {
      this.selectedSeat = null
    },

    async createBooking(tripId, bookingData) {
      this.loading = true
      this.error = null
      try {
        const response = await apiClient.post(`/trips/${tripId}/reservations`, {
          // Un groupe qui voyage ensemble réserve ses places en un seul appel :
          // l'API les crée dans une transaction, tout ou rien.
          seat_numbers: bookingData.seatNumbers,
          reservation: {
            seat_number: bookingData.seatNumber,
            passenger_name: bookingData.passengerName,
            passenger_phone: bookingData.passengerPhone,
            passenger_cin: bookingData.passengerCin,
          },
          pay_now: bookingData.payNow ?? true,
          payment_method: bookingData.paymentMethod || 'mvola',
          transaction_ref: bookingData.transactionRef
        })
        this.currentBooking = response.data.reservation
        // L'API renvoie l'ensemble du groupe : on les ajoute toutes, pas
        // seulement la première.
        const creees = response.data.reservations || [response.data.reservation]
        this.myBookings.unshift(...creees)
        return response.data
      } catch (err) {
        this.error = err.response?.data?.error || 'Erreur lors de la réservation'
        throw err
      } finally {
        this.loading = false
      }
    },

    async fetchMyBookings(phone = null) {
      this.loading = true
      this.error = null
      try {
        const response = await apiClient.get('/reservations/my_bookings', { params: { phone } })
        this.myBookings = response.data
        return this.myBookings
      } catch (err) {
        this.error = err.response?.data?.error || 'Erreur chargement des réservations'
        throw err
      } finally {
        this.loading = false
      }
    },

    async payDeposit(reservationId, paymentMethod = 'mvola') {
      this.loading = true
      try {
        const response = await apiClient.post(`/reservations/${reservationId}/pay_deposit`, { payment_method: paymentMethod })
        const index = this.myBookings.findIndex(b => b.id === reservationId)
        if (index !== -1) {
          this.myBookings[index] = response.data.reservation
        }
        return response.data
      } catch (err) {
        throw err
      } finally {
        this.loading = false
      }
    },

    async cancelBooking(reservationId) {
      try {
        const response = await apiClient.post(`/reservations/${reservationId}/cancel`)
        const index = this.myBookings.findIndex(b => b.id === reservationId)
        if (index !== -1) {
          this.myBookings[index].status = 'cancelled'
        }
        return response.data
      } catch (err) {
        throw err
      }
    },

    // Le guichet identifie un billet par son code, scanné ou saisi.
    async verifyBooking(code) {
      const response = await apiClient.get('/checkin/verify_booking', {
        params: { code },
      })
      return response.data.reservation
    },

    async collectRemainingAtDesk(reservationId, paymentMethod = 'cash') {
      this.loading = true
      try {
        const response = await apiClient.post('/checkin/collect_remaining', {
          reservation_id: reservationId,
          payment_method: paymentMethod
        })
        return response.data
      } catch (err) {
        throw err
      } finally {
        this.loading = false
      }
    }
  }
})
