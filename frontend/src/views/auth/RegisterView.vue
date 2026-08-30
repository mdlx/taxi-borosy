<template>
  <ion-page>
    <AppHeader titre="Créer un compte" back-href="/login" />

    <ion-content>
      <div class="mx-auto max-w-sm p-4">
        <div class="mb-5 mt-1 flex justify-center">
          <AppLogo :taille="32" class="text-vetiver-600" />
        </div>

        <form class="flex flex-col gap-3.5" @submit.prevent="inscrire">
          <div>
            <span class="lab mb-1.5">Je m’inscris comme</span>
            <!-- Un choix entre deux options exclusives, pas une navigation. -->
            <ion-segment v-model="form.role" mode="md">
              <ion-segment-button value="passenger"><ion-label>Voyageur</ion-label></ion-segment-button>
              <ion-segment-button value="vehicle_owner"><ion-label>Propriétaire</ion-label></ion-segment-button>
            </ion-segment>
          </div>

          <div class="flex gap-2.5">
            <label class="block min-w-0 flex-1">
              <span class="lab mb-1.5">Prénom</span>
              <input v-model="form.first_name" class="champ" placeholder="Faly" autocomplete="given-name" required />
            </label>
            <label class="block min-w-0 flex-1">
              <span class="lab mb-1.5">Nom</span>
              <input v-model="form.last_name" class="champ" placeholder="Rasolofo" autocomplete="family-name" required />
            </label>
          </div>

          <label class="block">
            <span class="lab mb-1.5">Téléphone</span>
            <input
              v-model="form.phone_number"
              class="champ num"
              placeholder="+261 34 00 000 00"
              inputmode="tel"
              autocomplete="tel"
              required
            />
            <!-- Dans ce produit le téléphone n'est pas un contact :
                 c'est l'identifiant de paiement. -->
            <p class="aide">Recevra la demande de paiement Mobile Money.</p>
          </label>

          <label class="block">
            <span class="lab mb-1.5">Adresse e-mail</span>
            <input v-model="form.email" type="email" class="champ" placeholder="faly@mail.mg" inputmode="email" autocomplete="email" required />
          </label>

          <label class="block">
            <span class="lab mb-1.5">Mot de passe</span>
            <input
              v-model="form.password"
              type="password"
              class="champ"
              :class="erreurMotDePasse ? 'champ-erreur' : ''"
              placeholder="8 caractères minimum"
              autocomplete="new-password"
              required
            />
            <p v-if="erreurMotDePasse" class="erreur">{{ erreurMotDePasse }}</p>
          </label>

          <p v-if="authStore.error" class="erreur">{{ authStore.error }}</p>

          <button type="submit" class="btn-primaire btn-large" :disabled="authStore.loading">
            {{ authStore.loading ? 'Création…' : 'Créer mon compte' }}
          </button>
        </form>

        <p class="mt-3 text-center text-sm text-encre-500">
          Déjà inscrit ?
          <router-link to="/login" class="lien-inline font-semibold text-vetiver-600">Se connecter</router-link>
        </p>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { reactive, ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import { IonPage, IonContent, IonSegment, IonSegmentButton, IonLabel } from '@ionic/vue'
import AppHeader from '../../components/AppHeader.vue'
import AppLogo from '../../components/AppLogo.vue'
import { useAuthStore } from '../../stores/auth'

const authStore = useAuthStore()
const router = useRouter()
const soumis = ref(false)

const form = reactive({
  first_name: '',
  last_name: '',
  phone_number: '',
  email: '',
  password: '',
  role: 'passenger',
})

// L'erreur dit ce qu'il manque, plutôt qu'« erreur lors de l'inscription ».
const erreurMotDePasse = computed(() => {
  if (!soumis.value || form.password.length >= 8) return ''
  const manque = 8 - form.password.length
  return `8 caractères minimum — il en manque ${manque}.`
})

async function inscrire() {
  soumis.value = true
  if (form.password.length < 8) return
  try {
    const data = await authStore.register(form)
    router.push(data.user.role === 'vehicle_owner' ? '/owner/fleet' : '/search')
  } catch {
    // authStore.error porte le message affiché au-dessus du bouton.
  }
}
</script>
