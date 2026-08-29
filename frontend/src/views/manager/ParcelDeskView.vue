<template>
  <ion-page>
    <ion-content>
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-6">
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div>
            <h1 class="text-2xl font-black text-slate-900 tracking-tight">Guichet Colis & Fret</h1>
            <p class="text-xs text-slate-500">Enregistrez de nouveaux colis, assignez-les aux véhicules et suivez les livraisons</p>
          </div>

          <button
            @click="showAddModal = true"
            class="px-5 py-2.5 bg-indigo-600 hover:bg-indigo-700 text-white font-bold rounded-xl text-xs shadow transition flex items-center gap-1.5 self-start"
          >
            <span>📦➕</span> Enregistrer un colis
          </button>
        </div>

        <!-- Loading -->
        <div v-if="parcelsStore.loading" class="text-center py-12">
          <div class="inline-block w-8 h-8 border-4 border-indigo-500 border-t-transparent rounded-full animate-spin"></div>
        </div>

        <!-- Parcels Table -->
        <div v-else class="bg-white rounded-3xl border border-slate-200 p-6 shadow-xs space-y-4">
          <div class="border border-slate-200 rounded-2xl overflow-x-auto">
            <table class="w-full text-xs text-left min-w-[700px]">
              <thead class="bg-slate-100 text-slate-700 uppercase font-bold text-[10px]">
                <tr>
                  <th class="p-3">Numéro Suivi</th>
                  <th class="p-3">Itinéraire</th>
                  <th class="p-3">Expéditeur</th>
                  <th class="p-3">Destinataire</th>
                  <th class="p-3">Poids & Tarif</th>
                  <th class="p-3">Statut actuel</th>
                  <th class="p-3 text-right">Changer Statut</th>
                </tr>
              </thead>
              <tbody class="divide-y divide-slate-100">
                <tr v-for="p in parcelsStore.parcels" :key="p.id" class="hover:bg-slate-50/50">
                  <td class="p-3 font-mono font-bold text-slate-900">{{ p.tracking_number }}</td>
                  <td class="p-3 font-bold text-slate-800">{{ p.origin_city }} ➔ {{ p.destination_city }}</td>
                  <td class="p-3">
                    <p class="font-bold text-slate-900">{{ p.sender_name }}</p>
                    <p class="text-slate-500 text-[10px]">📞 {{ p.sender_phone }}</p>
                  </td>
                  <td class="p-3">
                    <p class="font-bold text-slate-900">{{ p.receiver_name }}</p>
                    <p class="text-slate-500 text-[10px]">📞 {{ p.receiver_phone }}</p>
                  </td>
                  <td class="p-3">
                    <p class="font-bold text-slate-900">{{ Math.round(p.price).toLocaleString('fr-FR') }} Ar</p>
                    <p class="text-slate-500 text-[10px]">{{ p.weight_kg }} kg</p>
                  </td>
                  <td class="p-3">
                    <span
                      :class="[
                        'px-2.5 py-0.5 rounded-full text-[10px] font-bold uppercase tracking-wider',
                        getStatusClass(p.status)
                      ]"
                    >
                      {{ p.status }}
                    </span>
                  </td>
                  <td class="p-3 text-right">
                    <select
                      :value="p.status"
                      @change="updateStatus(p.id, $event.target.value)"
                      class="px-2 py-1 bg-white border border-slate-300 rounded-lg text-xs font-semibold focus:outline-none focus:ring-1 focus:ring-indigo-500"
                    >
                      <option value="registered">Enregistré</option>
                      <option value="loaded">Chargé</option>
                      <option value="in_transit">En route</option>
                      <option value="arrived">Arrivé en gare</option>
                      <option value="delivered">Remis au destinataire</option>
                    </select>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>

        <!-- Modal: Register New Parcel -->
        <div v-if="showAddModal" class="fixed inset-0 z-50 bg-slate-900/60 backdrop-blur-xs flex items-center justify-center p-4">
          <div class="bg-white rounded-3xl max-w-xl w-full p-6 shadow-2xl space-y-4 max-h-[90vh] overflow-y-auto">
            <div class="flex items-center justify-between pb-3 border-b border-slate-100">
              <h3 class="text-lg font-black text-slate-900">Enregistrer un colis au guichet</h3>
              <button @click="showAddModal = false" class="text-slate-400 hover:text-slate-600 text-lg">✕</button>
            </div>

            <form @submit.prevent="submitAddParcel" class="space-y-3.5">
              <!-- Route -->
              <div class="grid grid-cols-2 gap-3">
                <div>
                  <label class="block text-xs font-bold text-slate-700 mb-1">Ville de dépôt *</label>
                  <input v-model="form.origin_city" required placeholder="Antananarivo" class="w-full px-3 py-2 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-indigo-500 focus:outline-none" />
                </div>
                <div>
                  <label class="block text-xs font-bold text-slate-700 mb-1">Ville de destination *</label>
                  <input v-model="form.destination_city" required placeholder="Toamasina" class="w-full px-3 py-2 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-indigo-500 focus:outline-none" />
                </div>
              </div>

              <!-- Trip Assignment -->
              <div>
                <label class="block text-xs font-bold text-slate-700 mb-1">Assigner à un départ (optionnel)</label>
                <select v-model="form.trip_id" class="w-full px-3 py-2 rounded-xl border border-slate-300 text-sm bg-white focus:outline-none">
                  <option value="">-- Sans départ assigné --</option>
                  <option v-for="t in tripsStore.trips" :key="t.id" :value="t.id">
                    {{ t.departure_city }} ➔ {{ t.arrival_city }} ({{ t.vehicle?.registration_number }})
                  </option>
                </select>
              </div>

              <!-- Sender -->
              <div class="grid grid-cols-2 gap-3">
                <div>
                  <label class="block text-xs font-bold text-slate-700 mb-1">Nom expéditeur *</label>
                  <input v-model="form.sender_name" required placeholder="ex: Bao Sahondra" class="w-full px-3 py-2 rounded-xl border border-slate-300 text-sm focus:outline-none" />
                </div>
                <div>
                  <label class="block text-xs font-bold text-slate-700 mb-1">Tél. expéditeur *</label>
                  <input v-model="form.sender_phone" required placeholder="+261 34 00 000 00" class="w-full px-3 py-2 rounded-xl border border-slate-300 text-sm focus:outline-none" />
                </div>
              </div>

              <!-- Receiver -->
              <div class="grid grid-cols-2 gap-3">
                <div>
                  <label class="block text-xs font-bold text-slate-700 mb-1">Nom destinataire *</label>
                  <input v-model="form.receiver_name" required placeholder="ex: Koto Raymond" class="w-full px-3 py-2 rounded-xl border border-slate-300 text-sm focus:outline-none" />
                </div>
                <div>
                  <label class="block text-xs font-bold text-slate-700 mb-1">Tél. destinataire *</label>
                  <input v-model="form.receiver_phone" required placeholder="+261 32 00 000 00" class="w-full px-3 py-2 rounded-xl border border-slate-300 text-sm focus:outline-none" />
                </div>
              </div>

              <!-- Description, Weight, Price -->
              <div>
                <label class="block text-xs font-bold text-slate-700 mb-1">Description du colis</label>
                <input v-model="form.description" placeholder="Carton de vêtements, documents, etc." class="w-full px-3 py-2 rounded-xl border border-slate-300 text-sm focus:outline-none" />
              </div>

              <div class="grid grid-cols-2 gap-3">
                <div>
                  <label class="block text-xs font-bold text-slate-700 mb-1">Poids (kg) *</label>
                  <input v-model.number="form.weight_kg" type="number" step="0.5" required class="w-full px-3 py-2 rounded-xl border border-slate-300 text-sm focus:outline-none" />
                </div>
                <div>
                  <label class="block text-xs font-bold text-slate-700 mb-1">Frais d'envoi (Ar) *</label>
                  <input v-model.number="form.price" type="number" step="1000" required class="w-full px-3 py-2 rounded-xl border border-slate-300 text-sm font-bold focus:outline-none" />
                </div>
              </div>

              <div class="pt-2 flex justify-end gap-2">
                <button type="button" @click="showAddModal = false" class="px-4 py-2 bg-slate-100 text-slate-700 rounded-xl text-xs font-bold">Annuler</button>
                <button type="submit" class="px-5 py-2 bg-indigo-600 hover:bg-indigo-700 text-white rounded-xl text-xs font-bold shadow">Enregistrer le colis</button>
              </div>
            </form>
          </div>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { IonPage, IonContent } from '@ionic/vue'
