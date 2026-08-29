<template>
  <ion-page>
    <ion-content>
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-6">
        <!-- Header -->
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div>
            <h1 class="text-2xl font-black text-slate-900 tracking-tight">Ma Flotte de Véhicules</h1>
            <p class="text-xs text-slate-500">Gérez vos véhicules, leurs caractéristiques et leur plan de disposition des places</p>
          </div>

          <button
            @click="showAddModal = true"
            class="px-5 py-2.5 bg-amber-500 hover:bg-amber-600 text-white font-bold rounded-xl text-xs shadow transition flex items-center gap-1.5 self-start"
          >
            <span>➕</span> Ajouter un véhicule
          </button>
        </div>

        <!-- Loading -->
        <div v-if="vehiclesStore.loading" class="text-center py-12">
          <div class="inline-block w-8 h-8 border-4 border-amber-500 border-t-transparent rounded-full animate-spin"></div>
        </div>

        <!-- Vehicles List -->
        <div v-else class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          <div
            v-for="v in vehiclesStore.vehicles"
            :key="v.id"
            class="bg-white rounded-3xl border border-slate-200 p-6 shadow-xs hover:shadow-md transition space-y-4 flex flex-col justify-between"
          >
            <div>
              <div class="flex items-center justify-between">
                <span class="text-xs font-mono font-bold bg-slate-900 text-white px-2.5 py-1 rounded-lg">
                  {{ v.registration_number }}
                </span>
                <span
                  :class="[
                    'text-[10px] font-bold uppercase tracking-wider px-2 py-0.5 rounded-full',
                    v.status === 'active' ? 'bg-emerald-100 text-emerald-800' : 'bg-slate-100 text-slate-600'
                  ]"
                >
                  {{ v.status === 'active' ? 'En service' : 'Maintenance' }}
                </span>
              </div>

              <h3 class="text-lg font-black text-slate-900 mt-2">{{ v.brand }} {{ v.model }}</h3>
              <p class="text-xs text-slate-500 font-medium">Type : {{ getVehicleTypeLabel(v.vehicle_type) }}</p>

              <div class="mt-4 p-3 bg-slate-50 rounded-2xl flex items-center justify-between text-xs">
                <span class="text-slate-600 font-medium">Nombre de places :</span>
                <span class="font-black text-slate-900 bg-white px-2 py-0.5 rounded-md border border-slate-200 shadow-2xs">
                  {{ v.total_seats }} sièges
                </span>
              </div>

              <p v-if="v.notes" class="text-xs text-slate-500 italic mt-3 bg-amber-50/50 p-2 rounded-xl">
                📝 {{ v.notes }}
              </p>
            </div>

            <div class="pt-3 border-t border-slate-100 flex items-center justify-between gap-2">
              <button
                @click="previewLayout(v)"
                class="px-3 py-1.5 bg-slate-100 hover:bg-slate-200 text-slate-800 rounded-xl text-xs font-bold transition flex items-center gap-1"
              >
                <span>🗺️</span> Voir le plan
              </button>
              <button
                @click="deleteVehicle(v.id)"
                class="text-xs font-semibold text-rose-500 hover:text-rose-700 px-2 py-1"
              >
                Supprimer
              </button>
            </div>
          </div>
        </div>

        <!-- Modal: Add Vehicle -->
        <div v-if="showAddModal" class="fixed inset-0 z-50 bg-slate-900/60 backdrop-blur-xs flex items-center justify-center p-4">
          <div class="bg-white rounded-3xl max-w-lg w-full p-6 shadow-2xl space-y-4 max-h-[90vh] overflow-y-auto">
            <div class="flex items-center justify-between pb-3 border-b border-slate-100">
              <h3 class="text-lg font-black text-slate-900">Ajouter un nouveau véhicule</h3>
              <button @click="showAddModal = false" class="text-slate-400 hover:text-slate-600 text-lg">✕</button>
            </div>

            <form @submit.prevent="submitAddVehicle" class="space-y-3.5">
              <div class="grid grid-cols-2 gap-3">
                <div>
                  <label class="block text-xs font-bold text-slate-700 mb-1">Marque *</label>
                  <input v-model="newVehicle.brand" required placeholder="ex: Mercedes-Benz" class="w-full px-3.5 py-2 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-amber-500 focus:outline-none" />
                </div>
                <div>
                  <label class="block text-xs font-bold text-slate-700 mb-1">Modèle *</label>
                  <input v-model="newVehicle.model" required placeholder="ex: Sprinter 313 CDI" class="w-full px-3.5 py-2 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-amber-500 focus:outline-none" />
                </div>
              </div>

              <div>
                <label class="block text-xs font-bold text-slate-700 mb-1">Numéro d'immatriculation *</label>
                <input v-model="newVehicle.registration_number" required placeholder="ex: 1234 TAB" class="w-full px-3.5 py-2 rounded-xl border border-slate-300 text-sm font-mono uppercase focus:ring-2 focus:ring-amber-500 focus:outline-none" />
              </div>

              <div>
                <label class="block text-xs font-bold text-slate-700 mb-1">Configuration & Capacité *</label>
                <select
                  v-model="newVehicle.vehicle_type"
                  @change="onTypeChange"
                  class="w-full px-3.5 py-2 rounded-xl border border-slate-300 text-sm font-medium focus:ring-2 focus:ring-amber-500 focus:outline-none bg-white"
                >
                  <option value="sprinter_19">Mercedes Sprinter (19 places standard)</option>
                  <option value="minibus_16">Minibus HiAce (16 places)</option>
                  <option value="suv_7">4x4 Tout-terrain (7 places)</option>
                </select>
              </div>

              <div>
                <label class="block text-xs font-bold text-slate-700 mb-1">Remarques / Équipements</label>
                <textarea v-model="newVehicle.notes" rows="2" placeholder="ex: Véhicule climatisé, galerie bagages" class="w-full px-3.5 py-2 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-amber-500 focus:outline-none"></textarea>
              </div>

              <div class="pt-2 flex justify-end gap-2">
                <button type="button" @click="showAddModal = false" class="px-4 py-2 bg-slate-100 text-slate-700 rounded-xl text-xs font-bold">Annuler</button>
                <button type="submit" class="px-5 py-2 bg-amber-500 hover:bg-amber-600 text-white rounded-xl text-xs font-bold shadow">Enregistrer le véhicule</button>
              </div>
            </form>
          </div>
        </div>

        <!-- Modal: Preview Seat Map -->
        <div v-if="previewingVehicle" class="fixed inset-0 z-50 bg-slate-900/60 backdrop-blur-xs flex items-center justify-center p-4">
          <div class="bg-white rounded-3xl max-w-lg w-full p-6 shadow-2xl space-y-4 max-h-[90vh] overflow-y-auto">
            <div class="flex items-center justify-between pb-3 border-b border-slate-100">
              <div>
                <h3 class="text-base font-black text-slate-900">Plan de cabine : {{ previewingVehicle.brand }} {{ previewingVehicle.model }}</h3>
                <p class="text-xs text-slate-400 font-mono">{{ previewingVehicle.registration_number }} • {{ previewingVehicle.total_seats }} places</p>
              </div>
              <button @click="previewingVehicle = null" class="text-slate-400 hover:text-slate-600 text-lg">✕</button>
            </div>

            <SeatMap :layout="previewingVehicle.seat_layout" :readOnly="true" />
          </div>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { IonPage, IonContent } from '@ionic/vue'
