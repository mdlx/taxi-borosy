<template>
  <!-- Outil de démonstration : une puce discrète, plus un bandeau en dégradé
       occupant la position la plus visible de l'application. -->
  <button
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
    header="Changer de profil"
    sub-header="Comptes de démonstration"
    :buttons="boutons"
    @did-dismiss="ouvert = false"
  />
</template>

<script setup>
import { ref, computed } from 'vue'
import { IonActionSheet } from '@ionic/vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../stores/auth'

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
  ...Object.entries(LIBELLES).map(([role, libelle]) => ({
    text: libelle,
    role: authStore.userRole === role ? 'selected' : undefined,
    handler: () => basculer(role),
  })),
  { text: 'Annuler', role: 'cancel' },
])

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
