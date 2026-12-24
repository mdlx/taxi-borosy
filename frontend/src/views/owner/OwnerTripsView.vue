<template>
  <ion-page>
    <AppHeader titre="Mes départs" :sous-titre="sousTitre" demo />

    <ion-content>
      <ion-refresher slot="fixed" @ion-refresh="rafraichir">
        <ion-refresher-content />
      </ion-refresher>

      <div v-if="tripsStore.loading && !departs.length" class="p-6 text-center">
        <ion-spinner name="crescent" class="text-vetiver-600" />
      </div>

      <p v-else-if="departs.length === 0" class="px-6 py-12 text-center text-sm text-encre-500">
        Aucun voyage programmé pour vos véhicules.
      </p>

      <div v-else class="liste m-2.5">
        <DepartureItem
          v-for="t in departs"
          :key="t.id"
          :trip="t"
          avec-date
          :surligne="t.status === 'boarding'"
          :lien="`/owner/trips/${t.id}`"
        >
          <div class="mt-2 flex items-center justify-between gap-2">
            <span class="num text-xs text-encre-500">
              {{ placesVendues(t) }} vendues · {{ formatPrix(recetteAttendue(t)) }} Ar attendus
            </span>
            <span class="btn-secondaire btn-sm">Manifeste</span>
          </div>
        </DepartureItem>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { computed } from 'vue'
import { IonPage, IonContent, IonSpinner, IonRefresher, IonRefresherContent, onIonViewWillEnter } from '@ionic/vue'
import AppHeader from '../../components/AppHeader.vue'
import DepartureItem from '../../components/DepartureItem.vue'
import { useTripsStore } from '../../stores/trips'

const tripsStore = useTripsStore()

onIonViewWillEnter(() => tripsStore.fetchTrips({ my_trips: true }))

async function rafraichir(event) {
  await tripsStore.fetchTrips({ my_trips: true })
  event.target.complete()
}

const departs = computed(() =>
  [...tripsStore.trips].sort((a, b) => {
    if (a.status === 'boarding' && b.status !== 'boarding') return -1
    if (b.status === 'boarding' && a.status !== 'boarding') return 1
    return new Date(b.departure_time) - new Date(a.departure_time)
  }),
)

const sousTitre = computed(() => {
  const n = departs.value.length
  return n ? `${n} départ${n > 1 ? 's' : ''} sur mes véhicules` : ''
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
