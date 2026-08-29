<template>
  <ion-page>
    <ion-content>
      <div class="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div class="flex items-center gap-3 mb-6">
          <router-link to="/manager/dashboard" class="p-2 rounded-xl bg-white border border-slate-200 text-slate-700 hover:bg-slate-50 transition">
            ← Retour au Dashboard
          </router-link>
          <div>
            <h1 class="text-2xl font-black text-slate-900 tracking-tight">Programmer un nouveau départ</h1>
            <p class="text-xs text-slate-500">Affectez un véhicule de la flotte à une ligne et définissez le tarif</p>
          </div>
        </div>

        <div class="bg-white rounded-3xl border border-slate-200 p-6 sm:p-8 shadow-md space-y-6">
          <form @submit.prevent="submitSchedule" class="space-y-4">
            <!-- Vehicle Selection -->
            <div>
              <label class="block text-xs font-bold text-slate-700 mb-1">Sélectionner le véhicule *</label>
              <select
                v-model="form.vehicle_id"
                required
                class="w-full px-4 py-2.5 rounded-xl border border-slate-300 text-sm font-medium focus:ring-2 focus:ring-indigo-500 focus:outline-none bg-white"
              >
                <option value="" disabled>-- Choisir un véhicule --</option>
                <option v-for="v in vehiclesStore.vehicles" :key="v.id" :value="v.id">
                  {{ v.brand }} {{ v.model }} ({{ v.registration_number }}) • {{ v.total_seats }} places • Proprio: {{ v.owner?.name }}
                </option>
              </select>
            </div>

            <!-- Route Selection -->
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div>
                <label class="block text-xs font-bold text-slate-700 mb-1">Ville de départ *</label>
                <input
                  v-model="form.departure_city"
                  required
                  placeholder="ex: Antananarivo"
                  class="w-full px-4 py-2.5 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-indigo-500 focus:outline-none"
                />
              </div>

              <div>
                <label class="block text-xs font-bold text-slate-700 mb-1">Ville d'arrivée (Destination) *</label>
                <input
                  v-model="form.arrival_city"
                  required
                  placeholder="ex: Toamasina"
                  class="w-full px-4 py-2.5 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-indigo-500 focus:outline-none"
                />
              </div>
            </div>

            <!-- Departure Date & Time -->
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div>
                <label class="block text-xs font-bold text-slate-700 mb-1">Date & Heure de départ *</label>
                <input
                  v-model="form.departure_time"
                  type="datetime-local"
                  required
                  class="w-full px-4 py-2.5 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-indigo-500 focus:outline-none"
                />
              </div>

              <div>
                <label class="block text-xs font-bold text-slate-700 mb-1">Tarif par place (Ar) *</label>
                <input
                  v-model.number="form.price_per_seat"
                  type="number"
                  step="1000"
                  required
                  placeholder="ex: 45000"
                  class="w-full px-4 py-2.5 rounded-xl border border-slate-300 text-sm font-bold focus:ring-2 focus:ring-indigo-500 focus:outline-none"
                />
              </div>
            </div>

            <!-- Advance 30% calculation preview -->
            <div v-if="form.price_per_seat" class="p-4 bg-indigo-50 border border-indigo-200 rounded-2xl flex items-center justify-between text-xs">
              <div>
                <span class="font-bold text-indigo-900 block">Règle d'acompte (30%) :</span>
                <span class="text-indigo-700">Acompte demandé en ligne : {{ Math.round(form.price_per_seat * 0.30).toLocaleString('fr-FR') }} Ar</span>
              </div>
              <div class="text-right">
                <span class="font-bold text-slate-700 block">Solde dû au départ :</span>
                <span class="font-bold text-slate-900">{{ Math.round(form.price_per_seat * 0.70).toLocaleString('fr-FR') }} Ar</span>
              </div>
            </div>

            <!-- Notes / Quai -->
            <div>
              <label class="block text-xs font-bold text-slate-700 mb-1">Emplacement / Quai d'embarquement</label>
              <input
                v-model="form.notes"
                placeholder="ex: Gare Routière Maki Andohatapenaka - Quai 3"
                class="w-full px-4 py-2.5 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-indigo-500 focus:outline-none"
              />
            </div>

            <button
              type="submit"
              :disabled="tripsStore.loading"
              class="w-full py-3.5 rounded-xl bg-indigo-600 hover:bg-indigo-700 text-white font-bold text-sm shadow-md transition disabled:opacity-50"
            >
              {{ tripsStore.loading ? 'Enregistrement...' : 'Valider et publier le départ' }}
            </button>
          </form>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { IonPage, IonContent } from '@ionic/vue'
import { reactive, onMounted } from 'vue'
import { useVehiclesStore } from '../../stores/vehicles'
import { useTripsStore } from '../../stores/trips'
import { useRouter } from 'vue-router'

const vehiclesStore = useVehiclesStore()
const tripsStore = useTripsStore()
const router = useRouter()

const form = reactive({
  vehicle_id: '',
  departure_city: 'Antananarivo',
  arrival_city: '',
  departure_time: '',
  price_per_seat: 45000,
  notes: 'Gare Routière Maki Andohatapenaka',
})

onMounted(async () => {
  await vehiclesStore.fetchVehicles()
})

async function submitSchedule() {
  try {
    await tripsStore.createTrip(form)
    router.push('/manager/trip-board')
  } catch (err) {
    alert(err.response?.data?.error || 'Erreur lors de la création du départ')
  }
}
</script>
