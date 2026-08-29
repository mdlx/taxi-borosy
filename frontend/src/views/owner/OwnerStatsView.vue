<template>
  <ion-page>
    <ion-content>
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-6">
        <div>
          <h1 class="text-2xl font-black text-slate-900 tracking-tight">Rapports & Revenus Flotte</h1>
          <p class="text-xs text-slate-500">Aperçu financier et performances de vos véhicules en exploitation</p>
        </div>

        <!-- Top KPI Cards -->
        <div v-if="stats" class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          <div class="bg-white p-5 rounded-3xl border border-slate-200 shadow-xs">
            <span class="text-xs font-bold text-slate-400 uppercase tracking-wider">Revenus Encaissés</span>
            <p class="text-2xl font-black text-emerald-600 mt-1">
              {{ Math.round(stats.revenue_earned).toLocaleString('fr-FR') }} Ar
            </p>
            <span class="text-[10px] text-slate-400 mt-1 block">Acomptes 30% + Soldes réglés</span>
          </div>

          <div class="bg-white p-5 rounded-3xl border border-slate-200 shadow-xs">
            <span class="text-xs font-bold text-slate-400 uppercase tracking-wider">Soldes en attente (70%)</span>
            <p class="text-2xl font-black text-amber-600 mt-1">
              {{ Math.round(stats.pending_revenue).toLocaleString('fr-FR') }} Ar
            </p>
            <span class="text-[10px] text-slate-400 mt-1 block">À encaisser au quai d'embarquement</span>
          </div>

          <div class="bg-white p-5 rounded-3xl border border-slate-200 shadow-xs">
            <span class="text-xs font-bold text-slate-400 uppercase tracking-wider">Passagers Transportés</span>
            <p class="text-2xl font-black text-slate-900 mt-1">{{ stats.passengers_count }}</p>
            <span class="text-[10px] text-slate-400 mt-1 block">{{ stats.boarded_count }} passagers embarqués</span>
          </div>

          <div class="bg-white p-5 rounded-3xl border border-slate-200 shadow-xs">
            <span class="text-xs font-bold text-slate-400 uppercase tracking-wider">Véhicules Actifs</span>
            <p class="text-2xl font-black text-slate-900 mt-1">{{ stats.vehicles_count }}</p>
            <span class="text-[10px] text-slate-400 mt-1 block">{{ stats.trips_count }} départs programmés</span>
          </div>
        </div>

        <!-- Breakdown by vehicle -->
        <div v-if="stats && stats.vehicles_list" class="bg-white rounded-3xl border border-slate-200 p-6 shadow-xs space-y-4">
          <h3 class="text-base font-black text-slate-900">Performance détaillée par véhicule</h3>

          <div class="divide-y divide-slate-100">
            <div
              v-for="v in stats.vehicles_list"
              :key="v.id"
              class="py-4 flex flex-col sm:flex-row sm:items-center justify-between gap-4"
            >
              <div class="flex items-center gap-3">
                <span class="w-10 h-10 rounded-xl bg-amber-50 text-amber-800 flex items-center justify-center font-bold text-sm">
                  🚐
                </span>
                <div>
                  <h4 class="font-bold text-slate-900 text-sm">{{ v.brand_model }}</h4>
                  <p class="text-xs font-mono text-slate-400">{{ v.registration_number }} • {{ v.total_seats }} places</p>
                </div>
              </div>

              <div class="flex items-center gap-6 text-xs text-right">
                <div>
                  <p class="text-slate-400">Voyages</p>
                  <p class="font-bold text-slate-900">{{ v.trips_count }} départs</p>
                </div>
                <div>
                  <p class="text-slate-400">Passagers</p>
                  <p class="font-bold text-slate-900">{{ v.passengers_count }} réservés</p>
                </div>
                <div>
                  <p class="text-slate-400">Recettes</p>
                  <p class="font-black text-emerald-600 text-sm">{{ Math.round(v.revenue).toLocaleString('fr-FR') }} Ar</p>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { IonPage, IonContent } from '@ionic/vue'
import { ref, onMounted } from 'vue'
import apiClient from '../../services/api'

const stats = ref(null)

onMounted(async () => {
  try {
    const res = await apiClient.get('/stats/overview')
    stats.value = res.data
  } catch (err) {
    console.error(err)
  }
})
</script>
