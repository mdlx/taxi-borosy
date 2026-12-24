<template>
  <ion-page>
    <AppHeader titre="Recettes" :sous-titre="sousTitre" demo />

    <ion-content>
      <div v-if="!stats" class="p-6 text-center">
        <ion-spinner name="crescent" class="text-vetiver-600" />
      </div>

      <template v-else>
        <!-- Un chiffre seul ne répond pas à « est-ce que ça monte ? ».
             La recette et sa part encaissée passent en tête. -->
        <section class="border-b border-encre-200 bg-white px-3.5 py-3.5">
          <span class="lab">Recette encaissée</span>
          <div class="num text-[1.75rem] font-semibold leading-tight tracking-tight">
            {{ formatPrix(stats.revenue_earned) }}
          </div>
          <p class="mt-0.5 text-xs text-encre-500">ariary encaissés au guichet</p>
          <SplitBar
            :paye="stats.revenue_earned || 0"
            :total="(stats.revenue_earned || 0) + (stats.pending_revenue || 0)"
            class="mt-3"
            taille="epais"
            libelle-paye="Rentré ·"
            libelle-restant="Attendu à la gare ·"
          />
        </section>

        <div class="grid grid-cols-3 border-b border-encre-200 bg-white">
          <div class="border-r border-encre-200 px-3 py-3">
            <span class="lab">Véhicules</span>
            <b class="num block text-lg font-semibold">{{ stats.vehicles_count || 0 }}</b>
          </div>
          <div class="border-r border-encre-200 px-3 py-3">
            <span class="lab">Départs</span>
            <b class="num block text-lg font-semibold">{{ stats.trips_count || 0 }}</b>
          </div>
          <div class="px-3 py-3">
            <span class="lab">Passagers</span>
            <b class="num block text-lg font-semibold">
              {{ stats.passengers_count || 0 }}
              <span class="text-xs font-normal text-encre-500">/ {{ stats.boarded_count || 0 }}</span>
            </b>
          </div>
        </div>

        <div class="px-3.5 py-2"><span class="lab">Par véhicule</span></div>

        <div class="liste mx-2.5 mb-4">
          <div v-for="v in vehiculesTries" :key="v.id" class="p-3">
            <div class="flex items-baseline justify-between gap-2">
              <b class="truncate text-sm font-semibold">{{ v.brand_model }}</b>
              <span class="num shrink-0 text-sm font-semibold">{{ formatPrix(v.revenue) }}</span>
            </div>
            <div class="mt-1.5 flex items-center gap-3">
              <span class="num shrink-0 text-xs text-encre-500">
                {{ v.registration_number }} · {{ v.trips_count }} départs
              </span>
              <OccupancyGauge
                :occupees="v.passengers_count"
                :total="v.trips_count * v.total_seats || v.total_seats"
                class="ml-auto max-w-[110px]"
              />
            </div>
          </div>
        </div>
      </template>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { ref, computed } from 'vue'
import { IonPage, IonContent, IonSpinner, onIonViewWillEnter } from '@ionic/vue'
import AppHeader from '../../components/AppHeader.vue'
import SplitBar from '../../components/SplitBar.vue'
import OccupancyGauge from '../../components/OccupancyGauge.vue'
import apiClient from '../../services/api'

const stats = ref(null)

onIonViewWillEnter(async () => {
  const reponse = await apiClient.get('/stats/overview')
  stats.value = reponse.data
})

// Le détail par véhicule se compare d'un balayage vertical : la meilleure
// recette d'abord.
const vehiculesTries = computed(() =>
  [...(stats.value?.vehicles_list || [])].sort((a, b) => (b.revenue || 0) - (a.revenue || 0)),
)

const sousTitre = computed(() => {
  if (!stats.value) return ''
  return `${stats.value.vehicles_count || 0} véhicules · ${stats.value.trips_count || 0} départs`
})

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>
