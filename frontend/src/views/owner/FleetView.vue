<template>
  <ion-page>
    <AppHeader titre="Ma flotte" :sous-titre="sousTitre" demo>
      <template #actions>
        <ion-button fill="clear" size="small" @click="ouvrirAjout">
          <ion-icon slot="icon-only" :icon="addOutline" aria-label="Ajouter un véhicule" />
        </ion-button>
      </template>
    </AppHeader>

    <ion-content>
      <div v-if="vehiclesStore.loading && !vehiclesStore.vehicles.length" class="p-6 text-center">
        <ion-spinner name="crescent" class="text-vetiver-600" />
      </div>

      <div v-else-if="vehiclesStore.vehicles.length === 0" class="px-6 py-12 text-center">
        <p class="text-sm font-semibold">Aucun véhicule enregistré</p>
        <p class="mt-1 text-xs text-encre-500">Ajoutez un véhicule pour qu’il puisse être programmé.</p>
        <button type="button" class="btn-primaire btn-sm mt-4" @click="ouvrirAjout">
          Ajouter un véhicule
        </button>
      </div>

      <!-- Liste dense : une carte par véhicule n'en laissait voir que deux. -->
      <div v-else class="liste m-2.5">
        <div v-for="v in vehiclesStore.vehicles" :key="v.id" class="p-3">
          <div class="flex items-start justify-between gap-2">
            <span class="num text-sm font-semibold">{{ v.registration_number }}</span>
            <StatusPill :statut="v.status" type="vehicule" />
          </div>
          <p class="mt-1 text-sm">{{ v.brand }} {{ v.model }}</p>
          <p class="num text-xs text-encre-500">
            {{ libelleGabarit(v.vehicle_type) }} · {{ v.total_seats }} places
          </p>
          <p v-if="prochainDepart(v)" class="num mt-1 text-xs text-encre-500">
            Prochain : {{ prochainDepart(v) }}
          </p>
          <p v-else class="mt-1 text-xs text-encre-500">Non programmé</p>

          <div class="mt-2.5 flex gap-2">
            <button type="button" class="btn-secondaire btn-sm" @click="apercu = v">
              Voir le plan
            </button>
            <button type="button" class="btn-discret btn-sm text-brique-600" @click="demanderSuppression(v)">
              Retirer
            </button>
          </div>
        </div>
      </div>

      <!-- Aperçu du plan en tiroir : la liste reste lisible derrière. -->
      <ion-modal
        :is-open="!!apercu"
        :initial-breakpoint="0.85"
        :breakpoints="[0, 0.85]"
        @did-dismiss="apercu = null"
      >
        <ion-content>
          <div v-if="apercu" class="p-4">
            <h2 class="text-lg">{{ apercu.brand }} {{ apercu.model }}</h2>
            <p class="num mb-4 text-xs text-encre-500">
              {{ apercu.registration_number }} · {{ apercu.total_seats }} places
            </p>
            <SeatMap :layout="apercu.seat_layout" read-only />
          </div>
        </ion-content>
      </ion-modal>

      <!-- Ajout : le gabarit se choisit en voyant le plan, pas dans un select. -->
      <ion-modal
        :is-open="ajoutOuvert"
        :initial-breakpoint="0.9"
        :breakpoints="[0, 0.9]"
        @did-dismiss="ajoutOuvert = false"
      >
        <ion-content>
          <form class="p-4" @submit.prevent="ajouter">
            <h2 class="mb-4 text-lg">Ajouter un véhicule</h2>

            <span class="lab mb-2">Gabarit</span>
            <div class="mb-4 flex gap-2">
              <button
                v-for="g in GABARITS"
                :key="g.cle"
                type="button"
                class="carte flex-1 p-2.5 text-center"
                :class="form.vehicle_type === g.cle ? 'border-vetiver-600 bg-vetiver-100' : ''"
                @click="choisirGabarit(g)"
              >
                <svg
                  viewBox="0 0 34 30"
                  class="mx-auto mb-1.5 block h-7 w-8"
                  fill="none"
                  :stroke="form.vehicle_type === g.cle ? '#0e5b4a' : '#6b7873'"
                  stroke-width="1.4"
                  aria-hidden="true"
                >
                  <rect :x="2" :y="g.y" width="30" :height="30 - g.y * 2" rx="3" />
                  <path :d="g.traits" />
                </svg>
                <b class="block text-xs font-semibold">{{ g.libelle }}</b>
                <span class="num text-xs text-encre-500">{{ g.places }} places</span>
              </button>
            </div>

            <div class="flex flex-col gap-3.5">
              <div class="flex gap-2.5">
                <label class="block min-w-0 flex-1">
                  <span class="lab mb-1.5">Marque</span>
                  <input v-model="form.brand" class="champ" placeholder="Mercedes-Benz" required />
                </label>
                <label class="block min-w-0 flex-1">
                  <span class="lab mb-1.5">Modèle</span>
                  <input v-model="form.model" class="champ" placeholder="Sprinter 313" required />
                </label>
              </div>
              <label class="block">
                <span class="lab mb-1.5">Immatriculation</span>
                <input v-model="form.registration_number" class="champ num" placeholder="1234 TAB" required />
              </label>
              <label class="block">
                <span class="lab mb-1.5">Remarques</span>
                <input v-model="form.notes" class="champ" placeholder="Climatisé, sièges confort" />
              </label>

              <p v-if="erreur" class="erreur">{{ erreur }}</p>

              <div class="mt-1 flex gap-2">
                <button type="button" class="btn-secondaire flex-1" @click="ajoutOuvert = false">
                  Annuler
                </button>
                <button type="submit" class="btn-primaire flex-1" :disabled="vehiclesStore.loading">
                  Enregistrer
                </button>
              </div>
            </div>
          </form>
        </ion-content>
      </ion-modal>

      <ion-alert
        :is-open="!!aSupprimer"
        header="Retirer ce véhicule ?"
        :message="aSupprimer ? `${aSupprimer.brand} ${aSupprimer.model} · ${aSupprimer.registration_number}` : ''"
        :buttons="boutonsSuppression"
        @did-dismiss="aSupprimer = null"
      />
    </ion-content>
  </ion-page>
