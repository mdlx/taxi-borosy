<template>
  <ion-page>
    <ion-content>
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-6">
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div>
            <h1 class="text-2xl font-black text-slate-900 tracking-tight">Tableau des Départs & Guichet d'Embarquement</h1>
            <p class="text-xs text-slate-500">Pointez les passagers, encaissez le solde de 70% et gérez le chargement</p>
          </div>

          <router-link
            to="/manager/schedule"
            class="px-4 py-2 bg-indigo-600 hover:bg-indigo-700 text-white font-bold rounded-xl text-xs shadow transition flex items-center gap-1.5 self-start"
          >
            <span>➕</span> Programmer un départ
          </router-link>
        </div>

        <!-- Trips List -->
        <div class="space-y-4">
          <div
            v-for="t in tripsStore.trips"
            :key="t.id"
            class="bg-white rounded-3xl border border-slate-200 p-6 shadow-xs hover:shadow-md transition flex flex-col md:flex-row md:items-center justify-between gap-6"
          >
            <div class="space-y-2 flex-1">
              <div class="flex items-center gap-2">
                <span class="text-xs font-mono font-bold bg-slate-900 text-white px-2.5 py-0.5 rounded-lg">
                  {{ t.vehicle?.registration_number }}
                </span>
                <span class="text-xs font-bold text-slate-700">{{ t.vehicle?.brand }} {{ t.vehicle?.model }}</span>
                <span
                  :class="[
                    'text-[10px] font-bold uppercase tracking-wider px-2 py-0.5 rounded-md',
                    t.status === 'boarding' ? 'bg-amber-100 text-amber-800 animate-pulse' :
                    (t.status === 'scheduled' ? 'bg-emerald-100 text-emerald-800' : 'bg-slate-100 text-slate-700')
                  ]"
                >
                  {{ t.status === 'boarding' ? 'Embarquement' : (t.status === 'scheduled' ? 'Programmé' : t.status) }}
                </span>
              </div>

              <h3 class="text-xl font-black text-slate-900">{{ t.departure_city }} ➔ {{ t.arrival_city }}</h3>
              <p class="text-xs text-slate-500">🕒 Départ : {{ formatDateTime(t.departure_time) }} • Billet : {{ Math.round(t.price_per_seat).toLocaleString('fr-FR') }} Ar</p>
              <p v-if="t.notes" class="text-xs text-slate-400">📍 {{ t.notes }}</p>
            </div>

            <div class="flex items-center gap-3">
              <router-link
                :to="`/manager/manifest/${t.id}`"
                class="px-5 py-2.5 bg-indigo-600 hover:bg-indigo-700 text-white rounded-xl text-xs font-black transition flex items-center gap-1.5 shadow-sm"
              >
                <span>📋</span> Ouvrir le Manifeste & Guichet
              </router-link>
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
import { useTripsStore } from '../../stores/trips'

const tripsStore = useTripsStore()

onMounted(async () => {
  await tripsStore.fetchTrips()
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
