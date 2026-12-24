<template>
  <ion-page>
    <AppHeader
      :titre="reservationConfirmee ? 'Réservation confirmée' : 'Payer l’acompte'"
      :sous-titre="sousTitre"
      :back-href="reservationConfirmee ? '' : `/trip/${route.params.id}/seats`"
    />

    <ion-content>
      <!-- Confirmation -->
      <div v-if="reservationConfirmee" class="p-3.5">
        <div class="carte overflow-hidden">
          <div class="border-b border-dashed border-encre-300 p-4">
            <span class="pastille pastille-ok mb-3"><span class="point"></span>
              {{ reservationsConfirmees.length > 1 ? 'Places bloquées' : 'Place bloquée' }}
            </span>
            <h2 class="text-lg">
              {{ reservationConfirmee.trip?.departure_city }} →
              {{ reservationConfirmee.trip?.arrival_city }}
            </h2>
            <p class="num mt-0.5 text-xs text-encre-500">
              {{ reservationConfirmee.passenger_name }} · {{ reservationConfirmee.passenger_phone }}
            </p>
            <SplitBar
              :paye="acompteRegle"
              :total="totalGroupe"
              class="mt-3.5"
              libelle-paye="Acompte réglé ·"
              libelle-restant="À préparer ·"
            />
          </div>

          <div class="bg-encre-100 p-3.5">
            <span class="lab mb-1.5">
              {{ reservationsConfirmees.length > 1 ? 'Places et codes' : 'Place' }}
            </span>
            <div class="flex flex-col gap-1.5">
              <div
                v-for="r in reservationsConfirmees"
                :key="r.id"
                class="flex items-baseline justify-between gap-3"
              >
                <span class="num text-xl font-semibold leading-none">
                  {{ String(r.seat_number).padStart(2, '0') }}
                </span>
                <span class="num text-xs">{{ r.booking_code }}</span>
              </div>
            </div>
          </div>
        </div>

        <div class="mt-4 flex flex-col gap-2">
          <!-- Sans compte, aucun écran ne retrouvera ces billets : le code est
               la seule preuve à présenter au guichet. -->
          <p v-if="!authStore.isAuthenticated" class="text-center text-sm text-encre-700">
            Notez {{ reservationsConfirmees.length > 1 ? 'ces codes' : 'ce code' }} ou faites une
            capture d’écran : à présenter au guichet.
          </p>
          <router-link v-else to="/my-bookings" class="btn-primaire btn-large">
            {{ reservationsConfirmees.length > 1 ? 'Voir mes billets' : 'Voir mon billet' }}
          </router-link>
          <router-link to="/search" class="btn-secondaire btn-large">
            Chercher un autre départ
          </router-link>
        </div>
      </div>

      <!-- Formulaire -->
      <div v-else-if="trip" class="p-3.5">
        <!-- Le montant est l'élément le plus gros de l'écran, pas le bouton. -->
        <div class="mb-4 text-center">
          <span class="lab">À payer maintenant</span>
          <div class="num text-[2.125rem] font-semibold leading-none tracking-tight">
            {{ formatPrix(acompte) }}
          </div>
          <p class="mt-1 text-xs text-encre-500">
            ariary · 30 % de {{ nbPlaces }} billet<template v-if="nbPlaces > 1">s
            à {{ formatPrix(prixUnitaire) }} Ar</template>
          </p>
        </div>

        <SplitBar
          :paye="acompte"
          :total="prixTotal"
          class="mb-4"
          libelle-paye="Maintenant ·"
          libelle-restant="Solde à la gare ·"
        />

        <div class="flex flex-col gap-3.5">
          <label class="block">
            <span class="lab mb-1.5">Nom et prénom</span>
            <input
              v-model="form.passengerName"
              class="champ"
              :class="erreurs.passengerName ? 'champ-erreur' : ''"
              placeholder="ex : Faly Rasolofo"
              autocomplete="name"
            />
            <p v-if="erreurs.passengerName" class="erreur">{{ erreurs.passengerName }}</p>
            <p v-else class="aide">Doit correspondre à la pièce présentée à l’embarquement.</p>
          </label>

          <label class="block">
            <span class="lab mb-1.5">Téléphone</span>
            <input
              v-model="form.passengerPhone"
              class="champ num"
              :class="erreurs.passengerPhone ? 'champ-erreur' : ''"
              placeholder="+261 34 00 000 00"
              inputmode="tel"
              autocomplete="tel"
            />
            <p v-if="erreurs.passengerPhone" class="erreur">{{ erreurs.passengerPhone }}</p>
          </label>

          <label class="block">
            <span class="lab mb-1.5">
              N° CIN <span class="normal-case text-encre-500">(facultatif)</span>
            </span>
            <input
              v-model="form.passengerCin"
              class="champ num"
              placeholder="101 221 445 612"
              inputmode="numeric"
            />
          </label>

          <div>
            <span class="lab mb-1.5">Débiter l’acompte depuis</span>
            <div class="liste">
              <button
                v-for="op in OPERATEURS"
                :key="op.code"
                type="button"
                class="flex w-full items-center gap-3 p-3 text-left"
                :class="form.paymentMethod === op.code ? 'bg-vetiver-100' : ''"
                @click="form.paymentMethod = op.code"
              >
                <span class="min-w-0 flex-1">
                  <b class="block text-sm font-semibold">{{ op.nom }}</b>
                  <span class="block text-xs text-encre-500">{{ op.operateur }}</span>
                </span>
                <span v-if="form.paymentMethod === op.code" class="pastille pastille-ok">Choisi</span>
              </button>
            </div>
          </div>
        </div>
      </div>

      <div v-else class="p-6 text-center">
        <ion-spinner name="crescent" class="text-vetiver-600" />
      </div>
    </ion-content>

    <ion-footer
      v-if="!reservationConfirmee && trip"
      class="ion-no-border border-t border-encre-300 bg-white"
    >
      <div class="px-3.5 py-3">
        <button
          type="button"
          class="btn-primaire btn-large"
          :disabled="bookingsStore.loading"
          @click="payer"
        >
          {{
            bookingsStore.loading
              ? 'Paiement en cours…'
              : `Payer ${formatPrix(acompte)} Ar par ${nomOperateur}`
          }}
        </button>
        <p class="mt-2 text-center text-xs text-encre-500">
          Confirmation à valider sur {{ form.passengerPhone || 'votre téléphone' }}.
        </p>
      </div>
    </ion-footer>

    <ion-toast
      :is-open="!!message"
      :message="message"
      color="danger"
      :duration="4000"
      position="top"
      @did-dismiss="message = ''"
    />
  </ion-page>
