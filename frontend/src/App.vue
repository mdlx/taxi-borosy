<template>
  <ion-app>
    <ion-tabs>
      <ion-router-outlet />

      <!-- Barre d'onglets basse : permanente, atteignable au pouce : 3 ou 4 entrées
           pour le voyageur, 5 au guichet. Masquée sur les écrans d'accès. -->
      <ion-tab-bar v-if="afficherOnglets" slot="bottom">
        <ion-tab-button
          v-for="onglet in onglets"
          :key="onglet.chemin"
          :tab="onglet.chemin"
          :href="onglet.chemin"
          :selected="estActif(onglet.chemin)"
        >
          <ion-icon :icon="onglet.icone" aria-hidden="true" />
          <ion-label>{{ onglet.libelle }}</ion-label>
        </ion-tab-button>
      </ion-tab-bar>
    </ion-tabs>
  </ion-app>
</template>

<script setup>
import { computed, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import {
  IonApp,
  IonTabs,
  IonTabBar,
  IonTabButton,
  IonRouterOutlet,
  IonIcon,
  IonLabel,
} from '@ionic/vue'
import {
  busOutline,
  ticketOutline,
  cubeOutline,
  personCircleOutline,
  carOutline,
  listOutline,
  statsChartOutline,
  addCircleOutline,
  speedometerOutline,
} from 'ionicons/icons'
import { useAuthStore } from './stores/auth'
import { DEMO_ACTIVE } from './services/demo'
import { OUVERT_AU_PUBLIC } from './services/acces'

const authStore = useAuthStore()
const route = useRoute()

const ONGLET_COMPTE = { chemin: '/login', libelle: 'Compte', icone: personCircleOutline }

const ONGLETS_VOYAGEUR = [
  { chemin: '/search', libelle: 'Départs', icone: busOutline },
  { chemin: '/my-bookings', libelle: 'Billets', icone: ticketOutline },
  { chemin: '/track-parcel', libelle: 'Colis', icone: cubeOutline },
]

const ONGLETS_PROPRIETAIRE = [
  { chemin: '/owner/fleet', libelle: 'Flotte', icone: carOutline },
  { chemin: '/owner/trips', libelle: 'Départs', icone: listOutline },
  { chemin: '/owner/stats', libelle: 'Recettes', icone: statsChartOutline },
]

const ONGLETS_GARE = [
  { chemin: '/manager/dashboard', libelle: 'Journée', icone: speedometerOutline },
  { chemin: '/manager/trip-board', libelle: 'Départs', icone: listOutline },
  { chemin: '/manager/parcels', libelle: 'Colis', icone: cubeOutline },
  { chemin: '/manager/schedule', libelle: 'Programmer', icone: addCircleOutline },
  { chemin: '/owner/fleet', libelle: 'Véhicules', icone: carOutline },
]

const onglets = computed(() => {
  if (authStore.isManager) return ONGLETS_GARE
  if (authStore.isOwner) return ONGLETS_PROPRIETAIRE
  const ouverts = OUVERT_AU_PUBLIC
    ? ONGLETS_VOYAGEUR
    : ONGLETS_VOYAGEUR.filter((o) => o.chemin === '/track-parcel')
  return authStore.isAuthenticated ? ouverts : [...ouverts, ONGLET_COMPTE]
})

const afficherOnglets = computed(() => !['/login', '/register'].includes(route.path))

function estActif(chemin) {
  return route.path === chemin || route.path.startsWith(`${chemin}/`)
}

onMounted(async () => {
  // Profil de démonstration par défaut, pour que l'application soit
  // consultable sans passer par l'écran de connexion.
  if (DEMO_ACTIVE && OUVERT_AU_PUBLIC && !authStore.isAuthenticated) {
    try {
      await authStore.quickDemoLogin('passenger')
    } catch {
      // L'API est peut-être hors ligne : on laisse l'écran de connexion faire foi.
    }
  }
})
</script>
