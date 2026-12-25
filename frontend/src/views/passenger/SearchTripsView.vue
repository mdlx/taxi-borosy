<template>
  <ion-page>
    <AppHeader titre="Départs" sous-titre="Taxi-brousse interurbain · Madagascar" demo />

    <ion-content>
      <ion-refresher slot="fixed" @ion-refresh="rafraichir">
        <ion-refresher-content />
      </ion-refresher>

      <!-- Le trajet cherché tient sur une ligne repliée : l'utilisateur vient
           chercher un départ, pas relire la description du produit. -->
      <button
        type="button"
        class="flex min-h-[48px] w-full items-center gap-2 border-b border-encre-200 bg-white px-3.5 py-2.5 text-left"
        @click="filtresOuverts = true"
      >
        <ion-icon :icon="searchOutline" class="shrink-0 text-encre-500" aria-hidden="true" />
        <span class="min-w-0 flex-1 truncate text-sm font-medium">{{ resumeRecherche }}</span>
        <span class="num shrink-0 text-xs text-encre-500">{{ resumeDate }} ▾</span>
      </button>

      <div class="flex items-center justify-between border-b border-encre-200 px-3.5 py-2">
        <span class="lab">
          {{ trajetsFiltres.length }} départ{{ trajetsFiltres.length > 1 ? 's' : '' }}
        </span>
        <button
          v-if="filtresActifs"
          type="button"
          class="lien-inline text-xs font-semibold text-vetiver-600"
          @click="reinitialiser"
        >
          Tout afficher
        </button>
      </div>

      <div v-if="tripsStore.loading && !trajetsFiltres.length" class="p-6 text-center">
        <ion-spinner name="crescent" class="text-vetiver-600" />
      </div>

      <div v-else-if="trajetsFiltres.length === 0" class="px-6 py-12 text-center">
        <p class="text-sm font-semibold">Aucun départ ne correspond</p>
        <p class="mt-1 text-xs text-encre-500">Élargissez la date ou la destination.</p>
        <button type="button" class="btn-secondaire mt-4" @click="reinitialiser">
          Réinitialiser
        </button>
      </div>

      <div v-else class="liste m-2.5">
        <DepartureItem
          v-for="t in trajetsFiltres"
          :key="t.id"
          :trip="t"
          avec-date
          :surligne="t.status === 'boarding'"
          :lien="t.available_seats_count > 0 ? `/trip/${t.id}/seats` : null"
        >
          <div class="mt-1.5 flex items-center justify-between gap-2">
            <span class="num text-xs text-ocre-600">
              {{ t.available_seats_count }} place{{ t.available_seats_count > 1 ? 's' : '' }} libre{{ t.available_seats_count > 1 ? 's' : '' }}
            </span>
            <span v-if="t.available_seats_count > 0" class="text-xs font-semibold text-vetiver-600">
              Choisir ma place →
            </span>
            <span v-else class="pastille pastille-alerte">Complet</span>
          </div>
        </DepartureItem>
      </div>

      <!-- Les filtres ne méritent pas 180 px en permanence : ils remontent
           du bas à la demande. -->
      <ion-modal
        :is-open="filtresOuverts"
        :initial-breakpoint="0.65"
        :breakpoints="[0, 0.65, 0.9]"
        @did-dismiss="filtresOuverts = false"
      >
        <div class="p-4">
          <h2 class="mb-4 text-lg">Chercher un départ</h2>
          <div class="flex flex-col gap-3.5">
            <label class="block">
              <span class="lab mb-1.5">Ville de départ</span>
              <select v-model="villeDepart" class="champ">
                <option value="">Toutes les villes</option>
                <option v-for="c in tripsStore.cities" :key="`d-${c}`" :value="c">{{ c }}</option>
              </select>
            </label>
            <label class="block">
              <span class="lab mb-1.5">Ville d’arrivée</span>
              <select v-model="villeArrivee" class="champ">
                <option value="">Toutes les destinations</option>
                <option v-for="c in tripsStore.cities" :key="`a-${c}`" :value="c">{{ c }}</option>
              </select>
            </label>
            <label class="block">
              <span class="lab mb-1.5">Date de voyage</span>
              <input v-model="dateVoyage" type="date" class="champ" />
            </label>
            <button type="button" class="btn-primaire btn-large mt-1" @click="filtresOuverts = false">
              Voir les départs
            </button>
          </div>
        </div>
      </ion-modal>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import {
  IonPage,
  IonContent,
  IonIcon,
  IonModal,
  IonSpinner,
  IonRefresher,
  IonRefresherContent,
} from '@ionic/vue'
import { searchOutline } from 'ionicons/icons'
import AppHeader from '../../components/AppHeader.vue'
import DepartureItem from '../../components/DepartureItem.vue'
import { useTripsStore } from '../../stores/trips'

const tripsStore = useTripsStore()

const villeDepart = ref('')
const villeArrivee = ref('')
const dateVoyage = ref('')
const filtresOuverts = ref(false)

onMounted(async () => {
  await Promise.all([tripsStore.fetchTrips(), tripsStore.fetchCities()])
})

async function rafraichir(event) {
  await tripsStore.fetchTrips()
  event.target.complete()
}

const filtresActifs = computed(
  () => !!(villeDepart.value || villeArrivee.value || dateVoyage.value),
)

const trajetsFiltres = computed(() =>
  tripsStore.trips
    .filter((t) => {
      if (t.status === 'cancelled' || t.reservable === false) return false
      if (villeDepart.value && t.departure_city !== villeDepart.value) return false
      if (villeArrivee.value && t.arrival_city !== villeArrivee.value) return false
      if (dateVoyage.value && t.departure_time.split('T')[0] !== dateVoyage.value) return false
      return true
    })
    .sort((a, b) => new Date(a.departure_time) - new Date(b.departure_time)),
)

const resumeRecherche = computed(() => {
  if (!villeDepart.value && !villeArrivee.value) return 'Toutes les destinations'
  return `${villeDepart.value || 'Partout'} → ${villeArrivee.value || 'Partout'}`
})

const resumeDate = computed(() => {
  if (!dateVoyage.value) return 'Toutes dates'
  return new Date(dateVoyage.value).toLocaleDateString('fr-FR', { day: 'numeric', month: 'short' })
})

function reinitialiser() {
  villeDepart.value = ''
  villeArrivee.value = ''
  dateVoyage.value = ''
}

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>
