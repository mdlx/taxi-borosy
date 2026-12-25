<template>
  <ion-page>
    <AppHeader :titre="titre" :sous-titre="sousTitre" :back-href="billets.length ? '' : `/trip/${route.params.id}/seats`" />

    <ion-content>
      <!-- Billets émis -->
      <div v-if="billets.length" class="p-3.5">
        <div class="carte overflow-hidden">
          <div class="border-b border-dashed border-encre-300 p-4">
            <StatusPill :statut="billets[0].status" type="reservation" class="mb-3" />
            <h2 class="text-lg">
              {{ billets[0].trip?.departure_city }} → {{ billets[0].trip?.arrival_city }}
            </h2>
            <p class="num mt-0.5 text-xs text-encre-500">
              {{ billets[0].passenger_name }} · {{ formaterTelephone(billets[0].passenger_phone) }}
            </p>
            <SplitBar
              :paye="somme('amount_paid')"
              :total="somme('total_amount')"
              class="mt-3.5"
              libelle-paye="Payé ·"
              libelle-restant="À payer à la gare ·"
            />
          </div>

          <div class="flex flex-col gap-3 bg-encre-100 p-3.5">
            <div v-for="b in billets" :key="b.id" class="flex items-center justify-between gap-3">
              <span>
                <span class="lab">Place</span>
                <span class="num block text-2xl font-semibold leading-none">
                  {{ String(b.seat_number).padStart(2, '0') }}
                </span>
                <span class="num mt-1 block text-xs">{{ b.booking_code }}</span>
              </span>
              <qrcode-vue :value="b.booking_code" :size="76" level="M" class="shrink-0 rounded bg-white p-1" />
            </div>
          </div>
        </div>

        <div class="mt-4 flex flex-col gap-2">
          <p class="text-center text-sm text-encre-700">
            {{
              auGuichet
                ? 'Le voyageur photographie son billet ou note le code.'
                : 'Faites une capture d’écran : le code est à présenter au guichet.'
            }}
          </p>
          <template v-if="auGuichet">
            <router-link :to="`/trip/${route.params.id}/seats`" class="btn-primaire btn-large">
              Vendre une autre place
            </router-link>
            <router-link :to="`/manager/manifest/${route.params.id}`" class="btn-secondaire btn-large">
              Retour au guichet du départ
            </router-link>
          </template>
          <router-link v-else to="/search" class="btn-secondaire btn-large">
            Chercher un autre départ
          </router-link>
        </div>
      </div>

      <!-- Formulaire -->
      <div v-else-if="trip" class="p-3.5">
        <!-- Le montant est l'élément le plus gros de l'écran, pas le bouton. -->
        <div class="mb-4 text-center">
          <span class="lab">{{ auGuichet ? 'À encaisser' : 'À payer à la gare' }}</span>
          <div class="num text-[2.125rem] font-semibold leading-none tracking-tight">
            {{ formatPrix(prixTotal) }}
          </div>
          <p class="mt-1 text-xs text-encre-500">
            ariary<template v-if="places.length > 1">
              · {{ places.length }} places à {{ formatPrix(prixUnitaire) }} Ar</template>
          </p>
        </div>

        <div class="flex flex-col gap-3.5">
          <label class="block">
            <span class="lab mb-1.5">Nom et prénom du voyageur</span>
            <input
              v-model="form.nom"
              class="champ"
              :class="erreurs.nom ? 'champ-erreur' : ''"
              placeholder="ex : Faly Rasolofo"
              autocomplete="off"
            />
            <p v-if="erreurs.nom" class="erreur">{{ erreurs.nom }}</p>
          </label>

          <label class="block">
            <span class="lab mb-1.5">Téléphone</span>
            <input
              v-model="form.telephone"
              class="champ num"
              :class="erreurs.telephone ? 'champ-erreur' : ''"
              placeholder="034 00 000 00"
              inputmode="tel"
              autocomplete="off"
            />
            <p v-if="erreurs.telephone" class="erreur">{{ erreurs.telephone }}</p>
          </label>

          <label class="block">
            <span class="lab mb-1.5">
              N° CIN <span class="normal-case text-encre-500">(facultatif)</span>
            </span>
            <input v-model="form.cin" class="champ num" placeholder="101 221 445 612" inputmode="numeric" autocomplete="off" />
          </label>

          <div v-if="auGuichet">
            <span class="lab mb-1.5">Payé par</span>
            <div class="grid grid-cols-2 gap-2" role="radiogroup" aria-label="Moyen de paiement">
              <button
                v-for="m in MOYENS_DE_PAIEMENT"
                :key="m.code"
                type="button"
                role="radio"
                :aria-checked="form.moyen === m.code"
                class="min-h-[44px] rounded-controle border px-3 text-sm font-semibold"
                :class="
                  form.moyen === m.code
                    ? 'border-vetiver-600 bg-vetiver-100 text-vetiver-700'
                    : 'border-encre-300 bg-white text-encre-700'
                "
                @click="form.moyen = m.code"
              >
                {{ m.nom }}
              </button>
            </div>
          </div>
        </div>
      </div>

      <div v-else class="p-6 text-center">
        <ion-spinner name="crescent" class="text-vetiver-600" />
      </div>
    </ion-content>

    <ion-footer v-if="!billets.length && trip" class="ion-no-border border-t border-encre-300 bg-white">
      <div class="flex flex-col gap-2 px-3.5 py-3">
        <button
          v-if="auGuichet"
          type="button"
          class="btn-primaire btn-large"
          :disabled="bookingsStore.loading || !places.length"
          @click="reserver(true)"
        >
          {{ bookingsStore.loading ? 'Enregistrement…' : `Encaisser ${formatPrix(prixTotal)} Ar` }}
        </button>
        <button
          type="button"
          :class="auGuichet ? 'btn-secondaire' : 'btn-primaire btn-large'"
          :disabled="bookingsStore.loading || !places.length"
          @click="reserver(false)"
        >
          {{ auGuichet ? 'Réserver sans encaisser' : 'Réserver' }}
        </button>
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
import { reactive, ref, computed } from 'vue'
import { useRoute } from 'vue-router'
import { IonPage, IonContent, IonFooter, IonSpinner, IonToast, onIonViewWillEnter } from '@ionic/vue'
import QrcodeVue from 'qrcode.vue'
import AppHeader from '../../components/AppHeader.vue'
import SplitBar from '../../components/SplitBar.vue'
import StatusPill from '../../components/StatusPill.vue'
import { MOYENS_DE_PAIEMENT } from '../../services/paiement'
import { formaterTelephone } from '../../services/telephone'
import { useTripsStore } from '../../stores/trips'
import { useBookingsStore } from '../../stores/bookings'
import { useAuthStore } from '../../stores/auth'

