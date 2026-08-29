<template>
  <ion-page>
    <ion-content>
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-6">
        <div>
          <h1 class="text-2xl font-black text-slate-900 tracking-tight">Départs & Manifestes de mes Véhicules</h1>
          <p class="text-xs text-slate-500">Suivez les voyages programmés pour votre flotte et consultez les listes de passagers en direct</p>
        </div>

        <!-- Loading -->
        <div v-if="tripsStore.loading" class="text-center py-12">
          <div class="inline-block w-8 h-8 border-4 border-amber-500 border-t-transparent rounded-full animate-spin"></div>
        </div>

        <div v-else-if="tripsStore.trips.length === 0" class="bg-white rounded-3xl border border-slate-200 p-12 text-center">
          <span class="text-4xl">📋</span>
          <h3 class="text-base font-bold text-slate-800 mt-2">Aucun voyage programmé pour vos véhicules</h3>
          <p class="text-xs text-slate-400 mt-1">Le chef de gare/manager n'a pas encore assigné de départ à vos véhicules.</p>
        </div>

        <!-- Trips Table / Cards -->
        <div v-else class="space-y-4">
          <div
            v-for="t in tripsStore.trips"
            :key="t.id"
            class="bg-white rounded-3xl border border-slate-200 p-6 shadow-xs flex flex-col md:flex-row md:items-center justify-between gap-6"
          >
            <div class="space-y-2 flex-1">
              <div class="flex items-center gap-2">
                <span class="text-xs font-mono font-bold bg-slate-900 text-white px-2.5 py-0.5 rounded-lg">
                  {{ t.vehicle?.registration_number }}
                </span>
                <span class="text-xs font-bold text-slate-600">{{ t.vehicle?.brand }} {{ t.vehicle?.model }}</span>
              </div>

              <h3 class="text-xl font-black text-slate-900">{{ t.departure_city }} ➔ {{ t.arrival_city }}</h3>
              <p class="text-xs text-slate-500">🕒 Départ : {{ formatDateTime(t.departure_time) }}</p>

              <!-- Occupancy bar -->
              <div class="max-w-md pt-2 space-y-1">
                <div class="flex justify-between text-xs">
                  <span class="text-slate-600 font-medium">Taux de remplissage</span>
                  <span class="font-bold text-slate-900">
                    {{ t.total_seats - t.available_seats_count }} / {{ t.total_seats }} places occupées
                  </span>
                </div>
                <div class="w-full bg-slate-100 rounded-full h-2.5 overflow-hidden">
                  <div
                    class="bg-gradient-to-r from-amber-500 to-emerald-500 h-2.5 rounded-full transition-all duration-500"
                    :style="{ width: `${((t.total_seats - t.available_seats_count) / t.total_seats) * 100}%` }"
                  ></div>
                </div>
              </div>
            </div>

            <div class="flex flex-col sm:flex-row items-center gap-3">
              <button
                @click="openManifest(t.id)"
                class="w-full sm:w-auto px-5 py-2.5 bg-slate-900 hover:bg-slate-800 text-white rounded-xl text-xs font-bold transition flex items-center justify-center gap-1.5 shadow"
              >
                <span>📄</span> Consulter le Manifeste
              </button>
            </div>
          </div>
        </div>

        <!-- Manifest Modal -->
        <div v-if="manifestData" class="fixed inset-0 z-50 bg-slate-900/60 backdrop-blur-xs flex items-center justify-center p-4">
          <div class="bg-white rounded-3xl max-w-3xl w-full p-6 shadow-2xl space-y-5 max-h-[90vh] overflow-y-auto">
            <div class="flex items-center justify-between pb-3 border-b border-slate-100">
              <div>
                <h3 class="text-lg font-black text-slate-900">
                  Manifeste Passagers : {{ manifestData.trip?.departure_city }} ➔ {{ manifestData.trip?.arrival_city }}
                </h3>
                <p class="text-xs text-slate-500">
                  Véhicule {{ manifestData.trip?.vehicle?.registration_number }} • Départ {{ formatDateTime(manifestData.trip?.departure_time) }}
                </p>
              </div>
              <button @click="manifestData = null" class="text-slate-400 hover:text-slate-600 text-lg">✕</button>
            </div>

            <!-- Financial Summary for Owner -->
            <div class="grid grid-cols-3 gap-3 p-4 bg-slate-50 rounded-2xl text-xs">
              <div>
                <span class="text-slate-400 font-medium">Recettes Totales :</span>
                <p class="text-base font-black text-slate-900">{{ Math.round(manifestData.summary?.total_revenue_expected).toLocaleString('fr-FR') }} Ar</p>
              </div>
              <div>
                <span class="text-slate-400 font-medium">Acomptes (30%) Encaissés :</span>
                <p class="text-base font-black text-emerald-600">{{ Math.round(manifestData.summary?.total_collected).toLocaleString('fr-FR') }} Ar</p>
              </div>
              <div>
                <span class="text-slate-400 font-medium">Soldes (70%) au quai :</span>
                <p class="text-base font-black text-amber-600">{{ Math.round(manifestData.summary?.total_remaining_to_collect).toLocaleString('fr-FR') }} Ar</p>
              </div>
            </div>

            <!-- Passengers List Table -->
            <div class="border border-slate-200 rounded-2xl overflow-hidden">
              <table class="w-full text-xs text-left">
                <thead class="bg-slate-100 text-slate-700 uppercase font-bold text-[10px]">
                  <tr>
                    <th class="p-3">Siège</th>
                    <th class="p-3">Passager</th>
                    <th class="p-3">Téléphone</th>
                    <th class="p-3">Acompte 30%</th>
                    <th class="p-3">Solde 70%</th>
                    <th class="p-3">Statut</th>
                  </tr>
                </thead>
                <tbody class="divide-y divide-slate-100">
                  <tr v-for="p in manifestData.passengers" :key="p.reservation_id" class="hover:bg-slate-50/50">
                    <td class="p-3 font-bold text-blue-600">Place N° {{ p.seat_number }}</td>
                    <td class="p-3 font-bold text-slate-900">{{ p.passenger_name }}</td>
                    <td class="p-3 text-slate-600">{{ p.passenger_phone }}</td>
                    <td class="p-3 text-emerald-600 font-bold">{{ Math.round(p.deposit_amount).toLocaleString('fr-FR') }} Ar</td>
                    <td class="p-3 text-amber-700 font-bold">{{ Math.round(p.remaining_amount).toLocaleString('fr-FR') }} Ar</td>
                    <td class="p-3">
                      <span
                        :class="[
                          'px-2 py-0.5 rounded-full text-[10px] font-bold uppercase',
                          p.status === 'boarded' ? 'bg-emerald-100 text-emerald-800' : 'bg-blue-100 text-blue-800'
                        ]"
                      >
                        {{ p.status === 'boarded' ? 'Embarqué' : '30% payé' }}
                      </span>
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { IonPage, IonContent } from '@ionic/vue'
import { ref, onMounted } from 'vue'
import { useTripsStore } from '../../stores/trips'

const tripsStore = useTripsStore()
const manifestData = ref(null)

onMounted(async () => {
  await tripsStore.fetchTrips({ my_trips: true })
})

async function openManifest(tripId) {
  manifestData.value = await tripsStore.fetchManifest(tripId)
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
