<template>
  <ion-page>
    <AppHeader titre="Suivi de colis" demo />

    <ion-content>
      <div class="border-b border-encre-200 bg-white p-3.5">
        <form class="flex gap-2" @submit.prevent="chercher">
          <input
            v-model="code"
            class="champ num min-w-0 flex-1"
            :class="parcelsStore.error ? 'champ-erreur' : ''"
            placeholder="COLIS-TANA-TOAM-001"
            autocapitalize="characters"
            spellcheck="false"
          />
          <button type="submit" class="btn-primaire shrink-0" :disabled="!code.trim()">
            Suivre
          </button>
        </form>
        <p v-if="parcelsStore.error" class="erreur">
          Aucun colis pour ce numéro. Vérifiez le récépissé du guichet.
        </p>
        <p v-else class="aide">Le numéro figure sur le récépissé remis au dépôt.</p>
      </div>

      <div v-if="parcelsStore.trackedParcel" class="p-3.5">
        <ParcelTracker :parcel="parcelsStore.trackedParcel" />
      </div>

      <div v-else-if="!parcelsStore.loading" class="px-6 py-10 text-center">
        <p class="text-sm text-encre-500">Entrez un numéro pour suivre un colis.</p>
        <div v-if="DEMO_ACTIVE" class="mt-3 flex flex-wrap justify-center gap-2">
          <button
            v-for="exemple in EXEMPLES"
            :key="exemple"
            type="button"
            class="btn-secondaire num"
            @click="remplir(exemple)"
          >
            {{ exemple }}
          </button>
        </div>
      </div>

      <div v-else class="p-6 text-center">
        <ion-spinner name="crescent" class="text-vetiver-600" />
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { ref } from 'vue'
import { IonPage, IonContent, IonSpinner } from '@ionic/vue'
import AppHeader from '../../components/AppHeader.vue'
import ParcelTracker from '../../components/ParcelTracker.vue'
import { useParcelsStore } from '../../stores/parcels'
import { DEMO_ACTIVE } from '../../services/demo'

const parcelsStore = useParcelsStore()
const code = ref('')

const EXEMPLES = ['COLIS-TANA-TOAM-001', 'COLIS-TANA-MAHA-002']

async function chercher() {
  const valeur = code.value.trim().toUpperCase()
  if (!valeur) return
  try {
    await parcelsStore.trackParcel(valeur)
  } catch {
    // parcelsStore.error porte déjà le message affiché sous le champ.
  }
}

function remplir(exemple) {
  code.value = exemple
  chercher()
}
</script>
