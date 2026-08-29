<template>
  <ion-page>
    <ion-content>
      <div class="min-h-[85vh] flex items-center justify-center px-4 py-12">
        <div class="max-w-md w-full space-y-6 bg-white p-8 rounded-3xl border border-slate-200 shadow-xl">
          <!-- Header -->
          <div class="text-center">
            <h2 class="text-2xl font-black text-slate-900 tracking-tight">Inscription Taxi-Borosy</h2>
            <p class="text-sm text-slate-500 mt-1">Créez votre compte en quelques secondes</p>
          </div>

          <!-- Role Selector -->
          <div>
            <label class="block text-xs font-bold text-slate-700 mb-2">Je m'inscris en tant que :</label>
            <div class="grid grid-cols-2 gap-3">
              <button
                type="button"
                @click="form.role = 'passenger'"
                :class="[
                  'p-3 rounded-2xl border text-center font-bold text-xs transition flex flex-col items-center gap-1',
                  form.role === 'passenger' ? 'border-emerald-500 bg-emerald-50 text-emerald-800 ring-2 ring-emerald-300' : 'border-slate-200 text-slate-600 hover:bg-slate-50'
                ]"
              >
                <span class="text-2xl">👤</span>
                <span>Voyageur / Passager</span>
              </button>

              <button
                type="button"
                @click="form.role = 'vehicle_owner'"
                :class="[
                  'p-3 rounded-2xl border text-center font-bold text-xs transition flex flex-col items-center gap-1',
                  form.role === 'vehicle_owner' ? 'border-amber-500 bg-amber-50 text-amber-800 ring-2 ring-amber-300' : 'border-slate-200 text-slate-600 hover:bg-slate-50'
                ]"
              >
                <span class="text-2xl">🚐</span>
                <span>Propriétaire de véhicule</span>
              </button>
            </div>
          </div>

          <!-- Error Alert -->
          <div v-if="authStore.error" class="p-3 bg-rose-50 border border-rose-200 rounded-xl text-xs font-semibold text-rose-700">
            {{ authStore.error }}
          </div>

          <!-- Form -->
          <form @submit.prevent="handleRegister" class="space-y-3.5">
            <div class="grid grid-cols-2 gap-3">
              <div>
                <label class="block text-xs font-bold text-slate-700 mb-1">Prénom</label>
                <input v-model="form.first_name" required placeholder="Jean" class="w-full px-3.5 py-2 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-amber-500 focus:outline-none" />
              </div>
              <div>
                <label class="block text-xs font-bold text-slate-700 mb-1">Nom</label>
                <input v-model="form.last_name" required placeholder="Rakoto" class="w-full px-3.5 py-2 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-amber-500 focus:outline-none" />
              </div>
            </div>

            <div>
              <label class="block text-xs font-bold text-slate-700 mb-1">Téléphone (Mobile Money)</label>
              <input v-model="form.phone_number" required placeholder="+261 34 00 000 00" class="w-full px-3.5 py-2 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-amber-500 focus:outline-none" />
            </div>

            <div>
              <label class="block text-xs font-bold text-slate-700 mb-1">Adresse Email</label>
              <input v-model="form.email" type="email" required placeholder="jean.rakoto@mail.mg" class="w-full px-3.5 py-2 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-amber-500 focus:outline-none" />
            </div>

            <div>
              <label class="block text-xs font-bold text-slate-700 mb-1">Mot de passe</label>
              <input v-model="form.password" type="password" required placeholder="••••••••" class="w-full px-3.5 py-2 rounded-xl border border-slate-300 text-sm focus:ring-2 focus:ring-amber-500 focus:outline-none" />
            </div>

            <button
              type="submit"
              :disabled="authStore.loading"
              class="w-full py-3 rounded-xl bg-gradient-to-r from-amber-500 to-orange-500 hover:from-amber-600 hover:to-orange-600 text-white font-bold text-sm shadow-md shadow-amber-500/25 transition disabled:opacity-50"
            >
              {{ authStore.loading ? 'Inscription...' : 'Créer mon compte' }}
            </button>
          </form>

          <p class="text-center text-xs text-slate-500">
            Déjà un compte ?
            <router-link to="/login" class="font-bold text-amber-600 hover:text-amber-700">Se connecter</router-link>
          </p>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { IonPage, IonContent } from '@ionic/vue'
import { reactive } from 'vue'
import { useAuthStore } from '../../stores/auth'
import { useRouter } from 'vue-router'

const authStore = useAuthStore()
const router = useRouter()

const form = reactive({
  first_name: '',
  last_name: '',
  phone_number: '',
  email: '',
  password: '',
  role: 'passenger',
})

async function handleRegister() {
  try {
    const data = await authStore.register(form)
    if (data.user.role === 'vehicle_owner') {
      router.push('/owner/fleet')
    } else {
      router.push('/search')
    }
  } catch (err) {
    console.error(err)
  }
}
</script>
