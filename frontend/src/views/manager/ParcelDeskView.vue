<template>
  <ion-page>
    <AppHeader titre="Colis & fret" :sous-titre="sousTitre" demo>
      <template #actions>
        <ion-button fill="clear" size="small" @click="ouvrirEnregistrement">
          <ion-icon slot="icon-only" :icon="addOutline" aria-label="Enregistrer un colis" />
        </ion-button>
      </template>
    </AppHeader>

    <ion-content>
      <div class="border-b border-encre-200 bg-white px-3 py-2">
        <ion-segment v-model="filtre" mode="md" scrollable>
          <ion-segment-button value="a_charger"><ion-label>À charger · {{ compte('a_charger') }}</ion-label></ion-segment-button>
          <ion-segment-button value="en_route"><ion-label>En route · {{ compte('en_route') }}</ion-label></ion-segment-button>
          <ion-segment-button value="arrives"><ion-label>Arrivés · {{ compte('arrives') }}</ion-label></ion-segment-button>
          <ion-segment-button value="tous"><ion-label>Tous</ion-label></ion-segment-button>
        </ion-segment>
      </div>

      <div v-if="parcelsStore.loading && !colisFiltres.length" class="p-6 text-center">
        <ion-spinner name="crescent" class="text-vetiver-600" />
      </div>

      <p v-else-if="colisFiltres.length === 0" class="px-6 py-10 text-center text-sm text-encre-500">
        Aucun colis dans cette file.
      </p>

      <!-- Le tableau de 780 px devient une liste. Le select en ligne est
           conservé : c'était déjà la meilleure interaction de l'application. -->
      <div v-else class="liste m-2.5">
        <div v-for="colis in colisFiltres" :key="colis.id" class="p-3">
          <div class="flex items-start justify-between gap-2">
            <span class="num text-sm font-semibold">{{ colis.tracking_number }}</span>
            <span class="num shrink-0 text-xs text-encre-500">
              {{ colis.weight_kg }} kg · {{ formatPrix(colis.price) }} Ar
            </span>
          </div>

          <p class="mt-1 truncate text-sm">
            {{ colis.sender_name }} <span class="text-encre-500">→</span> {{ colis.receiver_name }}
          </p>
          <p class="num text-xs text-encre-500">
            {{ colis.origin_city }} → {{ colis.destination_city }}
            <template v-if="colis.trip"> · {{ colis.trip.vehicle }}</template>
            <template v-else> · non assigné</template>
          </p>

          <div class="mt-2.5 flex items-center justify-between gap-2">
            <StatusPill :statut="colis.status" type="colis" />
            <select
              :value="colis.status"
              class="champ w-auto py-1.5 text-xs"
              :aria-label="`Statut du colis ${colis.tracking_number}`"
              @change="changerStatut(colis, $event.target.value)"
            >
              <option v-for="e in ETATS" :key="e.cle" :value="e.cle">{{ e.libelle }}</option>
            </select>
          </div>
        </div>
      </div>

      <div v-if="colisFiltres.length" class="mx-2.5 mb-4 flex items-center justify-between rounded-carte border border-encre-200 bg-white px-3.5 py-2.5">
        <span class="lab">Recette fret · {{ colisFiltres.length }} colis</span>
        <span class="num text-base font-semibold">{{ formatPrix(recetteFiltre) }} Ar</span>
      </div>

      <!-- Enregistrement en feuille, en trois groupes, au lieu d'une modale
           de douze champs d'un seul tenant. -->
      <ion-modal
        :is-open="feuilleOuverte"
        :initial-breakpoint="0.9"
        :breakpoints="[0, 0.9]"
        @did-dismiss="feuilleOuverte = false"
      >
        <ion-content>
          <div v-if="colisEnregistre" class="p-4 text-center">
            <span class="pastille pastille-ok mb-4"><span class="point"></span> Colis enregistré</span>
            <span class="lab">Numéro de suivi</span>
            <!-- La seule chose que le client emporte du guichet mérite la plus
                 grosse typographie de l'écran. -->
            <p class="num my-1 text-xl font-semibold">{{ colisEnregistre.tracking_number }}</p>
            <p class="text-xs text-encre-500">À communiquer à l’expéditeur.</p>
            <!-- Le même numéro en QR : le guichet le relit au scanner plutôt
                 que de le saisir à la main sur un colis mal écrit. -->
            <qrcode-vue
              :value="colisEnregistre.tracking_number"
              :size="128"
              level="M"
              class="mx-auto mt-4"
            />
            <div class="mt-5 flex flex-col gap-2">
              <button type="button" class="btn-primaire btn-large" @click="imprimer">
                Imprimer le récépissé
              </button>
              <button type="button" class="btn-secondaire btn-large" @click="feuilleOuverte = false">
                Terminer
              </button>
            </div>
          </div>

          <form v-else class="p-4" @submit.prevent="enregistrer">
            <h2 class="mb-4 text-lg">Enregistrer un colis</h2>

            <div class="flex flex-col gap-3.5">
              <span class="lab">1 · Trajet</span>
              <div class="flex gap-2.5">
                <label class="block min-w-0 flex-1">
                  <span class="lab mb-1.5">Dépôt</span>
                  <input v-model="form.origin_city" class="champ" list="villes-colis" required />
                </label>
                <label class="block min-w-0 flex-1">
                  <span class="lab mb-1.5">Destination</span>
                  <input v-model="form.destination_city" class="champ" list="villes-colis" required />
                </label>
              </div>
              <datalist id="villes-colis">
                <option v-for="c in tripsStore.cities" :key="c" :value="c" />
              </datalist>
              <label class="block">
                <span class="lab mb-1.5">Assigner à un départ</span>
                <select v-model="form.trip_id" class="champ">
                  <option value="">Non assigné pour l’instant</option>
                  <option v-for="t in tripsStore.trips" :key="t.id" :value="t.id">
                    {{ formatHeure(t.departure_time) }} · {{ t.departure_city }} → {{ t.arrival_city }}
                  </option>
                </select>
              </label>

              <hr class="border-encre-200" />
              <span class="lab">2 · Personnes</span>
              <div class="flex gap-2.5">
                <label class="block min-w-0 flex-1">
                  <span class="lab mb-1.5">Expéditeur</span>
                  <input v-model="form.sender_name" class="champ" placeholder="Bao Sahondra" required />
                </label>
                <label class="block min-w-0 flex-1">
                  <span class="lab mb-1.5">Son téléphone</span>
                  <input v-model="form.sender_phone" class="champ num" inputmode="tel" required />
                </label>
              </div>
              <div class="flex gap-2.5">
                <label class="block min-w-0 flex-1">
                  <span class="lab mb-1.5">Destinataire</span>
                  <input v-model="form.receiver_name" class="champ" placeholder="Koto Raymond" required />
                </label>
                <label class="block min-w-0 flex-1">
                  <span class="lab mb-1.5">Son téléphone</span>
                  <input v-model="form.receiver_phone" class="champ num" inputmode="tel" required />
                </label>
              </div>

              <hr class="border-encre-200" />
              <span class="lab">3 · Colis et tarif</span>
              <label class="block">
                <span class="lab mb-1.5">Description</span>
                <input v-model="form.description" class="champ" placeholder="Carton de vêtements" />
              </label>
              <div class="flex gap-2.5">
                <label class="block min-w-0 flex-1">
                  <span class="lab mb-1.5">Poids (kg)</span>
                  <input v-model.number="form.weight_kg" type="number" step="0.5" min="0" class="champ num" required />
                </label>
                <label class="block min-w-0 flex-1">
                  <span class="lab mb-1.5">Frais (Ar)</span>
                  <input v-model.number="form.price" type="number" step="1000" min="0" class="champ num" required />
                </label>
              </div>

              <p v-if="erreur" class="erreur">{{ erreur }}</p>

              <div class="mt-1 flex gap-2">
                <button type="button" class="btn-secondaire flex-1" @click="feuilleOuverte = false">
                  Annuler
                </button>
                <button type="submit" class="btn-primaire flex-1" :disabled="parcelsStore.loading">
                  Enregistrer
                </button>
              </div>
            </div>
          </form>
        </ion-content>
      </ion-modal>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { reactive, ref, computed } from 'vue'
