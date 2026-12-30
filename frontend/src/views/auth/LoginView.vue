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
            <span class="lab mb-1.5">Numéro de mobile</span>
            <input
              v-model="telephone"
              type="tel"
              class="champ num"
              :class="authStore.error ? 'champ-erreur' : ''"
              placeholder="034 00 000 00"
              inputmode="tel"
              autocomplete="username"
              :disabled="authStore.otpRequired"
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
              :disabled="authStore.otpRequired"
              required
            />
            <button
              v-if="!authStore.otpRequired"
              type="button"
              class="lien-inline mt-1.5 text-xs font-semibold text-vetiver-600"
              @click="afficherMotDePasse = !afficherMotDePasse"
            >
              {{ afficherMotDePasse ? 'Masquer' : 'Afficher' }} le mot de passe
            </button>
          </label>

          <!-- Chef de gare : le mot de passe ouvre la demande, le code SMS ouvre la session. -->
          <label v-if="authStore.otpRequired" class="block">
            <span class="lab mb-1.5">Code reçu par SMS</span>
            <input
              v-model="codeOtp"
              type="text"
              class="champ num"
              :class="authStore.error ? 'champ-erreur' : ''"
              placeholder="123456"
              inputmode="numeric"
              autocomplete="one-time-code"
              maxlength="6"
              required
            />
            <span v-if="authStore.otpMessage" class="aide mt-1.5 block">{{ authStore.otpMessage }}</span>
            <span class="mt-2 flex flex-wrap gap-3">
              <button
                type="button"
                class="lien-inline text-xs font-semibold text-vetiver-600"
                :disabled="authStore.loading"
                @click="renvoyerCode"
              >
                Renvoyer le code
              </button>
              <button
                type="button"
                class="lien-inline text-xs font-semibold text-encre-500"
                :disabled="authStore.loading"
                @click="recommencer"
              >
                Changer de numéro
              </button>
            </span>
          </label>

          <p v-if="authStore.error" class="erreur">{{ authStore.error }}</p>

          <button type="submit" class="btn-primaire btn-large" :disabled="authStore.loading">
            <template v-if="authStore.otpRequired">
              {{ authStore.loading ? 'Vérification…' : 'Valider le code' }}
            </template>
            <template v-else>
              {{ authStore.loading ? 'Connexion…' : 'Se connecter' }}
            </template>
          </button>
        </form>

        <p v-if="OUVERT_AU_PUBLIC" class="mt-3 text-center text-sm text-encre-500">
          Pas encore de compte ?
          <router-link to="/register" class="lien-inline font-semibold text-vetiver-600">S’inscrire</router-link>
        </p>

        <p v-else class="mt-3 text-center text-sm text-encre-500">
          <router-link to="/track-parcel" class="lien-inline font-semibold text-vetiver-600">Suivre un colis</router-link>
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
              <span class="num block truncate text-xs text-encre-500">{{ profil.telephone }}</span>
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
import { ACCUEILS, OUVERT_AU_PUBLIC } from '../../services/acces'

const authStore = useAuthStore()
const router = useRouter()

const telephone = ref('')
const motDePasse = ref('')
const afficherMotDePasse = ref(false)
const codeOtp = ref('')

const PROFILS = [
  { role: 'passenger', libelle: 'Voyageur', telephone: '034 99 000 11' },
  { role: 'vehicle_owner', libelle: 'Propriétaire de véhicule', telephone: '032 44 555 66' },
  { role: 'manager', libelle: 'Chef de gare', telephone: '034 11 222 33' },
]

async function connecter() {
  try {
    const data = await authStore.login(telephone.value, motDePasse.value, authStore.otpRequired ? codeOtp.value : '')
    if (data.otp_required) {
      // Étape 1 : le SMS vient de partir, on affiche le champ du code.
      codeOtp.value = ''
      return
    }
    router.push(ACCUEILS[data.user.role])
  } catch {
    // authStore.error porte le message affiché sous les champs.
  }
}

async function renvoyerCode() {
  try {
    await authStore.login(telephone.value, motDePasse.value)
    codeOtp.value = ''
  } catch {
    // authStore.error porte déjà le refus (plafond, SMS indisponible…).
  }
}

function recommencer() {
  authStore.resetOtp()
  codeOtp.value = ''
}

async function connexionDemo(role) {
  try {
    const data = await authStore.quickDemoLogin(role)
    router.push(ACCUEILS[data.user.role])
  } catch {
    // idem
  }
}
</script>