import { ref, reactive, onMounted } from 'vue'
import { useVehiclesStore } from '../../stores/vehicles'
import SeatMap from '../../components/SeatMap.vue'

const vehiclesStore = useVehiclesStore()
const showAddModal = ref(false)
const previewingVehicle = ref(null)

const newVehicle = reactive({
  brand: '',
  model: '',
  registration_number: '',
  vehicle_type: 'sprinter_19',
  total_seats: 19,
  notes: '',
})

onMounted(async () => {
  await vehiclesStore.fetchVehicles()
})

function onTypeChange() {
  if (newVehicle.vehicle_type === 'sprinter_19') newVehicle.total_seats = 19
  if (newVehicle.vehicle_type === 'minibus_16') newVehicle.total_seats = 16
  if (newVehicle.vehicle_type === 'suv_7') newVehicle.total_seats = 7
}

async function submitAddVehicle() {
  try {
    await vehiclesStore.createVehicle(newVehicle)
    showAddModal.value = false
    newVehicle.brand = ''
    newVehicle.model = ''
    newVehicle.registration_number = ''
    newVehicle.notes = ''
  } catch (err) {
    alert(err.response?.data?.error || "Erreur lors de l'ajout")
  }
}

async function deleteVehicle(id) {
  if (confirm('Êtes-vous sûr de vouloir retirer ce véhicule ?')) {
    await vehiclesStore.deleteVehicle(id)
  }
}

function previewLayout(vehicle) {
  previewingVehicle.value = vehicle
}

function getVehicleTypeLabel(t) {
  if (t === 'sprinter_19') return 'Mercedes Sprinter (19 places)'
  if (t === 'minibus_16') return 'Minibus HiAce (16 places)'
  if (t === 'suv_7') return '4x4 Tout-terrain (7 places)'
  return 'Standard'
}
</script>
