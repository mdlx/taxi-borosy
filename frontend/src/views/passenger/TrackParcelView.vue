<template>
  <ion-page>
    <ion-content>
      <div class="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-6">
        <div class="text-center max-w-xl mx-auto space-y-2">
          <span class="text-3xl">📦</span>
          <h1 class="text-2xl sm:text-3xl font-black text-slate-900 tracking-tight">Suivi de Colis & Fret</h1>
          <p class="text-xs text-slate-500">
            Entrez le numéro de suivi délivré lors de l'enregistrement de votre colis au guichet pour connaître sa position en temps réel.
          </p>
        </div>

        <!-- Search Input -->
        <div class="max-w-md mx-auto bg-white p-2 rounded-2xl border border-slate-200 shadow-md flex items-center gap-2">
          <input
            v-model="trackingCode"
            placeholder="ex: COLIS-TANA-TOAM-001"
            @keyup.enter="searchParcel"
            class="flex-1 px-4 py-2 text-sm font-mono uppercase font-bold focus:outline-none"
          />
          <button
            @click="searchParcel"
            :disabled="parcelsStore.loading || !trackingCode"
            class="px-5 py-2.5 bg-amber-500 hover:bg-amber-600 text-white font-bold rounded-xl text-xs transition disabled:opacity-50 flex items-center gap-1.5"
          >
            <span>{{ parcelsStore.loading ? 'Recherche...' : 'Suivre' }}</span>
            <span>→</span>
          </button>
        </div>

        <!-- Sample Quick Tracking Chips for fast test -->
        <div class="text-center text-xs text-slate-400 space-x-2">
          <span>Exemples de codes :</span>
          <button @click="fillSample('COLIS-TANA-TOAM-001')" class="underline hover:text-amber-600">COLIS-TANA-TOAM-001</button>
          <span>•</span>
          <button @click="fillSample('COLIS-TANA-MAHA-002')" class="underline hover:text-amber-600">COLIS-TANA-MAHA-002</button>
        </div>

        <!-- Error Alert -->
        <div v-if="parcelsStore.error" class="max-w-md mx-auto p-4 bg-rose-50 border border-rose-200 rounded-2xl text-center text-xs font-bold text-rose-700">
          {{ parcelsStore.error }}
        </div>

        <!-- Parcel Result Timeline -->
        <ParcelTracker v-if="parcelsStore.trackedParcel" :parcel="parcelsStore.trackedParcel" />
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { IonPage, IonContent } from '@ionic/vue'
import { ref } from 'vue'
import { useParcelsStore } from '../../stores/parcels'
import ParcelTracker from '../../components/ParcelTracker.vue'

const parcelsStore = useParcelsStore()
const trackingCode = ref('')

async function searchParcel() {
  if (!trackingCode.value) return
  await parcelsStore.trackParcel(trackingCode.value.trim().toUpperCase())
}

function fillSample(code) {
  trackingCode.value = code
  searchParcel()
}
</script>