import {
  IonPage,
  IonContent,
  IonButton,
  IonIcon,
  IonModal,
  IonSegment,
  IonSegmentButton,
  IonLabel,
  IonSpinner,
  onIonViewWillEnter,
} from '@ionic/vue'
import { addOutline } from 'ionicons/icons'
import QrcodeVue from 'qrcode.vue'
import AppHeader from '../../components/AppHeader.vue'
import StatusPill from '../../components/StatusPill.vue'
import { useParcelsStore } from '../../stores/parcels'
import { useTripsStore } from '../../stores/trips'

const parcelsStore = useParcelsStore()
const tripsStore = useTripsStore()

const filtre = ref('a_charger')
const feuilleOuverte = ref(false)
const colisEnregistre = ref(null)
const erreur = ref('')

const ETATS = [
  { cle: 'registered', libelle: 'Enregistré' },
  { cle: 'loaded', libelle: 'Chargé' },
  { cle: 'in_transit', libelle: 'En route' },
  { cle: 'arrived', libelle: 'Arrivé' },
  { cle: 'delivered', libelle: 'Remis' },
]

const FILES = {
  a_charger: ['registered', 'loaded'],
  en_route: ['in_transit'],
  arrives: ['arrived', 'delivered'],
}

const form = reactive({
  origin_city: 'Antananarivo',
  destination_city: '',
  trip_id: '',
  sender_name: '',
  sender_phone: '',
  receiver_name: '',
  receiver_phone: '',
  description: '',
  weight_kg: 2,
  price: 20000,
})

