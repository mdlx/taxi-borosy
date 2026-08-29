<template>
  <ion-page>
    <ion-content>
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-6">
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div>
            <h1 class="text-2xl font-black text-slate-900 tracking-tight">Tableau de bord Général — Chef de Gare / Coopérative</h1>
            <p class="text-xs text-slate-500">Supervision en direct des départs, passagers, encaissements et fret</p>
          </div>

          <div class="flex gap-2">
            <router-link
              to="/manager/schedule"
              class="px-4 py-2 bg-indigo-600 hover:bg-indigo-700 text-white font-bold rounded-xl text-xs shadow transition flex items-center gap-1.5"
            >
              <span>➕</span> Programmer un départ
            </router-link>
            <router-link
              to="/manager/parcels"
              class="px-4 py-2 bg-slate-900 hover:bg-slate-800 text-white font-bold rounded-xl text-xs shadow transition flex items-center gap-1.5"
            >
              <span>📦</span> Guichet Colis
            </router-link>
          </div>
        </div>

        <!-- KPI Cards Grid -->
        <div v-if="stats" class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          <div class="bg-white p-5 rounded-3xl border border-slate-200 shadow-xs">
            <span class="text-xs font-bold text-slate-400 uppercase tracking-wider">Acomptes 30% Encaissés</span>
            <p class="text-2xl font-black text-emerald-600 mt-1">
              {{ Math.round(stats.finance?.deposit_collected || 0).toLocaleString('fr-FR') }} Ar
            </p>
            <span class="text-[10px] text-slate-400 mt-1 block">Payés en ligne (Mobile Money)</span>
          </div>

          <div class="bg-white p-5 rounded-3xl border border-slate-200 shadow-xs">
            <span class="text-xs font-bold text-slate-400 uppercase tracking-wider">Soldes 70% à Encaisser</span>
            <p class="text-2xl font-black text-amber-600 mt-1">
              {{ Math.round(stats.finance?.remaining_to_collect || 0).toLocaleString('fr-FR') }} Ar
            </p>
            <span class="text-[10px] text-slate-400 mt-1 block">Au guichet lors de l'embarquement</span>
          </div>

          <div class="bg-white p-5 rounded-3xl border border-slate-200 shadow-xs">
            <span class="text-xs font-bold text-slate-400 uppercase tracking-wider">Passagers (Total / Embarqués)</span>
            <p class="text-2xl font-black text-slate-900 mt-1">
              {{ stats.passengers?.total || 0 }} <span class="text-sm font-normal text-slate-400">/ {{ stats.passengers?.boarded || 0 }} à bord</span>
            </p>
            <span class="text-[10px] text-slate-400 mt-1 block">{{ stats.trips?.total || 0 }} départs actifs</span>
          </div>

          <div class="bg-white p-5 rounded-3xl border border-slate-200 shadow-xs">
            <span class="text-xs font-bold text-slate-400 uppercase tracking-wider">Fret & Colis</span>
            <p class="text-2xl font-black text-indigo-600 mt-1">
              {{ stats.parcels?.total || 0 }} colis
            </p>
            <span class="text-[10px] text-slate-400 mt-1 block">Recettes fret : {{ Math.round(stats.finance?.parcels_revenue || 0).toLocaleString('fr-FR') }} Ar</span>
          </div>
        </div>

        <!-- Quick Navigation Panels -->
        <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
          <div class="bg-white rounded-3xl border border-slate-200 p-6 shadow-xs space-y-4">
            <div class="flex items-center justify-between">
              <h3 class="font-black text-slate-900 text-base flex items-center gap-2">
                <span>📋</span> Gestion des Départs & Guichet
              </h3>
              <router-link to="/manager/trip-board" class="text-xs font-bold text-indigo-600 hover:text-indigo-700">
                Voir tout →
              </router-link>
            </div>
            <p class="text-xs text-slate-500">
              Accédez au manifeste de chaque voyage pour pointer les passagers et encaisser le solde restant de 70%.
            </p>
            <router-link
              to="/manager/trip-board"
              class="block text-center py-2.5 bg-slate-50 hover:bg-slate-100 font-bold text-xs text-slate-800 rounded-xl border border-slate-200 transition"
            >
              Ouvrir le tableau des départs & manifestes
            </router-link>
          </div>

          <div class="bg-white rounded-3xl border border-slate-200 p-6 shadow-xs space-y-4">
            <div class="flex items-center justify-between">
              <h3 class="font-black text-slate-900 text-base flex items-center gap-2">
                <span>📦</span> Guichet Colis & Fret
              </h3>
              <router-link to="/manager/parcels" class="text-xs font-bold text-indigo-600 hover:text-indigo-700">
                Gérer →
              </router-link>
            </div>
            <p class="text-xs text-slate-500">
              Enregistrez les colis apportés par les clients au guichet, assignez-les aux départs et mettez à jour leur statut.
            </p>
            <router-link
              to="/manager/parcels"
              class="block text-center py-2.5 bg-slate-50 hover:bg-slate-100 font-bold text-xs text-slate-800 rounded-xl border border-slate-200 transition"
            >
              Accéder au comptoir d'expédition de colis
            </router-link>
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
