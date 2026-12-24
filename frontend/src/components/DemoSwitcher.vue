<template>
  <!-- Compte courant : une puce discrète, d'où l'on se déconnecte et, en
       démonstration, d'où l'on change de profil. -->
  <button
    v-if="DEMO_ACTIVE || authStore.isAuthenticated"
    type="button"
    class="mr-1 inline-flex min-h-[44px] items-center gap-1.5 rounded-controle
           border border-encre-200 bg-encre-100 px-2.5 py-1.5 text-xs
           font-medium text-encre-700"
    @click="ouvert = true"
  >
    <span class="size-1.5 rounded-full bg-vetiver-600" aria-hidden="true"></span>
    {{ libelleRoleCourant }}
  </button>

  <ion-action-sheet
    :is-open="ouvert"
    :header="DEMO_ACTIVE ? 'Changer de profil' : authStore.userName"
    :sub-header="DEMO_ACTIVE ? 'Comptes de démonstration' : libelleRoleCourant"
    :buttons="boutons"
    @did-dismiss="ouvert = false"
  />
</template>

<script setup>
import { ref, computed } from 'vue'
import { IonActionSheet } from '@ionic/vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../stores/auth'
import { DEMO_ACTIVE } from '../services/demo'

const authStore = useAuthStore()
const router = useRouter()
const ouvert = ref(false)

const ACCUEILS = {
  passenger: '/search',
  vehicle_owner: '/owner/fleet',
  manager: '/manager/dashboard',
}

const LIBELLES = {
  passenger: 'Voyageur',
  vehicle_owner: 'Propriétaire',
  manager: 'Chef de gare',
}

const libelleRoleCourant = computed(() => LIBELLES[authStore.userRole] || 'Invité')

const boutons = computed(() => [
  ...(DEMO_ACTIVE ? Object.entries(LIBELLES) : []).map(([role, libelle]) => ({
    text: libelle,
    role: authStore.userRole === role ? 'selected' : undefined,
    handler: () => basculer(role),
  })),
  ...(authStore.isAuthenticated
    ? [{ text: 'Se déconnecter', role: 'destructive', handler: deconnecter }]
    : []),
  { text: 'Annuler', role: 'cancel' },
])

function deconnecter() {
  authStore.logout()
  router.push('/login')
}

async function basculer(role) {
  if (authStore.userRole === role) return
  try {
    await authStore.quickDemoLogin(role)
    router.push(ACCUEILS[role])
  } catch {
    // L'échec est déjà consigné dans authStore.error.
  }
}
</script>
