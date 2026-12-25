<template>
  <ion-page>
    <AppHeader :titre="titre" :sous-titre="sousTitre" back-href="/owner/trips" />

    <ion-content>
      <div v-if="!manifest" class="p-6 text-center">
        <ion-spinner name="crescent" class="text-vetiver-600" />
      </div>

      <template v-else>
        <section class="border-b border-encre-200 bg-white px-3.5 py-3.5">
          <span class="lab">Recette de ce départ</span>
          <div class="num text-[1.625rem] font-semibold leading-tight tracking-tight">
            {{ formatPrix(manifest.summary.total_collected) }}
          </div>
          <SplitBar
            :paye="manifest.summary.total_collected"
            :total="manifest.summary.total_revenue_expected"
            class="mt-3"
            taille="epais"
            libelle-paye="Encaissé ·"
            libelle-restant="Attendu au guichet ·"
          />
        </section>

        <div class="grid grid-cols-2 border-b border-encre-200 bg-white">
          <div class="border-r border-encre-200 px-3.5 py-3">
            <span class="lab">Occupation</span>
            <b class="num block text-lg font-semibold">
              {{ manifest.summary.reserved_seats }}/{{ manifest.summary.total_seats }}
            </b>
          </div>
          <div class="px-3.5 py-3">
            <span class="lab">Embarqués</span>
            <b class="num block text-lg font-semibold">{{ manifest.summary.boarded_count }}</b>
          </div>
        </div>

        <div class="px-3.5 py-2"><span class="lab">Passagers</span></div>

        <div class="liste mx-2.5 mb-4">
          <div v-for="p in manifest.passengers" :key="p.reservation_id" class="flex items-center gap-3 p-3">
            <span class="num w-6 shrink-0 text-base font-semibold">
              {{ String(p.seat_number).padStart(2, '0') }}
            </span>
            <span class="min-w-0 flex-1">
              <b class="block truncate text-sm font-semibold">{{ p.passenger_name }}</b>
              <span class="num block truncate text-xs text-encre-500">{{ formaterTelephone(p.passenger_phone) }}</span>
            </span>
            <StatusPill :statut="p.status" type="reservation" />
          </div>
        </div>
      </template>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { computed } from 'vue'
import { useRoute } from 'vue-router'
import { IonPage, IonContent, IonSpinner, onIonViewWillEnter } from '@ionic/vue'
import AppHeader from '../../components/AppHeader.vue'
import SplitBar from '../../components/SplitBar.vue'
import StatusPill from '../../components/StatusPill.vue'
import { useTripsStore } from '../../stores/trips'
import { formaterTelephone } from '../../services/telephone'

const route = useRoute()
const tripsStore = useTripsStore()

onIonViewWillEnter(() => tripsStore.fetchManifest(route.params.id))

const manifest = computed(() => tripsStore.manifest)

const titre = computed(() => {
  const t = manifest.value?.trip
  if (!t) return 'Manifeste'
  const heure = new Date(t.departure_time).toLocaleTimeString('fr-FR', {
    hour: '2-digit',
    minute: '2-digit',
  })
  return `Départ ${heure}`
})

const sousTitre = computed(() => {
  const t = manifest.value?.trip
  if (!t) return ''
  return `${t.departure_city} → ${t.arrival_city} · ${t.vehicle?.registration_number}`
})

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>
