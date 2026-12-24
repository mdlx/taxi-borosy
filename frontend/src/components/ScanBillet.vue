<template>
  <span>
    <QrScanner :ouvert="scannerOuvert" @update:ouvert="fermerScanner" @code="traiter" />

    <!-- Résultat : ce que le chef de gare doit lire en deux secondes, puis
         l'unique geste qui reste à faire. -->
    <ion-modal
      :is-open="!!resultat || !!echec"
      :initial-breakpoint="0.75"
      :breakpoints="[0, 0.75, 1]"
      @did-dismiss="reinitialiser"
    >
      <ion-content>
        <div v-if="echec" class="p-4">
          <span class="pastille pastille-alerte mb-3">Code inconnu</span>
          <h2 class="text-lg">{{ echec.titre }}</h2>
          <p class="mt-1 text-sm text-encre-500">{{ echec.detail }}</p>
          <p v-if="echec.brut" class="num mt-3 break-all rounded-controle bg-encre-100 p-2.5 text-xs">
            {{ echec.brut }}
          </p>
          <button type="button" class="btn-primaire btn-large mt-4" @click="rescanner">
            Scanner à nouveau
          </button>
        </div>

        <div v-else-if="resultat === 'colis'" class="p-4">
          <span class="lab">Colis</span>
          <h2 class="num mt-1 text-lg">{{ colis.tracking_number }}</h2>
          <StatusPill :statut="colis.status" type="colis" class="mt-2" />
          <div class="liste mt-3.5">
            <div class="flex justify-between gap-3 p-3 text-sm">
              <span class="text-encre-500">Expéditeur</span>
              <span class="min-w-0 text-right font-semibold">{{ colis.sender_name }}</span>
            </div>
            <div class="flex justify-between gap-3 p-3 text-sm">
              <span class="text-encre-500">Destinataire</span>
              <span class="min-w-0 text-right font-semibold">{{ colis.receiver_name }}</span>
            </div>
            <div class="flex justify-between gap-3 p-3 text-sm">
              <span class="text-encre-500">Poids · prix</span>
              <span class="num text-right">{{ colis.weight_kg }} kg · {{ formatPrix(colis.price) }} Ar</span>
            </div>
          </div>
          <button type="button" class="btn-secondaire btn-large mt-4" @click="rescanner">
            Scanner un autre code
          </button>
        </div>

        <div v-else-if="resultat === 'billet'" class="p-4">
          <div class="flex items-start justify-between gap-3">
            <div class="min-w-0">
              <span class="lab">Place {{ billet.seat_number }}</span>
              <h2 class="truncate text-lg">{{ billet.passenger_name }}</h2>
              <p class="num text-xs text-encre-500">{{ formaterTelephone(billet.passenger_phone) }}</p>
            </div>
            <StatusPill :statut="billet.status" type="reservation" />
          </div>

          <p class="num mt-2.5 text-xs text-encre-500">
            {{ billet.booking_code }} ·
            {{ billet.trip.departure_city }} → {{ billet.trip.arrival_city }} ·
            {{ heureDepart }}
          </p>

          <SplitBar
            :paye="billet.amount_paid"
            :total="billet.total_amount"
            class="mt-3.5"
            libelle-paye="Payé ·"
            libelle-restant="Reste au guichet ·"
          />

          <div class="mt-4 flex flex-col gap-2">
            <button
              v-if="peutEmbarquer"
              type="button"
              class="btn-primaire btn-large"
              :disabled="bookingsStore.loading"
              @click="billet.amount_due > 0 ? (choixOuvert = true) : encaisser()"
            >
              {{
                bookingsStore.loading
                  ? 'Encaissement…'
                  : billet.amount_due > 0
                    ? `Encaisser ${formatPrix(billet.amount_due)} Ar et embarquer`
                    : 'Embarquer'
              }}
            </button>
            <p
              v-else-if="billet.status === 'cancelled'"
              class="rounded-controle bg-encre-100 p-3 text-center text-sm text-brique-600"
            >
              Billet annulé · ne pas embarquer
            </p>
            <p v-else class="rounded-controle bg-vetiver-100 p-3 text-center text-sm text-vetiver-700">
              Payé · passager à bord
            </p>

            <button type="button" class="btn-secondaire" @click="ouvrirGuichet">
              Ouvrir le guichet de ce départ
            </button>
            <button type="button" class="btn-discret" @click="rescanner">
              Scanner un autre billet
            </button>
          </div>
        </div>

        <div v-else class="p-6 text-center">
          <ion-spinner name="crescent" class="text-vetiver-600" />
        </div>
      </ion-content>
    </ion-modal>

    <ChoixPaiement
      :montant="choixOuvert ? billet?.amount_due || 0 : 0"
      @choisi="encaisser"
      @ferme="choixOuvert = false"
    />

    <ion-toast
      :is-open="!!message"
      :message="message"
      color="success"
      :duration="3000"
      position="top"
      @did-dismiss="message = ''"
    />
  </span>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import { IonModal, IonContent, IonSpinner, IonToast } from '@ionic/vue'