import { ref, reactive, onMounted } from 'vue'
import { useParcelsStore } from '../../stores/parcels'
import { useTripsStore } from '../../stores/trips'

const parcelsStore = useParcelsStore()
const tripsStore = useTripsStore()
const showAddModal = ref(false)

const form = reactive({
  origin_city: 'Antananarivo',
  destination_city: '',
  trip_id: '',
  sender_name: '',
  sender_phone: '',
  receiver_name: '',
  receiver_phone: '',
  description: '',
  weight_kg: 2.0,
  price: 20000,
})

onMounted(async () => {
  await Promise.all([
    parcelsStore.fetchParcels(),
    tripsStore.fetchTrips(),
  ])
})

async function submitAddParcel() {
  try {
    await parcelsStore.registerParcel(form)
    showAddModal.value = false
    form.sender_name = ''
    form.sender_phone = ''
    form.receiver_name = ''
    form.receiver_phone = ''
    form.description = ''
  } catch (err) {
    alert(err.response?.data?.error || "Erreur lors de l'enregistrement")
  }
}

async function updateStatus(parcelId, status) {
  await parcelsStore.updateStatus(parcelId, status)
}

function getStatusClass(status) {
  switch (status) {
    case 'delivered': return 'bg-emerald-100 text-emerald-800'
    case 'in_transit': return 'bg-blue-100 text-blue-800 animate-pulse'
    case 'loaded': return 'bg-amber-100 text-amber-800'
    case 'arrived': return 'bg-indigo-100 text-indigo-800'
    default: return 'bg-slate-100 text-slate-800'
  }
}
</script>
