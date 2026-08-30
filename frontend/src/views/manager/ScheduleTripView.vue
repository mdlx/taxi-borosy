<template>
  <ion-page>
    <AppHeader titre="Programmer un départ" back-href="/manager/trip-board" />

    <ion-content>
      <form class="p-3.5" @submit.prevent="programmer">
        <div class="flex flex-col gap-3.5">
          <label class="block">
            <span class="lab mb-1.5">Véhicule</span>
            <select v-model="form.vehicle_id" class="champ" required>
              <option value="" disabled>Choisir un véhicule</option>
              <option
                v-for="v in vehiclesStore.vehicles"
                :key="v.id"
                :value="v.id"
                :disabled="v.status !== 'active'"
              >
                {{ v.brand }} {{ v.model }} · {{ v.registration_number }} ·
                {{ v.status === 'active' ? `${v.total_seats} places` : libelleStatut(v.status) }}
              </option>
            </select>
            <p v-if="erreurs.vehicle_id" class="erreur">{{ erreurs.vehicle_id }}</p>
            <!-- Le conflit n'est pas une faute de saisie : il se dit tout de
                 suite, pas après un aller-retour avec le serveur. -->
            <p v-else-if="conflit" class="erreur">
              Déjà engagé : {{ conflit.departure_city }} → {{ conflit.arrival_city }},
              {{ heureCourte(conflit.departure_time) }}.
            </p>
          </label>

          <div class="flex gap-2.5">
            <label class="block min-w-0 flex-1">
              <span class="lab mb-1.5">Départ</span>
              <!-- Villes en liste : « Toamasina », « toamasina » et « Tamatave »
                   créaient trois lignes distinctes en saisie libre. -->
              <input v-model="form.departure_city" class="champ" list="villes" required />
              <p v-if="erreurs.departure_city" class="erreur">{{ erreurs.departure_city }}</p>
            </label>
            <label class="block min-w-0 flex-1">
              <span class="lab mb-1.5">Arrivée</span>
              <input v-model="form.arrival_city" class="champ" list="villes" required />
              <p v-if="erreurs.arrival_city" class="erreur">{{ erreurs.arrival_city }}</p>
            </label>
          </div>
          <datalist id="villes">
            <option v-for="c in tripsStore.cities" :key="c" :value="c" />
          </datalist>

          <label class="block">
            <span class="lab mb-1.5">Date et heure de départ</span>
            <input
              v-model="form.departure_time"
              type="datetime-local"
              class="champ num"
              :min="plancherDateHeure"
              required
            />
            <p v-if="erreurs.departure_time" class="erreur">{{ erreurs.departure_time }}</p>
          </label>

          <div class="flex gap-2.5">
            <label class="block min-w-0 flex-1">
              <span class="lab mb-1.5">Durée estimée (h)</span>
              <!-- Sert à savoir quand le véhicule redevient disponible : sans
                   elle, impossible de repérer deux départs qui se chevauchent. -->
              <input
                v-model.number="form.duree"
                type="number"
                min="1"
                max="24"
                step="1"
                class="champ num"
                required
              />
              <p v-if="erreurs.duree" class="erreur">{{ erreurs.duree }}</p>
              <p v-else class="aide">Arrivée vers {{ apercuArrivee }}</p>
            </label>
            <label class="block w-24 shrink-0">
              <span class="lab mb-1.5">Quai</span>
              <input v-model="form.quai" class="champ num" placeholder="A2" />
            </label>
          </div>

          <label class="block">
            <span class="lab mb-1.5">Tarif par place (Ar)</span>
            <input
              v-model.number="form.price_per_seat"
              type="number"
              step="500"
              :min="TARIF_PLANCHER"
              class="champ num text-base"
              required
            />
            <p v-if="erreurs.price_per_seat" class="erreur">{{ erreurs.price_per_seat }}</p>
          </label>

          <!-- Aperçu vivant : le chef de gare fixait un tarif sans voir comment
               le départ apparaîtrait aux voyageurs. -->
          <div class="carte bg-encre-50 p-3">
            <span class="lab mb-2">Aperçu — vue voyageur</span>
            <div class="carte p-3">
              <div class="flex items-baseline justify-between gap-2">
                <span class="num text-lg font-semibold">{{ apercuHeure }}</span>
                <span class="num text-sm font-semibold">{{ formatPrix(form.price_per_seat) }} Ar</span>
              </div>
              <p class="mt-0.5 text-sm font-semibold">
                {{ form.departure_city || 'Départ' }} → {{ form.arrival_city || 'Arrivée' }}
              </p>
              <p class="num text-xs text-encre-500">{{ apercuVehicule }}</p>
              <SplitBar
                :paye="acompte"
                :total="form.price_per_seat || 0"
                class="mt-2.5"
                taille="fin"
                libelle-paye="Acompte ·"
                libelle-restant="À la gare ·"
              />
            </div>
            <p class="mt-2.5 text-xs text-encre-500">
              Véhicule plein :
              <b class="num text-encre-950">{{ formatPrix(recetteMax) }} Ar</b>,
              dont <span class="num">{{ formatPrix(acomptesMax) }} Ar</span> d’acomptes en ligne.
            </p>
          </div>

          <p v-if="erreur" class="erreur">{{ erreur }}</p>
        </div>
      </form>
    </ion-content>

    <ion-footer class="ion-no-border border-t border-encre-300 bg-white">
      <div class="px-3.5 py-3">
        <button
          type="button"
          class="btn-primaire btn-large"
          :disabled="tripsStore.loading"
          @click="programmer"
        >
          {{ tripsStore.loading ? 'Création…' : 'Programmer le départ' }}
        </button>
      </div>
    </ion-footer>
  </ion-page>