onIonViewWillEnter(async () => {
  await Promise.all([parcelsStore.fetchParcels(), tripsStore.fetchTrips(), tripsStore.fetchCities()])
})

function compte(file) {
  return parcelsStore.parcels.filter((c) => FILES[file]?.includes(c.status)).length
}

const colisFiltres = computed(() => {
  if (filtre.value === 'tous') return parcelsStore.parcels
  return parcelsStore.parcels.filter((c) => FILES[filtre.value]?.includes(c.status))
})

const recetteFiltre = computed(() =>
  colisFiltres.value.reduce((total, c) => total + (c.price || 0), 0),
)

const sousTitre = computed(() => {
  const n = parcelsStore.parcels.length
  return `${n} colis · ${compte('a_charger')} à charger`
})

function ouvrirEnregistrement() {
  colisEnregistre.value = null
  erreur.value = ''
  feuilleOuverte.value = true
}

async function enregistrer() {
  erreur.value = ''
  try {
    // Le store renvoie { parcel: ... }, pas le colis directement.
    const reponse = await parcelsStore.registerParcel(form)
    colisEnregistre.value = reponse.parcel || reponse
    Object.assign(form, {
      sender_name: '',
      sender_phone: '',
      receiver_name: '',
      receiver_phone: '',
      description: '',
    })
  } catch (err) {
    erreur.value = err.response?.data?.error || "L'enregistrement a échoué."
  }
}

async function changerStatut(colis, statut) {
  await parcelsStore.updateStatus(colis.id, statut)
}

function imprimer() {
  window.print()
}

function formatHeure(dt) {
  return new Date(dt).toLocaleString('fr-FR', {
    day: 'numeric',
    month: 'short',
    hour: '2-digit',
    minute: '2-digit',
  })
}

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>
