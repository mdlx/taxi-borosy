<template>
  <ion-page>
    <AppHeader titre="Programmer un départ" back-href="/manager/trip-board" />

    <ion-content>
      <form class="p-3.5" @submit.prevent="programmer">
        <div class="flex flex-col gap-3.5">
          <label class="block">
            <span class="lab mb-1.5">Véhicule</span>
            <select v-model="form.vehicle_id" class="champ" required>
              <option value="" disabled>Choisir un véhicule</option>
              <option v-for="v in vehiclesStore.vehicles" :key="v.id" :value="v.id">
                {{ v.brand }} {{ v.model }} · {{ v.registration_number }} · {{ v.total_seats }} places
              </option>
            </select>
          </label>

          <div class="flex gap-2.5">
            <label class="block min-w-0 flex-1">
              <span class="lab mb-1.5">Départ</span>
              <!-- Villes en liste : « Toamasina », « toamasina » et « Tamatave »
                   créaient trois lignes distinctes en saisie libre. -->
              <input v-model="form.departure_city" class="champ" list="villes" required />
            </label>
            <label class="block min-w-0 flex-1">
              <span class="lab mb-1.5">Arrivée</span>
              <input v-model="form.arrival_city" class="champ" list="villes" required />
            </label>
          </div>
          <datalist id="villes">
            <option v-for="c in tripsStore.cities" :key="c" :value="c" />
          </datalist>

          <div class="flex gap-2.5">
            <label class="block min-w-0 flex-1">
              <span class="lab mb-1.5">Date et heure</span>
              <input v-model="form.departure_time" type="datetime-local" class="champ num" required />
            </label>
            <label class="block w-24 shrink-0">
              <span class="lab mb-1.5">Quai</span>
              <input v-model="form.quai" class="champ num" placeholder="A2" />
            </label>
          </div>

          <label class="block">
            <span class="lab mb-1.5">Tarif par place (Ar)</span>
            <input
              v-model.number="form.price_per_seat"
              type="number"
              step="500"
              min="0"
              class="champ num text-base"
              required
            />
          </label>

          <!-- Aperçu vivant : le chef de gare fixait un tarif sans voir comment
               le départ apparaîtrait aux voyageurs. -->
          <div class="carte bg-encre-50 p-3">
            <span class="lab mb-2">Aperçu — vue voyageur</span>
            <div class="carte p-3">
              <div class="flex items-baseline justify-between gap-2">
                <span class="num text-lg font-semibold">{{ apercuHeure }}</span>
                <span class="num text-sm font-semibold">{{ formatPrix(form.price_per_seat) }} Ar</span>
              </div>
              <p class="mt-0.5 text-sm font-semibold">
                {{ form.departure_city || 'Départ' }} → {{ form.arrival_city || 'Arrivée' }}
              </p>
              <p class="num text-xs text-encre-500">{{ apercuVehicule }}</p>
              <SplitBar
                :paye="acompte"
                :total="form.price_per_seat || 0"
                class="mt-2.5"
                taille="fin"
                libelle-paye="Acompte ·"
                libelle-restant="À la gare ·"
              />
            </div>
            <p class="mt-2.5 text-xs text-encre-500">
              Véhicule plein :
              <b class="num text-encre-950">{{ formatPrix(recetteMax) }} Ar</b>,
              dont <span class="num">{{ formatPrix(acomptesMax) }} Ar</span> d’acomptes en ligne.
            </p>
          </div>

          <p v-if="erreur" class="erreur">{{ erreur }}</p>
        </div>
      </form>
    </ion-content>

    <ion-footer class="ion-no-border border-t border-encre-300 bg-white">
      <div class="px-3.5 py-3">
        <button
          type="button"
          class="btn-primaire btn-large"
          :disabled="tripsStore.loading"
          @click="programmer"
        >
          {{ tripsStore.loading ? 'Création…' : 'Programmer le départ' }}
        </button>
      </div>
    </ion-footer>
  </ion-page>
</template>

<script setup>
import { reactive, ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { IonPage, IonContent, IonFooter } from '@ionic/vue'
import AppHeader from '../../components/AppHeader.vue'
import SplitBar from '../../components/SplitBar.vue'
import { useVehiclesStore } from '../../stores/vehicles'
import { useTripsStore } from '../../stores/trips'

const vehiclesStore = useVehiclesStore()
const tripsStore = useTripsStore()
const router = useRouter()
const erreur = ref('')

const form = reactive({
  vehicle_id: '',
  departure_city: 'Antananarivo',
  arrival_city: '',
  departure_time: '',
  price_per_seat: 45000,
  quai: '',
})

onMounted(async () => {
  await Promise.all([vehiclesStore.fetchVehicles(), tripsStore.fetchCities()])
})

const vehiculeChoisi = computed(() =>
  vehiclesStore.vehicles.find((v) => String(v.id) === String(form.vehicle_id)),
)

const apercuHeure = computed(() => {
  if (!form.departure_time) return '--:--'
  return new Date(form.departure_time).toLocaleTimeString('fr-FR', {
    hour: '2-digit',
    minute: '2-digit',
  })
})

const apercuVehicule = computed(() => {
  const v = vehiculeChoisi.value
  if (!v) return 'Véhicule à choisir'
  return `${v.brand} ${v.model} · ${v.total_seats} places`
})

const acompte = computed(() => Math.round((form.price_per_seat || 0) * 0.3))
const recetteMax = computed(() => (form.price_per_seat || 0) * (vehiculeChoisi.value?.total_seats || 0))
const acomptesMax = computed(() => Math.round(recetteMax.value * 0.3))

async function programmer() {
  erreur.value = ''
  try {
    // Le quai vit dans `notes` côté API : on l'y écrit sous une forme
    // reconnaissable, plutôt qu'en phrase libre.
    await tripsStore.createTrip({ ...form, notes: form.quai ? `Quai ${form.quai}` : '' })
    router.push('/manager/trip-board')
  } catch (err) {
    erreur.value = err.response?.data?.error || 'La création du départ a échoué.'
  }
}

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>
