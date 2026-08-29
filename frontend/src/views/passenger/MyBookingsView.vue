<template>
  <ion-page>
    <ion-content>
      <div class="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-6">
        <div class="flex items-center justify-between">
          <div>
            <h1 class="text-2xl font-black text-slate-900 tracking-tight">Mes Billets & Réservations</h1>
            <p class="text-xs text-slate-500">Consultez vos billets validés et le solde restant à régler à l'embarquement</p>
          </div>

          <router-link
            to="/search"
            class="px-4 py-2 bg-amber-500 hover:bg-amber-600 text-white font-bold rounded-xl text-xs shadow transition"
          >
            ➕ Nouvelle réservation
          </router-link>
        </div>

        <!-- Loading -->
        <div v-if="bookingsStore.loading" class="text-center py-12">
          <div class="inline-block w-8 h-8 border-4 border-amber-500 border-t-transparent rounded-full animate-spin"></div>
        </div>

        <!-- Empty State -->
        <div v-else-if="bookingsStore.myBookings.length === 0" class="bg-white rounded-3xl border border-slate-200 p-12 text-center space-y-4">
          <span class="text-5xl">🎟️</span>
          <h3 class="text-lg font-bold text-slate-800">Aucune réservation pour le moment</h3>
          <p class="text-xs text-slate-500 max-w-sm mx-auto">
            Recherchez un trajet et réservez votre place avec un acompte de 30%.
          </p>
          <router-link
            to="/search"
            class="inline-block px-5 py-2.5 bg-amber-500 text-white font-bold rounded-xl text-xs shadow-sm hover:bg-amber-600 transition"
          >
            Trouver un départ
          </router-link>
        </div>

        <!-- Bookings Cards -->
        <div v-else class="space-y-4">
          <div
            v-for="b in bookingsStore.myBookings"
            :key="b.id"
            class="bg-white rounded-3xl border border-slate-200 p-6 shadow-xs hover:shadow-md transition flex flex-col md:flex-row md:items-center justify-between gap-6"
          >
            <!-- Left: Ticket Information -->
            <div class="space-y-3 flex-1">
              <div class="flex items-center gap-2">
                <span class="text-xs font-mono font-bold bg-slate-100 text-slate-800 px-2.5 py-0.5 rounded-lg">
                  Code : {{ b.booking_code }}
                </span>
                <span
                  :class="[
                    'text-[10px] font-bold uppercase tracking-wider px-2 py-0.5 rounded-md',
                    b.status === 'boarded' ? 'bg-emerald-100 text-emerald-800' :
                    (b.status === 'confirmed' ? 'bg-blue-100 text-blue-800' : 'bg-slate-100 text-slate-700')
                  ]"
                >
                  {{ b.status === 'boarded' ? 'Embarqué ✓' : (b.status === 'confirmed' ? 'Billet Validé (30% payé)' : b.status) }}
                </span>
              </div>

              <div class="flex items-baseline gap-3">
                <h3 class="text-xl font-black text-slate-900">{{ b.trip?.departure_city }} ➔ {{ b.trip?.arrival_city }}</h3>
                <span class="text-sm font-bold text-blue-600 bg-blue-50 px-2 py-0.5 rounded-lg border border-blue-200">
                  Place N° {{ b.seat_number }}
                </span>
              </div>

              <div class="grid grid-cols-2 sm:grid-cols-3 gap-3 text-xs text-slate-600 pt-1">
                <div>
                  <p class="text-slate-400">Passager</p>
                  <p class="font-bold text-slate-900">{{ b.passenger_name }}</p>
                </div>
                <div>
                  <p class="text-slate-400">Départ prévu</p>
                  <p class="font-bold text-slate-900">{{ formatDateTime(b.trip?.departure_time) }}</p>
                </div>
                <div>
                  <p class="text-slate-400">Véhicule</p>
                  <p class="font-bold text-slate-900">{{ b.trip?.vehicle_brand }} ({{ b.trip?.vehicle_registration }})</p>
                </div>
              </div>
            </div>

            <!-- Right: Financial Badge & QR Simulation -->
            <div class="flex flex-col sm:flex-row items-center gap-4 border-t md:border-t-0 md:border-l border-slate-100 pt-4 md:pt-0 md:pl-6">
              <div class="text-right space-y-1 text-xs">
                <div>
                  <span class="text-slate-400">Acompte réglé (30%) : </span>
                  <span class="font-black text-emerald-600">{{ Math.round(b.deposit_amount).toLocaleString('fr-FR') }} Ar</span>
                </div>
                <div class="p-2 bg-amber-50 rounded-xl border border-amber-200 text-left">
                  <span class="text-[11px] font-bold text-amber-900 block">Reste à payer (70%) :</span>
                  <span class="text-sm font-black text-amber-900">
                    {{ Math.round(b.remaining_amount).toLocaleString('fr-FR') }} Ar
                  </span>
                  <span class="text-[9px] text-amber-700 block">Au guichet lors du départ</span>
                </div>
              </div>

              <!-- QR Code Badge -->
              <div class="flex flex-col items-center bg-slate-50 p-2.5 rounded-2xl border border-slate-200 shadow-2xs">
                <qrcode-vue :value="b.booking_code" :size="72" level="M" />
                <span class="text-[9px] font-mono text-slate-400 mt-1">Présenter au quai</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { IonPage, IonContent } from '@ionic/vue'
import { onMounted } from 'vue'
import { useBookingsStore } from '../../stores/bookings'
import { useAuthStore } from '../../stores/auth'
import QrcodeVue from 'qrcode.vue'

const bookingsStore = useBookingsStore()
const authStore = useAuthStore()

onMounted(async () => {
  await bookingsStore.fetchMyBookings()
})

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
