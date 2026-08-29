<template>
  <ion-page>
    <ion-content>
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-6">
        <!-- Header -->
        <div class="flex items-center justify-between">
          <div class="flex items-center gap-3">
            <router-link to="/manager/trip-board" class="p-2 rounded-xl bg-white border border-slate-200 text-slate-700 hover:bg-slate-50 transition">
              ← Départs
            </router-link>
            <div>
              <h1 class="text-2xl font-black text-slate-900 tracking-tight">Manifeste d'Embarquement & Guichet</h1>
              <p class="text-xs text-slate-500">Encaissez le solde de 70% et pointez les passagers et colis</p>
            </div>
          </div>
        </div>

        <!-- Loading -->
        <div v-if="tripsStore.loading" class="text-center py-12">
          <div class="inline-block w-8 h-8 border-4 border-indigo-500 border-t-transparent rounded-full animate-spin"></div>
        </div>

        <div v-else-if="manifest" class="space-y-6">
          <!-- Trip Header Info & Financial Counters -->
          <div class="bg-white rounded-3xl border border-slate-200 p-6 shadow-xs space-y-4">
            <div class="flex flex-wrap items-center justify-between gap-4 border-b border-slate-100 pb-4">
              <div>
                <span class="text-xs font-mono font-bold bg-slate-900 text-white px-2.5 py-1 rounded-lg">
                  {{ manifest.trip?.vehicle?.registration_number }}
                </span>
                <h2 class="text-2xl font-black text-slate-900 mt-2">
                  {{ manifest.trip?.departure_city }} ➔ {{ manifest.trip?.arrival_city }}
                </h2>
                <p class="text-xs text-slate-500">
                  🕒 {{ formatDateTime(manifest.trip?.departure_time) }} • Véhicule : {{ manifest.trip?.vehicle?.brand }} {{ manifest.trip?.vehicle?.model }} ({{ manifest.trip?.vehicle?.owner_name }})
                </p>
              </div>

              <div class="flex items-center gap-2">
                <span class="text-xs font-bold px-3 py-1 bg-indigo-50 text-indigo-700 rounded-full border border-indigo-200">
                  {{ manifest.summary?.boarded_count }} / {{ manifest.summary?.reserved_seats }} passagers à bord
                </span>
              </div>
            </div>

            <!-- Live Financial Summary Metrics -->
            <div class="grid grid-cols-1 sm:grid-cols-3 gap-4 text-xs">
              <div class="bg-slate-50 p-4 rounded-2xl">
                <span class="text-slate-400 font-semibold block mb-0.5">Recettes Totales du Trajet</span>
                <p class="text-xl font-black text-slate-900">
                  {{ Math.round(manifest.summary?.total_revenue_expected).toLocaleString('fr-FR') }} Ar
                </p>
              </div>

              <div class="bg-emerald-50 p-4 rounded-2xl border border-emerald-100">
                <span class="text-emerald-700 font-semibold block mb-0.5">Acomptes (30%) Déjà Encaissés</span>
                <p class="text-xl font-black text-emerald-700">
                  {{ Math.round(manifest.summary?.total_collected).toLocaleString('fr-FR') }} Ar
                </p>
              </div>

              <div class="bg-amber-50 p-4 rounded-2xl border border-amber-100">
                <span class="text-amber-800 font-semibold block mb-0.5">Soldes (70%) à Encaisser au Quai</span>
                <p class="text-xl font-black text-amber-900">
                  {{ Math.round(manifest.summary?.total_remaining_to_collect).toLocaleString('fr-FR') }} Ar
                </p>
              </div>
            </div>
          </div>

          <!-- Passengers Table with Checkin & 70% balance collection -->
          <div class="bg-white rounded-3xl border border-slate-200 p-6 shadow-xs space-y-4">
            <div class="flex items-center justify-between">
              <h3 class="text-lg font-black text-slate-900 flex items-center gap-2">
                <span>👥</span> Liste des Passagers ({{ manifest.passengers?.length || 0 }})
              </h3>
            </div>

            <div v-if="manifest.passengers?.length === 0" class="text-center py-8 text-xs text-slate-400">
              Aucun passager réservé sur ce voyage pour l'instant.
            </div>

            <div v-else class="border border-slate-200 rounded-2xl overflow-x-auto">
              <table class="w-full text-xs text-left min-w-[650px]">
                <thead class="bg-slate-100 text-slate-700 uppercase font-bold text-[10px]">
                  <tr>
                    <th class="p-3">Siège</th>
                    <th class="p-3">Code Billet</th>
                    <th class="p-3">Passager & Contact</th>
                    <th class="p-3">CIN</th>
                    <th class="p-3">Acompte 30%</th>
                    <th class="p-3">Solde 70% dû</th>
                    <th class="p-3 text-right">Action Guichet</th>
                  </tr>
                </thead>
                <tbody class="divide-y divide-slate-100">
                  <tr
                    v-for="p in manifest.passengers"
                    :key="p.reservation_id"
                    :class="['hover:bg-slate-50/50 transition', p.status === 'boarded' ? 'bg-emerald-50/40' : '']"
                  >
                    <td class="p-3">
                      <span class="font-black text-sm text-blue-600 bg-blue-50 px-2 py-0.5 rounded-lg border border-blue-200">
                        N° {{ p.seat_number }}
                      </span>
                    </td>
                    <td class="p-3 font-mono font-bold text-slate-700">{{ p.booking_code }}</td>
                    <td class="p-3">
                      <p class="font-bold text-slate-900">{{ p.passenger_name }}</p>
                      <p class="text-slate-500 text-[11px]">📞 {{ p.passenger_phone }}</p>
                    </td>
                    <td class="p-3 font-mono text-slate-600">{{ p.passenger_cin || '—' }}</td>
                    <td class="p-3">
                      <span class="text-emerald-700 font-bold bg-emerald-50 px-2 py-0.5 rounded-md border border-emerald-200">
                        {{ Math.round(p.deposit_amount).toLocaleString('fr-FR') }} Ar ✓
                      </span>
                    </td>
                    <td class="p-3">
                      <span v-if="p.status === 'boarded'" class="text-slate-400 font-medium">
                        Soldé ({{ Math.round(p.remaining_amount).toLocaleString('fr-FR') }} Ar)
                      </span>
                      <span v-else class="text-amber-900 font-black bg-amber-50 px-2 py-0.5 rounded-md border border-amber-200">
                        {{ Math.round(p.remaining_amount).toLocaleString('fr-FR') }} Ar
                      </span>
                    </td>
                    <td class="p-3 text-right">
                      <div v-if="p.status === 'boarded'" class="inline-flex items-center gap-1 text-emerald-700 font-bold px-3 py-1 bg-emerald-100 rounded-xl">
                        <span>✓</span> Embarqué
                      </div>

                      <button
                        v-else
                        @click="collectRemaining(p.reservation_id)"
                        class="px-3.5 py-1.5 bg-gradient-to-r from-emerald-500 to-teal-600 hover:from-emerald-600 hover:to-teal-700 text-white font-bold rounded-xl text-xs shadow-sm transition transform active:scale-95 flex items-center gap-1 inline-flex"
                      >
                        <span>💰</span> Encaisser 70% & Embarquer
                      </button>
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>

          <!-- Loaded Parcels on this trip -->
          <div class="bg-white rounded-3xl border border-slate-200 p-6 shadow-xs space-y-4">
            <h3 class="text-lg font-black text-slate-900 flex items-center gap-2">
              <span>📦</span> Colis & Fret Chargés sur ce Voyage ({{ manifest.parcels?.length || 0 }})
            </h3>

            <div v-if="manifest.parcels?.length === 0" class="text-center py-6 text-xs text-slate-400">
              Aucun colis assigné à ce voyage.
            </div>

            <div v-else class="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-4">
              <div
                v-for="parcel in manifest.parcels"
                :key="parcel.parcel_id"
                class="p-4 bg-slate-50 rounded-2xl border border-slate-200 text-xs space-y-2"
              >
                <div class="flex justify-between items-center">
                  <span class="font-mono font-bold text-slate-800">{{ parcel.tracking_number }}</span>
                  <span class="font-bold text-amber-800 bg-amber-100 px-2 py-0.5 rounded-md text-[10px] uppercase">
                    {{ parcel.status }}
                  </span>
                </div>
                <p class="font-bold text-slate-900">{{ parcel.sender_name }} ➔ {{ parcel.receiver_name }}</p>
                <p class="text-slate-500">Destinataire : 📞 {{ parcel.receiver_phone }}</p>
                <div class="flex justify-between pt-1 border-t border-slate-200 text-slate-700 font-bold">
                  <span>{{ parcel.weight_kg }} kg</span>
                  <span>{{ Math.round(parcel.price).toLocaleString('fr-FR') }} Ar</span>
                </div>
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
import { computed, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { useTripsStore } from '../../stores/trips'
import { useBookingsStore } from '../../stores/bookings'

const route = useRoute()
const tripsStore = useTripsStore()
const bookingsStore = useBookingsStore()

onMounted(async () => {
  await loadManifest()
})

async function loadManifest() {
  await tripsStore.fetchManifest(route.params.id)
}

const manifest = computed(() => tripsStore.manifest)

async function collectRemaining(reservationId) {
  try {
    await bookingsStore.collectRemainingAtDesk(reservationId, 'cash')
    await loadManifest()
  } catch (err) {
    alert(err.response?.data?.error || "Erreur lors de l'encaissement")
  }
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
