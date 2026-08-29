<template>
  <ion-page>
    <AppHeader titre="Choisir vos places" :sous-titre="sousTitre" back-href="/search" />

    <ion-content>
      <div v-if="!trip" class="p-6 text-center">
        <ion-spinner name="crescent" class="text-vetiver-600" />
      </div>

      <div v-else class="p-3.5">
        <SeatMap
          :layout="trip.seat_layout"
          :seat-status-map="trip.seat_status_map || {}"
          :selected-seats="placesChoisies"
          @select-seat="basculerPlace"
        />
      </div>
    </ion-content>

    <!-- L'action reste sous le pouce : sur un plan de 19 places, le bouton
         sortait de l'écran. -->
    <ion-footer v-if="trip" class="ion-no-border border-t border-encre-300 bg-white">
      <div class="px-3.5 py-3">
        <div class="mb-2.5 flex items-baseline justify-between gap-3">
          <span v-if="placesChoisies.length" class="min-w-0 flex-1">
            <span class="num text-lg font-semibold">
              {{ placesChoisies.length }} place{{ placesChoisies.length > 1 ? 's' : '' }}
            </span>
            <span class="num ml-2 truncate text-sm text-encre-500">
              n° {{ placesChoisies.join(', ') }}
            </span>
          </span>
          <span v-else class="flex-1 text-sm text-encre-500">Aucune place choisie</span>
          <span v-if="placesChoisies.length" class="num shrink-0 text-sm font-semibold">
            {{ formatPrix(prixTotal) }} Ar
          </span>
        </div>

        <!-- Tant que rien n'est choisi, on annonce le tarif unitaire plutôt
             qu'un solde dû qui n'existe pas encore. -->
        <SplitBar
          v-if="placesChoisies.length"
          :paye="acompteTotal"
          :total="prixTotal"
          taille="fin"
          libelle-paye="Acompte 30 % ·"
          libelle-restant="À la gare ·"
          class="mb-3"
        />
        <p v-else class="mb-3 text-xs text-encre-500">
          <span class="num">{{ formatPrix(prixUnitaire) }} Ar</span> par place ·
          acompte <span class="num">{{ formatPrix(acompteUnitaire) }} Ar</span>.
          Vous pouvez en choisir plusieurs.
        </p>

        <button
          type="button"
          class="btn-primaire btn-large"
          :disabled="!placesChoisies.length"
          @click="allerAuPaiement"
        >
          {{ placesChoisies.length ? 'Continuer vers le paiement' : 'Choisissez une place' }}
        </button>
      </div>
    </ion-footer>

    <ion-toast
      :is-open="!!message"
      :message="message"
      color="danger"
      :duration="2500"
      position="top"
      @did-dismiss="message = ''"
    />
  </ion-page>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { IonPage, IonContent, IonFooter, IonSpinner, IonToast } from '@ionic/vue'
import AppHeader from '../../components/AppHeader.vue'
import SeatMap from '../../components/SeatMap.vue'
import SplitBar from '../../components/SplitBar.vue'
import { useTripsStore } from '../../stores/trips'

const route = useRoute()
const router = useRouter()
const tripsStore = useTripsStore()

const placesChoisies = ref([])
const message = ref('')

onMounted(() => tripsStore.fetchTripById(route.params.id))

const trip = computed(() => tripsStore.currentTrip)

const prixUnitaire = computed(() => trip.value?.price_per_seat || 0)
const prixTotal = computed(() => prixUnitaire.value * placesChoisies.value.length)
const acompteUnitaire = computed(() => trip.value?.deposit_price || prixUnitaire.value * 0.3)
const acompteTotal = computed(() => acompteUnitaire.value * placesChoisies.value.length)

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

// Un groupe voyage ensemble : on ajoute et on retire les places au toucher,
// dans la limite de ce qui reste vendable sur ce départ.
function basculerPlace(numero) {
  const index = placesChoisies.value.indexOf(numero)
  if (index !== -1) {
    placesChoisies.value.splice(index, 1)
    return
  }
  const restantes = trip.value?.available_seats_count ?? 0
  if (placesChoisies.value.length >= restantes) {
    message.value = `Il ne reste que ${restantes} place${restantes > 1 ? 's' : ''} sur ce départ.`
    return
  }
  placesChoisies.value.push(numero)
}

function allerAuPaiement() {
  if (!placesChoisies.value.length) return
  router.push(`/trip/${trip.value.id}/checkout?seats=${placesChoisies.value.join(',')}`)
}

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>