const route = useRoute()
const tripsStore = useTripsStore()
const bookingsStore = useBookingsStore()
const authStore = useAuthStore()

// Le même écran sert au guichet, qui encaisse, et au voyageur, qui réserve.
const auGuichet = authStore.isManager

const places = ref([])
const billets = ref([])
const message = ref('')
const erreurs = reactive({ nom: '', telephone: '' })

const form = reactive({ nom: '', telephone: '', cin: '', moyen: 'cash' })

// Ionic garde cette page en mémoire : à chaque entrée on repart de zéro, sinon
// la vente suivante montrerait le billet du voyageur précédent.
onIonViewWillEnter(async () => {
  places.value = String(route.query.seats || route.query.seat || '')
    .split(',')
    .map((n) => n.trim())
    .filter(Boolean)
  billets.value = []
  Object.assign(erreurs, { nom: '', telephone: '' })
  Object.assign(form, {
    nom: auGuichet || !authStore.isAuthenticated ? '' : authStore.userName,
    telephone: auGuichet ? '' : formaterTelephone(authStore.user?.phone_number),
    cin: '',
    moyen: 'cash',
  })
  if (String(tripsStore.currentTrip?.id) !== String(route.params.id)) {
    await tripsStore.fetchTripById(route.params.id)
  }
})

const trip = computed(() => tripsStore.currentTrip)
const prixUnitaire = computed(() => trip.value?.price_per_seat || 0)
const prixTotal = computed(() => prixUnitaire.value * places.value.length)

const titre = computed(() => {
  if (!billets.value.length) return auGuichet ? 'Vendre' : 'Réserver'
  return billets.value.length > 1 ? 'Billets émis' : 'Billet émis'
})
const sousTitre = computed(() => {
  if (!trip.value) return ''
  const mot = places.value.length > 1 ? 'Places' : 'Place'
  return `${mot} ${places.value.join(', ')} · ${trip.value.departure_city} → ${trip.value.arrival_city}`
})

function somme(champ) {
  return billets.value.reduce((t, b) => t + Number(b[champ] || 0), 0)
}

async function reserver(encaisser) {
  erreurs.nom = form.nom.trim() ? '' : 'Indiquez le nom du voyageur.'
  erreurs.telephone = form.telephone.trim() ? '' : 'Indiquez un numéro où le joindre.'
  if (erreurs.nom || erreurs.telephone) return

  try {
    const data = await bookingsStore.createBooking(route.params.id, {
      seatNumbers: places.value,
      seatNumber: places.value[0],
      passengerName: form.nom.trim(),
      passengerPhone: form.telephone,
      passengerCin: form.cin,
      paymentMethod: form.moyen,
      payNow: encaisser,
    })
    billets.value = data.reservations
  } catch (err) {
    message.value = err.response?.data?.error || 'La réservation a échoué. Réessayez.'
  }
}

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>
