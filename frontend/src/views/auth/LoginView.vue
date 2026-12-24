<template>
  <ion-page>
    <AppHeader titre="Connexion" />

    <ion-content>
      <div class="mx-auto max-w-sm p-4">
        <div class="mb-6 mt-2 flex flex-col items-center gap-1.5 text-center">
          <AppLogo :taille="40" class="text-vetiver-600" />
          <p class="text-xs text-encre-500">Places et colis sur les lignes nationales</p>
        </div>

        <!-- Le formulaire d'abord : trois gros boutons de démonstration au-dessus
             ne disaient plus quelle était l'action attendue. -->
        <form class="flex flex-col gap-3.5" @submit.prevent="connecter">
          <label class="block">
            <span class="lab mb-1.5">Adresse e-mail</span>
            <input
              v-model="email"
              type="email"
              class="champ"
              :class="authStore.error ? 'champ-erreur' : ''"
              placeholder="vous@exemple.mg"
              inputmode="email"
              autocomplete="email"
              required
            />
          </label>

          <label class="block">
            <span class="lab mb-1.5">Mot de passe</span>
            <input
              v-model="motDePasse"
              :type="afficherMotDePasse ? 'text' : 'password'"
              class="champ"
              :class="authStore.error ? 'champ-erreur' : ''"
              placeholder="••••••••"
              autocomplete="current-password"
              required
            />
            <button
              type="button"
              class="lien-inline mt-1.5 text-xs font-semibold text-vetiver-600"
              @click="afficherMotDePasse = !afficherMotDePasse"
            >
              {{ afficherMotDePasse ? 'Masquer' : 'Afficher' }} le mot de passe
            </button>
          </label>

          <p v-if="authStore.error" class="erreur">{{ authStore.error }}</p>

          <button type="submit" class="btn-primaire btn-large" :disabled="authStore.loading">
            {{ authStore.loading ? 'Connexion…' : 'Se connecter' }}
          </button>
        </form>

        <p class="mt-3 text-center text-sm text-encre-500">
          Pas encore de compte ?
          <router-link to="/register" class="lien-inline font-semibold text-vetiver-600">S’inscrire</router-link>
        </p>

        <hr v-if="DEMO_ACTIVE" class="my-5 border-encre-200" />

        <span v-if="DEMO_ACTIVE" class="lab mb-2">Accès de démonstration</span>
        <div v-if="DEMO_ACTIVE" class="liste">
          <button
            v-for="profil in PROFILS"
            :key="profil.role"
            type="button"
            class="flex w-full items-center gap-3 p-3 text-left"
            :disabled="authStore.loading"
            @click="connexionDemo(profil.role)"
          >
            <span class="min-w-0 flex-1">
              <b class="block text-sm font-semibold">{{ profil.libelle }}</b>
              <span class="num block truncate text-xs text-encre-500">{{ profil.email }}</span>
            </span>
            <span class="shrink-0 text-encre-500" aria-hidden="true">›</span>
          </button>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { IonPage, IonContent } from '@ionic/vue'
import AppHeader from '../../components/AppHeader.vue'
import AppLogo from '../../components/AppLogo.vue'
import { useAuthStore } from '../../stores/auth'
import { DEMO_ACTIVE } from '../../services/demo'

const authStore = useAuthStore()
const router = useRouter()

const email = ref('')
const motDePasse = ref('')
const afficherMotDePasse = ref(false)

const PROFILS = [
  { role: 'passenger', libelle: 'Voyageur', email: 'passenger@taxiborosy.mg' },
  { role: 'vehicle_owner', libelle: 'Propriétaire de véhicule', email: 'owner1@taxiborosy.mg' },
  { role: 'manager', libelle: 'Chef de gare', email: 'manager@taxiborosy.mg' },
]

const ACCUEILS = {
  manager: '/manager/dashboard',
  vehicle_owner: '/owner/fleet',
  passenger: '/search',
}

async function connecter() {
  try {
    const data = await authStore.login(email.value, motDePasse.value)
    router.push(ACCUEILS[data.user.role] || '/search')
  } catch {
    // authStore.error porte le message affiché sous les champs.
  }
}

async function connexionDemo(role) {
  try {
    const data = await authStore.quickDemoLogin(role)
    router.push(ACCUEILS[data.user.role] || '/search')
  } catch {
    // idem
  }
}
</script>