</template>

<script setup>
import { reactive, ref, computed, onMounted } from 'vue'
import {
  IonPage,
  IonContent,
  IonButton,
  IonIcon,
  IonModal,
  IonAlert,
  IonSpinner,
} from '@ionic/vue'
import { addOutline } from 'ionicons/icons'
import AppHeader from '../../components/AppHeader.vue'
import SeatMap from '../../components/SeatMap.vue'
import StatusPill from '../../components/StatusPill.vue'
import { useVehiclesStore } from '../../stores/vehicles'
import { useTripsStore } from '../../stores/trips'

const vehiclesStore = useVehiclesStore()
const tripsStore = useTripsStore()

const ajoutOuvert = ref(false)
const apercu = ref(null)
const aSupprimer = ref(null)
const erreur = ref('')

const GABARITS = [
  { cle: 'sprinter_19', libelle: 'Sprinter', places: 19, y: 2, traits: 'M7 8h6M19 8h6M7 14h6M19 14h6M7 20h6M19 20h6' },
  { cle: 'minibus_16', libelle: 'HiAce', places: 16, y: 4, traits: 'M7 10h6M19 10h6M7 17h6M19 17h6' },
  { cle: 'suv_7', libelle: '4×4', places: 7, y: 7, traits: 'M9 13h5M21 13h5' },
]

const form = reactive({
  brand: '',
  model: '',
  registration_number: '',
  vehicle_type: 'sprinter_19',
  total_seats: 19,
  notes: '',
})

onMounted(async () => {
  await Promise.all([vehiclesStore.fetchVehicles(), tripsStore.fetchTrips()])
})

const sousTitre = computed(() => {
  const n = vehiclesStore.vehicles.length
  const places = vehiclesStore.vehicles.reduce((t, v) => t + (v.total_seats || 0), 0)
  return n ? `${n} véhicule${n > 1 ? 's' : ''} · ${places} places` : ''
})

// « Prochain départ » est la première chose qu'un propriétaire veut savoir
// d'un véhicule ; la donnée existait sans être exposée.
function prochainDepart(vehicule) {
  const suivant = tripsStore.trips
    .filter(
      (t) =>
        t.vehicle?.registration_number === vehicule.registration_number &&
        !['completed', 'cancelled'].includes(t.status),
    )
    .sort((a, b) => new Date(a.departure_time) - new Date(b.departure_time))[0]
  if (!suivant) return ''
  const quand = new Date(suivant.departure_time).toLocaleString('fr-FR', {
    day: 'numeric',
    month: 'short',
    hour: '2-digit',
    minute: '2-digit',
  })
  return `${quand} → ${suivant.arrival_city}`
}

function libelleGabarit(type) {
  return GABARITS.find((g) => g.cle === type)?.libelle || 'Véhicule'
}

function choisirGabarit(g) {
  form.vehicle_type = g.cle
  form.total_seats = g.places
}

function ouvrirAjout() {
  erreur.value = ''
  ajoutOuvert.value = true
}

async function ajouter() {
  erreur.value = ''
  try {
    await vehiclesStore.createVehicle(form)
    ajoutOuvert.value = false
    Object.assign(form, { brand: '', model: '', registration_number: '', notes: '' })
  } catch (err) {
    erreur.value = err.response?.data?.error || "L'ajout a échoué."
  }
}

function demanderSuppression(v) {
  aSupprimer.value = v
}

const boutonsSuppression = computed(() => [
  { text: 'Annuler', role: 'cancel' },
  {
    text: 'Retirer',
    role: 'destructive',
    handler: async () => {
      if (aSupprimer.value) await vehiclesStore.deleteVehicle(aSupprimer.value.id)
    },
  },
])
</script>