</template>

<script setup>
import { reactive, ref, computed, onMounted, watch } from 'vue'
import { useRouter } from 'vue-router'
import { IonPage, IonContent, IonFooter } from '@ionic/vue'
import AppHeader from '../../components/AppHeader.vue'
import SplitBar from '../../components/SplitBar.vue'
import { useVehiclesStore } from '../../stores/vehicles'
import { useTripsStore } from '../../stores/trips'

const vehiclesStore = useVehiclesStore()
const tripsStore = useTripsStore()
const router = useRouter()
const erreur = ref('')

// L'acompte de 30 % est ce qui est réellement encaissé : sous 300 Ar, aucun
// opérateur mobile money ne l'accepte. Le serveur applique le même plancher.
const TARIF_PLANCHER = 1000
const DUREE_PAR_DEFAUT = 6

const form = reactive({
  vehicle_id: '',
  departure_city: 'Antananarivo',
  arrival_city: '',
  departure_time: '',
  duree: DUREE_PAR_DEFAUT,
  price_per_seat: 45000,
  quai: '',
})

const erreurs = reactive({
  vehicle_id: '',
  departure_city: '',
  arrival_city: '',
  departure_time: '',
  duree: '',
  price_per_seat: '',
})

onMounted(async () => {
  // Les départs déjà programmés servent à repérer un véhicule déjà engagé.
  await Promise.all([
    vehiclesStore.fetchVehicles(),
    tripsStore.fetchCities(),
    tripsStore.fetchTrips(),
  ])
})

const STATUTS_VEHICULE = { maintenance: 'en maintenance', inactive: 'hors service' }
function libelleStatut(statut) {
  return STATUTS_VEHICULE[statut] || statut
}

/** Le champ datetime-local n'accepte pas de secondes : on tronque à la minute. */
function pourChampDateHeure(date) {
  const decale = new Date(date.getTime() - date.getTimezoneOffset() * 60000)
  return decale.toISOString().slice(0, 16)
}
const plancherDateHeure = computed(() => pourChampDateHeure(new Date()))

function heureCourte(valeur) {
  return new Date(valeur).toLocaleString('fr-FR', {
    day: 'numeric',
    month: 'short',
    hour: '2-digit',
    minute: '2-digit',
  })
}

const debutChoisi = computed(() =>
  form.departure_time ? new Date(form.departure_time) : null,
)
const finChoisie = computed(() => {
  if (!debutChoisi.value) return null
  const heures = Number(form.duree) || DUREE_PAR_DEFAUT
  return new Date(debutChoisi.value.getTime() + heures * 3600000)
})
const apercuArrivee = computed(() =>
  finChoisie.value ? heureCourte(finChoisie.value) : '—',
)

