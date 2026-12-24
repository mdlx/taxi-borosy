<template>
  <ion-page>
    <AppHeader titre="Aujourd’hui" :sous-titre="sousTitre" demo>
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

    <ScanBillet v-model:ouvert="scanOuvert" @encaisse="rafraichirApresScan" />

    <ion-content>
      <ion-refresher slot="fixed" @ion-refresh="rafraichir">
        <ion-refresher-content />
      </ion-refresher>

      <div v-if="!stats" class="p-6 text-center">
        <ion-spinner name="crescent" class="text-vetiver-600" />
      </div>

      <template v-else>
        <!-- La mesure qui commande le travail du guichet, en tête -->
        <section class="border-b border-encre-200 bg-white px-3.5 py-3.5">
          <span class="lab">Encaissé à ce jour</span>
          <div class="num text-[1.75rem] font-semibold leading-tight tracking-tight">
            {{ formatPrix(stats.finance?.total_collected) }}
          </div>
          <SplitBar
            :paye="stats.finance?.total_collected || 0"
            :total="(stats.finance?.total_collected || 0) + (stats.finance?.remaining_to_collect || 0)"
            class="mt-3"
            taille="epais"
            libelle-paye="Rentré ·"
            libelle-restant="Attendu au guichet ·"
          />
        </section>

        <div class="grid grid-cols-2 border-b border-encre-200 bg-white">
          <div class="border-r border-encre-200 px-3.5 py-3">
            <span class="lab">Passagers</span>
            <b class="num block text-xl font-semibold leading-tight">
              {{ stats.passengers?.total || 0 }}
              <span class="text-sm font-normal text-encre-500">/ {{ stats.passengers?.boarded || 0 }} à bord</span>
            </b>
            <span class="block text-xs text-encre-500">
              {{ attendusAuGuichet }} attendus au guichet
            </span>
          </div>
          <div class="px-3.5 py-3">
            <span class="lab">Colis</span>
            <b class="num block text-xl font-semibold leading-tight">{{ stats.parcels?.total || 0 }}</b>
            <span class="block text-xs text-encre-500">
              {{ stats.parcels?.in_transit || 0 }} en circulation
            </span>
          </div>
        </div>

        <!-- Les deux panneaux qui ne faisaient que renvoyer vers la navigation
             cèdent la place aux départs, avec action directe. -->
        <div class="flex items-center justify-between px-3.5 py-2">
          <span class="lab">Prochains départs</span>
          <router-link to="/manager/trip-board" class="lien-inline text-xs font-semibold text-vetiver-600">
            Tout voir
          </router-link>
        </div>

        <p v-if="prochainsDeparts.length === 0" class="px-6 pb-8 text-center text-sm text-encre-500">
          Aucun départ programmé aujourd’hui.
        </p>

        <div v-else class="liste mx-2.5 mb-4">
          <DepartureItem
            v-for="t in prochainsDeparts"
            :key="t.id"
            :trip="t"
            :surligne="t.status === 'boarding'"
            :lien="`/manager/manifest/${t.id}`"
          >
            <div class="mt-2 flex items-center justify-end">
              <span :class="t.status === 'boarding' ? 'btn-primaire btn-sm' : 'btn-secondaire btn-sm'">
                {{ t.status === 'boarding' ? 'Ouvrir le guichet' : 'Manifeste' }}
              </span>
            </div>
          </DepartureItem>
        </div>
      </template>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { ref, computed } from 'vue'
import { IonPage, IonContent, IonSpinner, IonRefresher, IonRefresherContent, onIonViewWillEnter } from '@ionic/vue'
import AppHeader from '../../components/AppHeader.vue'
import ScanBillet from '../../components/ScanBillet.vue'
import SplitBar from '../../components/SplitBar.vue'
import DepartureItem from '../../components/DepartureItem.vue'
import apiClient from '../../services/api'
import { useTripsStore } from '../../stores/trips'

const tripsStore = useTripsStore()
const stats = ref(null)
const scanOuvert = ref(false)

onIonViewWillEnter(charger)

async function charger() {
  const [reponse] = await Promise.all([apiClient.get('/stats/overview'), tripsStore.fetchTrips()])
  stats.value = reponse.data
}

async function rafraichir(event) {
  await charger()
  event.target.complete()
}

// Un encaissement au scanner change la recette du jour et le nombre à bord :
// le tableau doit le refléter sans que le chef de gare tire pour rafraîchir.
async function rafraichirApresScan() {
  await charger()
}

const attendusAuGuichet = computed(
  () => (stats.value?.passengers?.total || 0) - (stats.value?.passengers?.boarded || 0),
)

const prochainsDeparts = computed(() =>
  [...tripsStore.trips]
    .filter((t) => !['cancelled', 'completed'].includes(t.status))
    .sort((a, b) => {
      if (a.status === 'boarding' && b.status !== 'boarding') return -1
      if (b.status === 'boarding' && a.status !== 'boarding') return 1
      return new Date(a.departure_time) - new Date(b.departure_time)
    })
    .slice(0, 4),
)

const sousTitre = computed(() => {
  const n = tripsStore.trips.length
  return `${n} départ${n > 1 ? 's' : ''} · ${new Date().toLocaleDateString('fr-FR', { day: 'numeric', month: 'long' })}`
})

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
</style>