import ChoixPaiement from './ChoixPaiement.vue'
import QrScanner from './QrScanner.vue'
import SplitBar from './SplitBar.vue'
import StatusPill from './StatusPill.vue'
import { useBookingsStore } from '../stores/bookings'
import { useParcelsStore } from '../stores/parcels'
import { formaterTelephone } from '../services/telephone'

const props = defineProps({
  ouvert: { type: Boolean, default: false },
})
const emit = defineEmits(['update:ouvert', 'encaisse'])

const router = useRouter()
const bookingsStore = useBookingsStore()
const parcelsStore = useParcelsStore()

const scannerOuvert = computed(() => props.ouvert)
const resultat = ref(null) // null | 'billet' | 'colis'
const billet = ref(null)
const colis = ref(null)
const echec = ref(null)
const message = ref('')

const CODE_BILLET = /TB-[A-Z0-9]{6}/
const CODE_COLIS = /COLIS-[A-Z0-9-]+/

/** Un QR peut porter le code nu ou une URL qui le contient : on extrait. */
function extraire(texte) {
  const propre = String(texte || '').trim().toUpperCase()
  const billetTrouve = propre.match(CODE_BILLET)
  if (billetTrouve) return { type: 'billet', code: billetTrouve[0] }
  const colisTrouve = propre.match(CODE_COLIS)
  if (colisTrouve) return { type: 'colis', code: colisTrouve[0] }
  return { type: 'inconnu', code: propre }
}

async function traiter(texte) {
  emit('update:ouvert', false)
  const { type, code } = extraire(texte)

  if (type === 'inconnu') {
    echec.value = {
      titre: 'Ce code ne correspond à rien de connu',
      detail: 'Un billet commence par TB-, un colis par COLIS-. Vérifiez le code ou saisissez-le.',
      brut: code,
    }
    return
  }

  try {
    if (type === 'billet') {
      billet.value = await bookingsStore.verifyBooking(code)
      resultat.value = 'billet'
    } else {
      colis.value = await parcelsStore.trackParcel(code)
      resultat.value = 'colis'
    }
  } catch (err) {
    echec.value = {
      titre: type === 'billet' ? 'Billet introuvable' : 'Colis introuvable',
      detail:
        err.response?.status === 404
          ? "Ce code n'existe pas dans le système. Vérifiez la saisie."
          : 'La recherche a échoué. Réessayez.',
      brut: code,
    }
  }
}

const peutEmbarquer = computed(() => ['pending', 'confirmed'].includes(billet.value?.status))

const heureDepart = computed(() => {
  if (!billet.value?.trip?.departure_time) return ''
  return new Date(billet.value.trip.departure_time).toLocaleString('fr-FR', {
    day: 'numeric',
    month: 'short',
    hour: '2-digit',
    minute: '2-digit',
  })
})

const choixOuvert = ref(false)

async function encaisser(paymentMethod) {
  try {
    const data = await bookingsStore.encaisserAuGuichet(billet.value.id, { paymentMethod })
    message.value = data.message || 'Solde encaissé, passager embarqué.'
    billet.value = { ...billet.value, ...data.reservation }
    emit('encaisse', data.reservation)
  } catch (err) {
    echec.value = {
      titre: "L'encaissement a échoué",
      detail: err.response?.data?.error || 'Réessayez, ou passez par le guichet du départ.',
      brut: billet.value?.booking_code,
    }
    resultat.value = null
  }
}

function ouvrirGuichet() {
  const id = billet.value?.trip?.id
  reinitialiser()
  if (id) router.push(`/manager/manifest/${id}`)
}

function rescanner() {
  reinitialiser()
  emit('update:ouvert', true)
}

function fermerScanner() {
  emit('update:ouvert', false)
}

function reinitialiser() {
  resultat.value = null
  billet.value = null
  colis.value = null
  echec.value = null
}

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>
