<template>
  <ion-page>
    <AppHeader titre="Mes billets" :sous-titre="sousTitre" demo />

    <ion-content>
      <ion-refresher slot="fixed" @ion-refresh="rafraichir">
        <ion-refresher-content />
      </ion-refresher>

      <div v-if="bookingsStore.loading && !billets.length" class="p-6 text-center">
        <ion-spinner name="crescent" class="text-vetiver-600" />
      </div>

      <div v-else-if="billets.length === 0" class="px-6 py-12 text-center">
        <p class="text-sm font-semibold">Aucun billet pour le moment</p>
        <p class="mt-1 text-xs text-encre-500">
          Réservez une place avec 30 % d’acompte, le solde se règle à la gare.
        </p>
        <router-link to="/search" class="btn-primaire btn-sm mt-4">Trouver un départ</router-link>
      </div>

      <div v-else class="flex flex-col gap-3 p-3">
        <!-- Le billet est un objet à présenter au contrôle : talon en
             pointillés, QR à taille utile, code en mono. -->
        <article
          v-for="b in billets"
          :key="b.id"
          class="carte overflow-hidden"
          :class="estPasse(b) ? 'opacity-60' : ''"
        >
          <div class="border-b border-dashed border-encre-300 p-3.5">
            <div class="mb-2.5 flex items-center justify-between gap-2">
              <StatusPill :statut="b.status" type="reservation" />
              <span class="num text-xs text-encre-500">{{ formatDate(b.trip?.departure_time) }}</span>
            </div>

            <h2 class="text-base">
              {{ abreger(b.trip?.departure_city) }} → {{ abreger(b.trip?.arrival_city) }}
            </h2>
            <p class="num mt-0.5 text-xs text-encre-500">
              {{ b.trip?.vehicle || b.trip?.vehicle_registration || 'Véhicule à confirmer' }}
            </p>

            <SplitBar
              :paye="b.deposit_amount"
              :total="b.deposit_amount + b.remaining_amount"
              class="mt-3"
              taille="fin"
              libelle-paye="Acompte réglé ·"
              libelle-restant="À préparer ·"
            />
          </div>

          <div class="flex items-center gap-3.5 bg-encre-100 p-3.5">
            <div class="min-w-0 flex-1">
              <span class="lab">Place</span>
              <span class="num block text-2xl font-semibold leading-none">
                {{ String(b.seat_number).padStart(2, '0') }}
              </span>
              <span class="num mt-1 block text-xs">{{ b.booking_code }}</span>
            </div>
            <qrcode-vue
              v-if="!estPasse(b)"
              :value="b.booking_code"
              :size="76"
              level="M"
              class="shrink-0 rounded bg-white p-1"
            />
          </div>
        </article>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { computed, onMounted } from 'vue'
import {
  IonPage,
  IonContent,
  IonSpinner,
  IonRefresher,
  IonRefresherContent,
} from '@ionic/vue'
import QrcodeVue from 'qrcode.vue'
import AppHeader from '../../components/AppHeader.vue'
import SplitBar from '../../components/SplitBar.vue'
import StatusPill from '../../components/StatusPill.vue'
import { useBookingsStore } from '../../stores/bookings'

const bookingsStore = useBookingsStore()

onMounted(() => bookingsStore.fetchMyBookings())

async function rafraichir(event) {
  await bookingsStore.fetchMyBookings()
  event.target.complete()
}

// Les billets à venir d'abord : un billet passé reste consultable sans
// encombrer ceux qui servent encore.
const billets = computed(() =>
  [...(bookingsStore.myBookings || [])].sort((a, b) => {
    const passeA = estPasse(a) ? 1 : 0
    const passeB = estPasse(b) ? 1 : 0
    if (passeA !== passeB) return passeA - passeB
    return new Date(a.trip?.departure_time || 0) - new Date(b.trip?.departure_time || 0)
  }),
)

const sousTitre = computed(() => {
  const actifs = billets.value.filter((b) => !estPasse(b)).length
  if (!billets.value.length) return ''
  return `${actifs} à venir sur ${billets.value.length}`
})

function estPasse(b) {
  return ['completed', 'cancelled'].includes(b.status)
}

function abreger(ville) {
  return ville === 'Antananarivo' ? 'Tana' : ville
}

function formatDate(dt) {
  if (!dt) return ''
  return new Date(dt).toLocaleString('fr-FR', {
    day: 'numeric',
    month: 'short',
    hour: '2-digit',
    minute: '2-digit',
  })
}
</script>
