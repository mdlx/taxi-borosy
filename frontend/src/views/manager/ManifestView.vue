<template>
  <ion-page>
    <AppHeader
      :titre="`Guichet ${heureDepart}`"
      :sous-titre="sousTitre"
      back-href="/manager/trip-board"
    >
      <template #actions>
        <button
          type="button"
          class="btn-scan-entete"
          aria-label="Scanner un billet"
          @click="scanOuvert = true"
        >
          <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round">
            <path d="M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2" />
            <path d="M4 12h16" />
          </svg>
        </button>
      </template>
    </AppHeader>

    <!-- Sur un manifeste de dix-neuf lignes, chercher un nom à la main coûte
         plus cher que de tendre le téléphone vers le billet. -->
    <ScanBillet v-model:ouvert="scanOuvert" @encaisse="loadManifest" />

    <ion-content>
      <div v-if="!manifest" class="p-4">
        <ion-spinner name="crescent" class="mx-auto block text-vetiver-600" />
        <p class="mt-2 text-center text-xs text-encre-500">Chargement du manifeste…</p>
      </div>

      <template v-else>
        <!-- Un seul objet en tête, au lieu de cinq compteurs financiers -->
        <section class="border-b border-encre-200 bg-white px-3.5 py-3">
          <div class="mb-2.5 flex items-baseline justify-between gap-3">
            <span class="lab">Reste à encaisser</span>
            <span class="num text-[1.375rem] font-semibold leading-none text-ocre-600">
              {{ formatPrix(manifest.summary.total_remaining_to_collect) }} Ar
            </span>
          </div>
          <SplitBar
            :paye="manifest.summary.total_collected"
            :total="manifest.summary.total_revenue_expected"
            taille="epais"
            :libelle-paye="`${manifest.summary.boarded_count} à bord ·`"
            :libelle-restant="`${resteAEmbarquer} attendus ·`"
          />
        </section>

        <div class="flex gap-2 border-b border-encre-200 bg-white px-3.5 py-2.5">
          <router-link
            v-if="manifest.trip.reservable"
            :to="`/trip/${manifest.trip.id}/seats`"
            class="btn-primaire flex-1"
          >
            Vendre une place
          </router-link>
          <button
            v-if="etapeSuivante"
            type="button"
            class="btn-secondaire flex-1"
            @click="etapeAConfirmer = etapeSuivante"
          >
            {{ etapeSuivante.action }}
          </button>
          <p v-else class="flex-1 text-center text-sm text-encre-500">Voyage terminé</p>
        </div>

        <!-- Trouver « place 14 » parmi dix-neuf lignes ne doit pas se faire à l'œil -->
        <div class="border-b border-encre-200 bg-encre-50 px-2 py-1.5">
          <ion-searchbar
            v-model="recherche"
            placeholder="Place ou nom du passager…"
            :debounce="150"
            class="guichet-recherche"
          />
        </div>

        <!-- Passagers : le geste remplace la visée -->
        <section class="p-2.5">
          <p v-if="passagersFiltres.length === 0" class="py-8 text-center text-sm text-encre-500">
            {{ recherche ? 'Aucun passager ne correspond.' : 'Aucun passager sur ce départ.' }}
          </p>

          <ion-list v-else lines="none" class="flex flex-col gap-1.5 bg-transparent">
            <ion-item-sliding v-for="p in passagersFiltres" :key="p.reservation_id" ref="lignes">
              <ion-item
                class="ligne-passager"
                :class="p.status === 'boarded' ? 'est-a-bord' : ''"
              >
                <div class="flex w-full items-center gap-3 py-2.5">
                  <span class="num w-6 shrink-0 text-[1.0625rem] font-semibold">
                    {{ String(p.seat_number).padStart(2, '0') }}
                  </span>

                  <span class="min-w-0 flex-1">
                    <b class="block truncate text-sm font-semibold">{{ p.passenger_name }}</b>
                    <span class="num block truncate text-xs text-encre-500">
                      {{ formaterTelephone(p.passenger_phone) }} · {{ p.booking_code }}
                    </span>
                  </span>

                  <StatusPill v-if="p.amount_due === 0" :statut="p.status" type="reservation" />
                  <span v-else class="num shrink-0 text-sm font-semibold text-ocre-600">
                    {{ formatPrix(p.amount_due) }}
                  </span>
                </div>
              </ion-item>

              <!-- Le montant apparaît dans le geste, pas ailleurs -->
              <ion-item-options v-if="p.status !== 'boarded'" side="end">
                <ion-item-option color="medium" @click="passagerAAnnuler = p">
                  <span class="px-1 text-xs font-semibold">Annuler</span>
                </ion-item-option>
                <ion-item-option
                  v-if="p.amount_due > 0"
                  color="warning"
                  :disabled="encaissementEnCours === p.reservation_id"
                  @click="demanderEncaissement(p, false)"
                >
                  <span class="px-1 text-xs font-semibold">Encaisser</span>
                </ion-item-option>
                <ion-item-option
                  color="primary"
                  :disabled="encaissementEnCours === p.reservation_id"
                  @click="demanderEncaissement(p, true)"
                >
                  <span class="px-1 text-center text-xs font-semibold leading-tight">
                    <template v-if="p.amount_due > 0">Encaisser et<br /></template>embarquer
                  </span>
                </ion-item-option>
              </ion-item-options>
            </ion-item-sliding>
          </ion-list>

          <p v-if="passagersRestants > 0" class="mt-3 text-center text-xs text-encre-500">
            Glissez une ligne vers la gauche pour encaisser, embarquer ou annuler.
          </p>
        </section>

        <!-- Colis chargés sur ce départ -->
        <section v-if="manifest.parcels?.length" class="px-2.5 pb-4">
          <span class="lab mb-2 px-1">Colis à bord · {{ manifest.parcels.length }}</span>
          <div class="liste">
            <div v-for="colis in manifest.parcels" :key="colis.parcel_id" class="p-3">
              <div class="mb-1 flex items-center justify-between gap-2">
                <span class="num text-xs font-semibold">{{ colis.tracking_number }}</span>
                <StatusPill :statut="colis.status" type="colis" />
              </div>
              <p class="truncate text-sm">
                {{ colis.sender_name }}
                <span class="text-encre-500">→</span>
                {{ colis.receiver_name }}
              </p>
              <p class="num mt-0.5 text-xs text-encre-500">
                {{ formaterTelephone(colis.receiver_phone) }} · {{ colis.weight_kg }} kg · {{ formatPrix(colis.price) }} Ar
              </p>
            </div>
          </div>
        </section>
      </template>
    </ion-content>

    <!-- Le total ne bouge plus, quelle que soit la position dans la liste -->
    <ion-footer v-if="manifest" class="ion-no-border border-t border-encre-300 bg-white">
      <div class="flex items-center justify-between px-3.5 py-2.5">
        <span class="lab">Total restant · {{ passagersRestants }} passagers</span>
        <span class="num text-[1.0625rem] font-semibold text-ocre-600">
          {{ formatPrix(manifest.summary.total_remaining_to_collect) }} Ar
        </span>
      </div>
    </ion-footer>

    <ChoixPaiement
      :montant="aEncaisser?.passager.amount_due || 0"
      @choisi="(moyen) => encaisser(aEncaisser.passager, aEncaisser.embarquer, moyen)"
      @ferme="aEncaisser = null"
    />
    <ion-alert
      :is-open="!!etapeAConfirmer"
      :header="etapeAConfirmer?.action"
      :message="etapeAConfirmer?.effet"
      :buttons="boutonsEtape"
      @did-dismiss="etapeAConfirmer = null"
    />
    <ion-alert
      :is-open="!!passagerAAnnuler"
      :header="`Annuler la place ${passagerAAnnuler?.seat_number} ?`"
      :message="
        passagerAAnnuler?.amount_paid > 0
          ? `${passagerAAnnuler.passenger_name} a payé ${formatPrix(passagerAAnnuler.amount_paid)} Ar, à lui rendre.`
          : `${passagerAAnnuler?.passenger_name} n’a encore rien payé.`
      "
      :buttons="boutonsAnnulation"
      @did-dismiss="passagerAAnnuler = null"
    />

    <ion-toast
      :is-open="!!message"
      :message="message"
      :color="messageCouleur"
      :duration="3000"
      position="top"
      @did-dismiss="message = ''"
    />
  </ion-page>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useRoute } from 'vue-router'