</template>

<script setup>
import { reactive, ref, computed, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { IonPage, IonContent, IonFooter, IonSpinner, IonToast } from '@ionic/vue'
import AppHeader from '../../components/AppHeader.vue'
import SplitBar from '../../components/SplitBar.vue'
import { useTripsStore } from '../../stores/trips'
import { useBookingsStore } from '../../stores/bookings'
import { useAuthStore } from '../../stores/auth'

const route = useRoute()
const tripsStore = useTripsStore()
const bookingsStore = useBookingsStore()
const authStore = useAuthStore()

const OPERATEURS = [
  { code: 'mvola', nom: 'MVola', operateur: 'Telma' },
  { code: 'orange_money', nom: 'Orange Money', operateur: 'Orange Madagascar' },
  { code: 'airtel_money', nom: 'Airtel Money', operateur: 'Airtel Madagascar' },
]

// `seats` porte le groupe ; `seat` reste accepte pour les liens existants.
const placesChoisies = ref(
  String(route.query.seats || route.query.seat || '')
    .split(',')
    .map((n) => n.trim())
    .filter(Boolean),
)
const reservationConfirmee = ref(null)
const reservationsConfirmees = ref([])
const message = ref('')
const erreurs = reactive({ passengerName: '', passengerPhone: '' })

const form = reactive({
  passengerName: authStore.userName !== 'Utilisateur' ? authStore.userName : '',
  passengerPhone: authStore.user?.phone_number || '',
  passengerCin: '',
  paymentMethod: 'mvola',
})

onMounted(async () => {
  if (!tripsStore.currentTrip || String(tripsStore.currentTrip.id) !== String(route.params.id)) {
    await tripsStore.fetchTripById(route.params.id)
  }
})

const trip = computed(() => tripsStore.currentTrip)
const nbPlaces = computed(() => placesChoisies.value.length || 1)

// Le récapitulatif porte sur tout le groupe, pas sur le premier billet.
const acompteRegle = computed(() =>
  reservationsConfirmees.value.reduce((t, r) => t + Number(r.deposit_amount || 0), 0),
)
const totalGroupe = computed(() =>
  reservationsConfirmees.value.reduce(
    (t, r) => t + Number(r.deposit_amount || 0) + Number(r.remaining_amount || 0),
    0,
  ),
)
const prixUnitaire = computed(() => trip.value?.price_per_seat || 0)
const prixTotal = computed(() => prixUnitaire.value * nbPlaces.value)
const acompteUnitaire = computed(() => trip.value?.deposit_price || prixUnitaire.value * 0.3)
const acompte = computed(() => acompteUnitaire.value * nbPlaces.value)

const nomOperateur = computed(
  () => OPERATEURS.find((o) => o.code === form.paymentMethod)?.nom || 'Mobile Money',
)

const sousTitre = computed(() => {
  if (reservationsConfirmees.value.length > 1) {
    return `${reservationsConfirmees.value.length} billets`
  }
  if (reservationConfirmee.value) return `Code ${reservationConfirmee.value.booking_code}`
  if (!trip.value) return ''
  const mot = nbPlaces.value > 1 ? 'Places' : 'Place'
  return `${mot} ${placesChoisies.value.join(', ')} · ${trip.value.departure_city} → ${trip.value.arrival_city}`
})

function valider() {
  erreurs.passengerName = form.passengerName.trim() ? '' : 'Indiquez le nom du voyageur.'
  erreurs.passengerPhone = form.passengerPhone.trim()
    ? ''
    : 'Le numéro recevra la demande de paiement.'
  return !erreurs.passengerName && !erreurs.passengerPhone
}

async function payer() {
  if (!valider()) return
  try {
    const data = await bookingsStore.createBooking(route.params.id, {
      seatNumbers: placesChoisies.value,
      seatNumber: placesChoisies.value[0],
      passengerName: form.passengerName,
      passengerPhone: form.passengerPhone,
      passengerCin: form.passengerCin,
      paymentMethod: form.paymentMethod,
      payNow: true,
    })
    reservationConfirmee.value = data.reservation
    reservationsConfirmees.value = data.reservations || [data.reservation]
  } catch (err) {
    // L'erreur s'affiche dans l'application plutôt que dans une alerte native
    // bloquante.
    message.value = err.response?.data?.error || 'Le paiement a échoué. Réessayez.'
  }
}

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>
