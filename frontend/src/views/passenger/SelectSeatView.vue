<template>
  <ion-page>
    <AppHeader titre="Choisir sa place" :sous-titre="sousTitre" back-href="/search" />

    <ion-content>
      <div v-if="!trip" class="p-6 text-center">
        <ion-spinner name="crescent" class="text-vetiver-600" />
      </div>

      <div v-else class="p-3.5">
        <SeatMap
          :layout="trip.seat_layout"
          :seat-status-map="trip.seat_status_map || {}"
          :selected-seat="placeChoisie"
          @select-seat="onPlaceChoisie"
        />
      </div>
    </ion-content>

    <!-- L'action reste sous le pouce : sur un plan de 19 places, le bouton
         sortait de l'écran. -->
    <ion-footer v-if="trip" class="ion-no-border border-t border-encre-300 bg-white">
      <div class="px-3.5 py-3">
        <div class="mb-2.5 flex items-baseline justify-between gap-3">
          <span v-if="placeChoisie" class="flex items-baseline gap-2">
            <span class="num text-lg font-semibold">Place {{ placeChoisie }}</span>
            <span v-if="cote" class="pastille pastille-ok">{{ cote }}</span>
          </span>
          <span v-else class="text-sm text-encre-500">Aucune place choisie</span>
          <span class="num shrink-0 text-sm font-semibold">{{ formatPrix(trip.price_per_seat) }} Ar</span>
        </div>

        <SplitBar
          :paye="acompte"
          :total="trip.price_per_seat"
          taille="fin"
          libelle-paye="Acompte 30 % ·"
          libelle-restant="À la gare ·"
          class="mb-3"
        />

        <button
          type="button"
          class="btn-primaire btn-large"
          :disabled="!placeChoisie"
          @click="allerAuPaiement"
        >
          {{ placeChoisie ? 'Continuer vers le paiement' : 'Choisissez une place' }}
        </button>
      </div>
    </ion-footer>
  </ion-page>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { IonPage, IonContent, IonFooter, IonSpinner } from '@ionic/vue'
import AppHeader from '../../components/AppHeader.vue'
import SeatMap from '../../components/SeatMap.vue'
import SplitBar from '../../components/SplitBar.vue'
import { useTripsStore } from '../../stores/trips'
import { useBookingsStore } from '../../stores/bookings'

const route = useRoute()
const router = useRouter()
const tripsStore = useTripsStore()
const bookingsStore = useBookingsStore()

const placeChoisie = ref(null)
const cote = ref('')

onMounted(() => tripsStore.fetchTripById(route.params.id))

const trip = computed(() => tripsStore.currentTrip)

const acompte = computed(() =>
  trip.value ? trip.value.deposit_price || trip.value.price_per_seat * 0.3 : 0,
)

const sousTitre = computed(() => {
  if (!trip.value) return ''
  const heure = new Date(trip.value.departure_time).toLocaleString('fr-FR', {
    day: 'numeric',
    month: 'short',
    hour: '2-digit',
    minute: '2-digit',
  })
  return `${trip.value.departure_city} → ${trip.value.arrival_city} · ${heure}`
})

function onPlaceChoisie(numero, cotePlace) {
  placeChoisie.value = numero
  cote.value = cotePlace || ''
  bookingsStore.selectSeat(numero)
}

function allerAuPaiement() {
  if (!placeChoisie.value) return
  router.push(`/trip/${trip.value.id}/checkout?seat=${placeChoisie.value}`)
}

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>