import {
  IonPage,
  IonContent,
  IonFooter,
  IonList,
  IonItem,
  IonItemSliding,
  IonItemOptions,
  IonItemOption,
  IonSearchbar,
  IonSpinner,
  IonToast,
  IonAlert,
  onIonViewWillEnter,
} from '@ionic/vue'
import AppHeader from '../../components/AppHeader.vue'
import ChoixPaiement from '../../components/ChoixPaiement.vue'
import ScanBillet from '../../components/ScanBillet.vue'
import SplitBar from '../../components/SplitBar.vue'
import StatusPill from '../../components/StatusPill.vue'
import { useTripsStore } from '../../stores/trips'
import { useBookingsStore } from '../../stores/bookings'
import { formaterTelephone } from '../../services/telephone'

const route = useRoute()
const tripsStore = useTripsStore()
const bookingsStore = useBookingsStore()

const recherche = ref('')
const scanOuvert = ref(false)
const message = ref('')
const messageCouleur = ref('primary')
const encaissementEnCours = ref(null)

// À chaque retour sur l'écran, pas seulement au premier : Ionic garde la page en
// mémoire pendant la vente d'une place.
onIonViewWillEnter(loadManifest)

async function loadManifest() {
  await tripsStore.fetchManifest(route.params.id)
}

