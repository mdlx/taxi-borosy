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
        <button type="button" class="btn-primaire mt-4" @click="ouvrirAjout">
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

          <!-- Le plan de cabine porte les numéros de place vendus : tant que
               des billets courent, la fiche est en lecture seule. -->
          <p v-if="!v.editable" class="mt-1 text-xs text-ocre-600">
            {{ v.active_reservations_count }} billet{{ v.active_reservations_count > 1 ? 's' : '' }}
            en cours · fiche verrouillée
          </p>

          <div class="mt-2.5 flex gap-2">
            <button
              type="button"
              class="btn-secondaire"
              :disabled="!v.editable"
              @click="ouvrirEdition(v)"
            >
              Modifier
            </button>
            <button
              type="button"
              class="btn-discret text-brique-600"
              :disabled="!v.editable"
              @click="demanderSuppression(v)"
            >
              Retirer
            </button>
          </div>
        </div>
      </div>

      <!-- Ajout et modification : le plan de cabine se compose case par case. -->
      <ion-modal
        :is-open="ajoutOuvert"
        :initial-breakpoint="1"
        :breakpoints="[0, 1]"
        @did-dismiss="ajoutOuvert = false"
      >
        <ion-content>
          <form id="fiche-vehicule" class="p-4" @submit.prevent="ajouter">
            <h2 class="mb-4 text-lg">{{ enEdition ? `Modifier le ${form.model || 'véhicule'}` : 'Ajouter un véhicule' }}</h2>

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

              <hr class="border-encre-200" />

              <SeatLayoutEditor v-model="plan" />

              <p v-if="erreur" class="erreur">{{ erreur }}</p>
            </div>
          </form>
        </ion-content>

        <!-- Le plan de cabine allonge le formulaire : sans pied fixe,
             « Enregistrer » se retrouve sous la ligne de flottaison. -->
        <ion-footer class="ion-no-border border-t border-encre-300 bg-white">
          <div class="flex gap-2 px-4 py-3">
            <button type="button" class="btn-secondaire flex-1" @click="ajoutOuvert = false">
              Annuler
            </button>
            <button
              type="submit"
              form="fiche-vehicule"
              class="btn-primaire flex-1"
              :disabled="vehiclesStore.loading"
            >
              {{ vehiclesStore.loading ? 'Enregistrement…' : 'Enregistrer' }}
            </button>
          </div>
        </ion-footer>
      </ion-modal>

      <ion-toast
        :is-open="!!message"
        :message="message"
        color="danger"
        :duration="5000"
        position="top"
        @did-dismiss="message = ''"
      />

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
import { reactive, ref, computed } from 'vue'
import {
  IonPage,
  IonContent,
  IonFooter,
  IonButton,
  IonIcon,
  IonModal,
  IonAlert,
  IonToast,
  IonSpinner,
  onIonViewWillEnter,
} from '@ionic/vue'
import { addOutline } from 'ionicons/icons'
import AppHeader from '../../components/AppHeader.vue'
import SeatLayoutEditor from '../../components/SeatLayoutEditor.vue'
import StatusPill from '../../components/StatusPill.vue'
import { useVehiclesStore } from '../../stores/vehicles'
import { useTripsStore } from '../../stores/trips'

const vehiclesStore = useVehiclesStore()
const tripsStore = useTripsStore()

const ajoutOuvert = ref(false)
const enEdition = ref(null)
const plan = ref(null)
const aSupprimer = ref(null)
const erreur = ref('')
const message = ref('')

const form = reactive({
  brand: '',
  model: '',
  registration_number: '',
  notes: '',
})

onIonViewWillEnter(async () => {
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

const GABARITS = {
  sprinter_19: 'Sprinter',
  minibus_16: 'HiAce',
  suv_7: '4×4',
  custom: 'Sur mesure',
}

function libelleGabarit(type) {
  return GABARITS[type] || 'Véhicule'
}

function ouvrirAjout() {
  erreur.value = ''
  enEdition.value = null
  plan.value = null
  Object.assign(form, { brand: '', model: '', registration_number: '', notes: '' })
  ajoutOuvert.value = true
}

function ouvrirEdition(vehicule) {
  // Garde-fou : le serveur refuse de toute façon, autant ne pas ouvrir une
  // fiche qui ne pourra pas être enregistrée.
  if (vehicule.editable === false) return
  erreur.value = ''
  enEdition.value = vehicule
  plan.value = vehicule.seat_layout || null
  Object.assign(form, {
    brand: vehicule.brand,
    model: vehicule.model,
    registration_number: vehicule.registration_number,
    notes: vehicule.notes || '',
  })
  ajoutOuvert.value = true
}

async function ajouter() {
  erreur.value = ''
  // Le plan composé dans l'éditeur fait foi : le gabarit devient « custom »
  // et le nombre de places découle des cases vendables.
  const vendables = (plan.value?.seats || []).filter((s) => s.state !== 'disabled')
  if (!vendables.length) {
    erreur.value = 'Le plan doit comporter au moins une place vendable.'
    return
  }
  const charge = {
    ...form,
    vehicle_type: 'custom',
    total_seats: vendables.length,
    seat_layout: plan.value,
  }
  try {
    if (enEdition.value) {
      await vehiclesStore.updateVehicle(enEdition.value.id, charge)
    } else {
      await vehiclesStore.createVehicle(charge)
    }
    ajoutOuvert.value = false
  } catch (err) {
    erreur.value = err.response?.data?.error || "L'enregistrement a échoué."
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
      if (!aSupprimer.value) return
      try {
        await vehiclesStore.deleteVehicle(aSupprimer.value.id)
      } catch (err) {
        message.value = err.response?.data?.error || 'Le retrait a échoué.'
      }
    },
  },
])
</script>
