<template>
  <ion-page>
    <ion-content>
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <!-- Back button & Heading -->
        <div class="flex items-center gap-3 mb-6">
          <router-link to="/search" class="p-2 rounded-xl bg-white border border-slate-200 text-slate-700 hover:bg-slate-50 transition">
            ← Retour aux départs
          </router-link>
          <div>
            <h1 class="text-2xl font-black text-slate-900 tracking-tight">Choisissez votre place</h1>
            <p class="text-xs text-slate-500">Visualisez la cabine du véhicule et sélectionnez le siège de votre choix</p>
          </div>
        </div>

        <div v-if="tripsStore.loading" class="text-center py-12">
          <div class="inline-block w-8 h-8 border-4 border-amber-500 border-t-transparent rounded-full animate-spin"></div>
        </div>

        <div v-else-if="trip" class="grid grid-cols-1 lg:grid-cols-3 gap-8 items-start">
          <!-- Left 2 Cols: Interactive Seat Map -->
          <div class="lg:col-span-2 space-y-4">
            <!-- Trip summary banner -->
            <div class="bg-gradient-to-r from-slate-900 to-slate-800 text-white p-5 rounded-2xl shadow-sm flex flex-wrap items-center justify-between gap-4">
              <div>
                <span class="text-xs font-bold text-amber-400 uppercase tracking-wider">Trajet sélectionné</span>
                <h2 class="text-xl font-black">{{ trip.departure_city }} ➔ {{ trip.arrival_city }}</h2>
                <p class="text-xs text-slate-300 mt-0.5">
                  🕒 {{ formatDateTime(trip.departure_time) }} • Véhicule : {{ trip.vehicle?.brand }} {{ trip.vehicle?.model }} ({{ trip.vehicle?.registration_number }})
                </p>
              </div>
              <div class="text-right">
                <span class="text-xs text-slate-400">Prix du billet</span>
                <p class="text-2xl font-black text-amber-400">{{ Math.round(trip.price_per_seat).toLocaleString('fr-FR') }} Ar</p>
              </div>
            </div>

            <!-- Seat Map Component -->
            <SeatMap
              :layout="trip.seat_layout"
              :seatStatusMap="trip.seat_status_map"
              :selectedSeat="selectedSeat"
              @selectSeat="onSeatSelected"
            />
          </div>

          <!-- Right Col: Booking Summary & 30% Advance Notice -->
          <div class="bg-white rounded-2xl border border-slate-200 p-6 shadow-md space-y-6 sticky top-20">
            <h3 class="font-black text-slate-900 text-lg pb-3 border-b border-slate-100 flex items-center gap-2">
              <span>📋</span> Détails de votre réservation
            </h3>

            <!-- Seat Selection Info -->
            <div class="bg-slate-50 p-4 rounded-xl space-y-2">
              <div class="flex items-center justify-between text-xs">
                <span class="text-slate-500">Siège sélectionné :</span>
                <span v-if="selectedSeat" class="font-black text-sm text-blue-600 bg-blue-50 px-2.5 py-0.5 rounded-lg border border-blue-200">
                  Place N° {{ selectedSeat }}
                </span>
                <span v-else class="text-rose-500 font-bold">Aucune place choisie</span>
              </div>

              <div class="flex items-center justify-between text-xs">
                <span class="text-slate-500">Trajet :</span>
                <span class="font-bold text-slate-800">{{ trip.departure_city }} ➔ {{ trip.arrival_city }}</span>
              </div>
            </div>

            <!-- Financial Breakdown (30% Deposit Rule) -->
            <div class="space-y-3 pt-2">
              <h4 class="text-xs font-bold uppercase tracking-wider text-slate-600">Modalité de paiement :</h4>

              <div class="flex items-center justify-between text-xs text-slate-600">
                <span>Prix total du billet :</span>
                <span class="font-bold">{{ Math.round(trip.price_per_seat).toLocaleString('fr-FR') }} Ar</span>
              </div>

              <div class="p-3 bg-amber-50 border border-amber-200 rounded-xl space-y-1.5">
                <div class="flex items-center justify-between text-xs">
                  <span class="font-black text-amber-900 flex items-center gap-1">
                    <span>⚡</span> Acompte obligatoire (30%) :
                  </span>
                  <span class="text-base font-black text-amber-900">
                    {{ Math.round(depositAmount).toLocaleString('fr-FR') }} Ar
                  </span>
                </div>
                <p class="text-[10px] text-amber-700 leading-relaxed">
                  À payer maintenant en ligne (Mobile Money) pour bloquer votre place et recevoir votre billet.
                </p>
              </div>

              <div class="flex items-center justify-between text-xs text-slate-500 px-1">
                <span>Reste à payer au départ (70%) :</span>
                <span class="font-bold text-slate-700">{{ Math.round(remainingAmount).toLocaleString('fr-FR') }} Ar</span>
              </div>
            </div>

            <!-- Action CTA -->
            <button
              @click="goToCheckout"
              :disabled="!selectedSeat"
              class="w-full py-3.5 rounded-xl font-black text-sm bg-gradient-to-r from-amber-500 to-orange-500 hover:from-amber-600 hover:to-orange-600 text-white shadow-md shadow-amber-500/25 disabled:opacity-40 disabled:cursor-not-allowed transition transform active:scale-95 flex items-center justify-center gap-2"
            >
              <span>Continuer vers le paiement (30%)</span>
              <span>→</span>
            </button>

            <p class="text-[10px] text-center text-slate-400">
              Validation instantanée après règlement de l'acompte
            </p>
          </div>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { IonPage, IonContent } from '@ionic/vue'
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useTripsStore } from '../../stores/trips'
import { useBookingsStore } from '../../stores/bookings'
import SeatMap from '../../components/SeatMap.vue'

const route = useRoute()
const router = useRouter()
const tripsStore = useTripsStore()
const bookingsStore = useBookingsStore()

const selectedSeat = ref(null)

onMounted(async () => {
  const tripId = route.params.id
  await tripsStore.fetchTripById(tripId)
})

const trip = computed(() => tripsStore.currentTrip)

const depositAmount = computed(() => {
  if (!trip.value) return 0
  return trip.value.deposit_price || (trip.value.price_per_seat * 0.30)
})

const remainingAmount = computed(() => {
  if (!trip.value) return 0
  return trip.value.remaining_price || (trip.value.price_per_seat * 0.70)
})

function onSeatSelected(seatNumber) {
  selectedSeat.value = seatNumber
  bookingsStore.selectSeat(seatNumber)
}

function goToCheckout() {
  if (!selectedSeat.value) return
  router.push(`/trip/${trip.value.id}/checkout?seat=${selectedSeat.value}`)
}

function formatDateTime(dtStr) {
  if (!dtStr) return ''
  const d = new Date(dtStr)
  return d.toLocaleDateString('fr-FR', {
    weekday: 'short',
    day: 'numeric',
    month: 'short',
    hour: '2-digit',
    minute: '2-digit',
  })
}
</script>