const manifest = computed(() => tripsStore.manifest)

const heureDepart = computed(() => {
  const t = manifest.value?.trip?.departure_time
  if (!t) return ''
  return new Date(t).toLocaleTimeString('fr-FR', { hour: '2-digit', minute: '2-digit' })
})

const sousTitre = computed(() => {
  const t = manifest.value?.trip
  if (!t) return ''
  const quai = t.notes ? ` · ${t.notes}` : ''
  return `${t.departure_city} → ${t.arrival_city}${quai}`
})

const passagersRestants = computed(
  () => manifest.value?.passengers?.filter((p) => p.status !== 'boarded').length || 0,
)

const resteAEmbarquer = computed(() => passagersRestants.value)

const passagersFiltres = computed(() => {
  const liste = manifest.value?.passengers || []
  const q = recherche.value.trim().toLowerCase()
  if (!q) return liste
  return liste.filter(
    (p) =>
      String(p.seat_number).toLowerCase() === q ||
      p.passenger_name?.toLowerCase().includes(q) ||
      p.booking_code?.toLowerCase().includes(q),
  )
})

const aEncaisser = ref(null)

function demanderEncaissement(passager, embarquer) {
  if (passager.amount_due > 0) aEncaisser.value = { passager, embarquer }
  else encaisser(passager, embarquer)
}

async function encaisser(passager, embarquer, paymentMethod) {
  encaissementEnCours.value = passager.reservation_id
  try {
    await bookingsStore.encaisserAuGuichet(passager.reservation_id, { embarquer, paymentMethod })
    await loadManifest()
    messageCouleur.value = 'primary'
    const faits = []
    if (passager.amount_due > 0) faits.push(`${formatPrix(passager.amount_due)} Ar encaissés`)
    if (embarquer) faits.push(`place ${passager.seat_number} à bord`)
    message.value = faits.join(' · ')
  } catch (err) {
    // L'erreur s'affiche dans l'application, pas dans une alerte native
    // bloquante au milieu d'une file d'attente.
    messageCouleur.value = 'danger'
    message.value = err.response?.data?.error || "L'encaissement a échoué. Réessayez."
  } finally {
    encaissementEnCours.value = null
  }
}

async function annuler(passager) {
  try {
    const data = await bookingsStore.cancelBooking(passager.reservation_id)
    await loadManifest()
    messageCouleur.value = 'primary'
    message.value = data.refund_amount
      ? `Billet annulé · ${formatPrix(data.refund_amount)} Ar à rendre au passager`
      : 'Billet annulé, la place est de nouveau en vente.'
  } catch (err) {
    messageCouleur.value = 'danger'
    message.value = err.response?.data?.error || "L'annulation a échoué. Réessayez."
  }
}

const ETAPES = {
  scheduled: { statut: 'boarding', action: 'Ouvrir l’embarquement', effet: 'La vente reste ouverte jusqu’au départ.' },
  boarding: { statut: 'in_transit', action: 'Départ parti', effet: 'La vente sera fermée.' },
  in_transit: { statut: 'completed', action: 'Voyage terminé', effet: 'Le véhicule sera de nouveau disponible.' },
}
const etapeSuivante = computed(() => ETAPES[manifest.value?.trip?.status] || null)
const etapeAConfirmer = ref(null)
const passagerAAnnuler = ref(null)

const boutonsEtape = [
  { text: 'Retour', role: 'cancel' },
  { text: 'Confirmer', handler: () => avancer(etapeAConfirmer.value) },
]
const boutonsAnnulation = [
  { text: 'Garder le billet', role: 'cancel' },
  { text: 'Annuler le billet', role: 'destructive', handler: () => annuler(passagerAAnnuler.value) },
]

async function avancer(etape) {
  try {
    await tripsStore.changerStatut(manifest.value.trip.id, etape.statut)
  } catch (err) {
    messageCouleur.value = 'danger'
    message.value = err.response?.data?.error || 'Le changement a échoué. Réessayez.'
  }
}

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>

<style scoped>
.btn-scan-entete {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-width: 44px;
  min-height: 44px;
  border-radius: var(--radius-controle);
  color: var(--color-encre-700);
}
.btn-scan-entete:active {
  background: var(--color-encre-100);
}

.ligne-passager {
  --background: #ffffff;
  --border-radius: 8px;
  --padding-start: 0.8125rem;
  --inner-padding-end: 0.8125rem;
  --min-height: 0;
  border: 1px solid var(--color-encre-200, #d6dcd7);
  border-radius: 8px;
}

/* Les passagers déjà à bord restent visibles : c'est ce qui permet de
   compter les présents avant le départ. */
.ligne-passager.est-a-bord {
  --background: #dde9e4;
  border-color: #dde9e4;
}

.guichet-recherche {
  --background: #e7ebe6;
  --border-radius: 6px;
  --box-shadow: none;
  --placeholder-color: #6b7873;
  padding: 0;
}
</style>
