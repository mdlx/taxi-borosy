<template>
  <ion-page>
    <AppHeader titre="Départs" :sous-titre="sousTitre" demo>
      <template #actions>
        <ion-button router-link="/manager/schedule" fill="clear" size="small">
          <ion-icon slot="icon-only" :icon="addOutline" aria-label="Programmer un départ" />
        </ion-button>
      </template>
    </AppHeader>

    <ion-content>
      <ion-refresher slot="fixed" @ion-refresh="rafraichir">
        <ion-refresher-content />
      </ion-refresher>

      <!-- Filtres en une rangée : le tableau des départs est un poste de travail -->
      <div class="border-b border-encre-200 bg-white px-3 py-2">
        <ion-segment v-model="filtre" mode="md">
          <ion-segment-button value="aujourdhui"><ion-label>Aujourd’hui</ion-label></ion-segment-button>
          <ion-segment-button value="demain"><ion-label>Demain</ion-label></ion-segment-button>
          <ion-segment-button value="tous"><ion-label>Tous</ion-label></ion-segment-button>
        </ion-segment>
      </div>

      <div v-if="tripsStore.loading && !departs.length" class="p-6 text-center">
        <ion-spinner name="crescent" class="text-vetiver-600" />
      </div>

      <p v-else-if="departs.length === 0" class="p-8 text-center text-sm text-encre-500">
        Aucun départ sur cette période.
      </p>

      <div v-else class="liste m-2.5">
        <DepartureItem
          v-for="t in departs"
          :key="t.id"
          :trip="t"
          :surligne="t.status === 'boarding'"
          :lien="`/manager/manifest/${t.id}`"
        >
          <div class="mt-2 flex items-center justify-between gap-2">
            <span class="num text-xs text-encre-500">
              {{ placesVendues(t) }} vendues · {{ formatPrix(recetteAttendue(t)) }} Ar attendus
            </span>
            <span class="btn-primaire btn-sm" :class="t.status === 'boarding' ? '' : 'btn-secondaire'">
              {{ t.status === 'boarding' ? 'Guichet' : 'Manifeste' }}
            </span>
          </div>
        </DepartureItem>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { ref, computed } from 'vue'
import {
  IonPage,
  IonContent,
  IonButton,
  IonIcon,
  IonSegment,
  IonSegmentButton,
  IonLabel,
  IonSpinner,
  IonRefresher,
  IonRefresherContent,
  onIonViewWillEnter,
} from '@ionic/vue'
import { addOutline } from 'ionicons/icons'
import AppHeader from '../../components/AppHeader.vue'
import DepartureItem from '../../components/DepartureItem.vue'
import { useTripsStore } from '../../stores/trips'

const tripsStore = useTripsStore()
const filtre = ref('aujourdhui')

onIonViewWillEnter(() => tripsStore.fetchTrips())

async function rafraichir(event) {
  await tripsStore.fetchTrips()
  event.target.complete()
}

function memeJour(dateStr, decalage = 0) {
  const jour = new Date()
  jour.setDate(jour.getDate() + decalage)
  return new Date(dateStr).toDateString() === jour.toDateString()
}

const departs = computed(() => {
  const liste = tripsStore.trips.filter((t) => t.status !== 'cancelled')
  const filtres =
    filtre.value === 'tous'
      ? liste
      : liste.filter((t) => memeJour(t.departure_time, filtre.value === 'demain' ? 1 : 0))

  // L'embarquement en cours remonte en tête, le reste suit l'heure.
  return [...filtres].sort((a, b) => {
    if (a.status === 'boarding' && b.status !== 'boarding') return -1
    if (b.status === 'boarding' && a.status !== 'boarding') return 1
    return new Date(a.departure_time) - new Date(b.departure_time)
  })
})

const sousTitre = computed(() => {
  const n = departs.value.length
  return `${n} départ${n > 1 ? 's' : ''} · ${
    filtre.value === 'tous' ? 'toutes dates' : new Date().toLocaleDateString('fr-FR', { day: 'numeric', month: 'long' })
  }`
})

function placesVendues(t) {
  return (t.total_seats || 0) - (t.available_seats_count || 0)
}

function recetteAttendue(t) {
  return placesVendues(t) * (t.price_per_seat || 0)
}

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>