/** Fin d'engagement d'un départ existant, heure d'arrivée ou durée supposée. */
function finTrajet(trajet) {
  const debut = new Date(trajet.departure_time)
  if (trajet.estimated_arrival_time) return new Date(trajet.estimated_arrival_time)
  return new Date(debut.getTime() + DUREE_PAR_DEFAUT * 3600000)
}

// Un véhicule ne peut pas être sur deux lignes à la fois.
const conflit = computed(() => {
  if (!form.vehicle_id || !debutChoisi.value) return null
  return (
    tripsStore.trips.find(
      (t) =>
        String(t.vehicle?.id) === String(form.vehicle_id) &&
        !['cancelled', 'completed'].includes(t.status) &&
        debutChoisi.value < finTrajet(t) &&
        new Date(t.departure_time) < finChoisie.value,
    ) || null
  )
})

const vehiculeChoisi = computed(() =>
  vehiclesStore.vehicles.find((v) => String(v.id) === String(form.vehicle_id)),
)

const apercuHeure = computed(() => {
  if (!form.departure_time) return '--:--'
  return new Date(form.departure_time).toLocaleTimeString('fr-FR', {
    hour: '2-digit',
    minute: '2-digit',
  })
})

const apercuVehicule = computed(() => {
  const v = vehiculeChoisi.value
  if (!v) return 'Véhicule à choisir'
  return `${v.brand} ${v.model} · ${v.total_seats} places`
})

const acompte = computed(() => Math.round((form.price_per_seat || 0) * 0.3))
const recetteMax = computed(() => (form.price_per_seat || 0) * (vehiculeChoisi.value?.total_seats || 0))
const acomptesMax = computed(() => Math.round(recetteMax.value * 0.3))

// Les mêmes règles que le modèle, dites avant l'aller-retour serveur plutôt
// qu'après. Le serveur reste l'autorité : il revérifie tout.
function valider() {
  const vehicule = vehiculeChoisi.value
  const depart = (form.departure_city || '').trim()
  const arrivee = (form.arrival_city || '').trim()

  erreurs.vehicle_id = !form.vehicle_id
    ? 'Choisissez un véhicule.'
    : vehicule && vehicule.status !== 'active'
      ? `Ce véhicule est ${libelleStatut(vehicule.status)}.`
      : ''

  erreurs.departure_city = depart ? '' : 'Indiquez la ville de départ.'
  erreurs.arrival_city = !arrivee
    ? "Indiquez la ville d'arrivée."
    : depart.toLowerCase() === arrivee.toLowerCase()
      ? 'Doit différer de la ville de départ.'
      : ''

  erreurs.departure_time = !form.departure_time
    ? 'Indiquez la date et l’heure.'
    : debutChoisi.value < new Date()
      ? 'Ce départ est déjà passé.'
      : ''

  const heures = Number(form.duree)
  erreurs.duree =
    !heures || heures < 1 || heures > 24 ? 'Entre 1 et 24 heures.' : ''

  erreurs.price_per_seat =
    Number(form.price_per_seat) >= TARIF_PLANCHER
      ? ''
      : `Minimum ${TARIF_PLANCHER} Ar : en dessous, l’acompte de 30 % n’est pas encaissable.`

  return !Object.values(erreurs).some(Boolean)
}

// Une fois les erreurs affichées, elles se corrigent en direct : sinon un
// message résolu masque encore l'avertissement de conflit placé en dessous.
watch(
  form,
  () => {
    if (Object.values(erreurs).some(Boolean)) valider()
  },
  { deep: true },
)

async function programmer() {
  erreur.value = ''
  if (!valider()) return
  if (conflit.value) {
    erreur.value = 'Ce véhicule est déjà engagé sur un autre départ à cette heure.'
    return
  }

  try {
    // Le quai vit dans `notes` côté API : on l'y écrit sous une forme
    // reconnaissable, plutôt qu'en phrase libre.
    await tripsStore.createTrip({
      vehicle_id: form.vehicle_id,
      departure_city: form.departure_city.trim(),
      arrival_city: form.arrival_city.trim(),
      departure_time: form.departure_time,
      estimated_arrival_time: finChoisie.value.toISOString(),
      price_per_seat: form.price_per_seat,
      notes: form.quai ? `Quai ${form.quai}` : '',
    })
    router.push('/manager/trip-board')
  } catch (err) {
    erreur.value = err.response?.data?.error || 'La création du départ a échoué.'
  }
}

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>
