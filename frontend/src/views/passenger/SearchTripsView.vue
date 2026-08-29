<template>
  <ion-page>
    <ion-content>
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-8">
        <!-- Hero & Search Banner -->
        <div class="relative bg-gradient-to-r from-amber-500 via-orange-500 to-amber-600 rounded-3xl p-6 sm:p-10 text-white shadow-xl overflow-hidden">
          <div class="relative z-10 max-w-2xl">
            <span class="inline-block px-3 py-1 bg-white/20 backdrop-blur rounded-full text-xs font-bold uppercase tracking-wider mb-3">
              🇲🇬 Réservation Taxi-Brousse Madagascar
            </span>
            <h1 class="text-3xl sm:text-4xl font-black tracking-tight leading-tight">
              Réservez votre place en Taxi-brousse en quelques clics
            </h1>
            <p class="mt-2 text-amber-100 text-sm sm:text-base">
              Choisissez votre siège sur le plan du véhicule et validez votre réservation avec seulement <strong>30% d'acompte</strong> !
            </p>
          </div>

          <!-- Search Box Card -->
          <div class="mt-8 bg-white text-slate-900 p-4 sm:p-6 rounded-2xl shadow-2xl border border-slate-100 relative z-10">
            <div class="grid grid-cols-1 sm:grid-cols-3 gap-4">
              <div>
                <label class="block text-xs font-bold text-slate-600 mb-1">Ville de départ</label>
                <select
                  v-model="departureCity"
                  class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm font-medium focus:ring-2 focus:ring-amber-500 focus:outline-none bg-white"
                >
                  <option value="">Toutes les villes</option>
                  <option v-for="c in tripsStore.cities" :key="'dep-' + c" :value="c">{{ c }}</option>
                </select>
              </div>

              <div>
                <label class="block text-xs font-bold text-slate-600 mb-1">Ville d'arrivée</label>
                <select
                  v-model="arrivalCity"
                  class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm font-medium focus:ring-2 focus:ring-amber-500 focus:outline-none bg-white"
                >
                  <option value="">Toutes les destinations</option>
                  <option v-for="c in tripsStore.cities" :key="'arr-' + c" :value="c">{{ c }}</option>
                </select>
              </div>

              <div>
                <label class="block text-xs font-bold text-slate-600 mb-1">Date de voyage</label>
                <input
                  v-model="travelDate"
                  type="date"
                  class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm font-medium focus:ring-2 focus:ring-amber-500 focus:outline-none"
                />
              </div>
            </div>

            <div class="mt-4 flex justify-end">
              <button
                @click="searchTrips"
                class="px-6 py-2.5 rounded-xl bg-slate-900 hover:bg-slate-800 text-white font-bold text-sm shadow transition flex items-center gap-2"
              >
                <span>🔍</span> Rechercher les départs
              </button>
            </div>
          </div>
        </div>

        <!-- Available Trips Section -->
        <div>
          <div class="flex items-center justify-between mb-4">
            <div>
              <h2 class="text-xl font-black text-slate-900">Départs programmés</h2>
              <p class="text-xs text-slate-500">{{ filteredTrips.length }} départ(s) disponible(s)</p>
            </div>
          </div>

          <!-- Loading State -->
          <div v-if="tripsStore.loading" class="text-center py-12">
            <div class="inline-block w-8 h-8 border-4 border-amber-500 border-t-transparent rounded-full animate-spin"></div>
            <p class="text-xs text-slate-500 mt-2 font-semibold">Chargement des trajets...</p>
          </div>

          <!-- Empty State -->
          <div v-else-if="filteredTrips.length === 0" class="text-center py-16 bg-white rounded-3xl border border-slate-200 p-8">
            <span class="text-4xl">🚐</span>
            <h3 class="text-base font-bold text-slate-800 mt-3">Aucun départ ne correspond à votre recherche</h3>
            <p class="text-xs text-slate-500 mt-1">Modifiez vos critères ou réinitialisez les filtres.</p>
            <button
              @click="resetFilters"
              class="mt-4 px-4 py-2 bg-amber-100 text-amber-800 rounded-xl text-xs font-bold hover:bg-amber-200 transition"
            >
              Réinitialiser la recherche
            </button>
          </div>

          <!-- Trips Grid -->
          <div v-else class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            <TripCard
              v-for="trip in filteredTrips"
              :key="trip.id"
              :trip="trip"
              @selectTrip="goToSeatSelect"
            />
          </div>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { IonPage, IonContent } from '@ionic/vue'
import { ref, computed, onMounted } from 'vue'
import { useTripsStore } from '../../stores/trips'
import { useRouter } from 'vue-router'
import TripCard from '../../components/TripCard.vue'

const tripsStore = useTripsStore()
const router = useRouter()

const departureCity = ref('')
const arrivalCity = ref('')
const travelDate = ref('')

onMounted(async () => {
  await Promise.all([
    tripsStore.fetchTrips(),
    tripsStore.fetchCities(),
  ])
})

const filteredTrips = computed(() => {
  return tripsStore.trips.filter((t) => {
    if (departureCity.value && !t.departure_city.toLowerCase().includes(departureCity.value.toLowerCase())) {
      return false
    }
    if (arrivalCity.value && !t.arrival_city.toLowerCase().includes(arrivalCity.value.toLowerCase())) {
      return false
    }
    if (travelDate.value) {
      const tripDate = t.departure_time.split('T')[0]
      if (tripDate !== travelDate.value) return false
    }
    return t.status !== 'cancelled'
  })
})

function searchTrips() {
  tripsStore.fetchTrips({
    departure_city: departureCity.value,
    arrival_city: arrivalCity.value,
    date: travelDate.value,
  })
}

function resetFilters() {
  departureCity.value = ''
  arrivalCity.value = ''
  travelDate.value = ''
  tripsStore.fetchTrips()
}

function goToSeatSelect(trip) {
  router.push(`/trip/${trip.id}/seats`)
}
</script>
