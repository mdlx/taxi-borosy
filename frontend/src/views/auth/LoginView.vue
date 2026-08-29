<template>
  <ion-page>
    <ion-content>
      <div class="min-h-[85vh] flex items-center justify-center px-4 py-12">
        <div class="max-w-md w-full space-y-8 bg-white p-8 rounded-3xl border border-slate-200 shadow-xl">
          <!-- Title -->
          <div class="text-center">
            <div class="w-14 h-14 rounded-2xl bg-gradient-to-tr from-amber-500 to-orange-600 flex items-center justify-center text-white font-black text-2xl mx-auto shadow-lg shadow-amber-500/30">
              TB
            </div>
            <h2 class="mt-4 text-2xl font-black text-slate-900 tracking-tight">Connexion Taxi-Borosy</h2>
            <p class="text-sm text-slate-500 mt-1">Accédez à votre espace voyageur, propriétaire ou manager</p>
          </div>

          <!-- Quick 1-Click Demo Profiles -->
          <div class="bg-slate-50 p-4 rounded-2xl border border-slate-200">
            <p class="text-xs font-bold text-slate-700 uppercase tracking-wider mb-2 flex items-center gap-1.5">
              <span>⚡</span> Profils Démo en 1 Clic :
            </p>
            <div class="grid grid-cols-3 gap-2">
              <button
                type="button"
                @click="quickLogin('passenger')"
                class="flex flex-col items-center p-2.5 rounded-xl bg-white border border-slate-200 hover:border-emerald-500 hover:bg-emerald-50/50 transition text-center shadow-2xs group"
              >
                <span class="text-xl">👤</span>
                <span class="text-[11px] font-bold text-slate-800 group-hover:text-emerald-700 mt-1">Voyageur</span>
                <span class="text-[9px] text-slate-400">Faly R.</span>
              </button>

              <button
                type="button"
                @click="quickLogin('vehicle_owner')"
                class="flex flex-col items-center p-2.5 rounded-xl bg-white border border-slate-200 hover:border-amber-500 hover:bg-amber-50/50 transition text-center shadow-2xs group"
              >
                <span class="text-xl">🚐</span>
                <span class="text-[11px] font-bold text-slate-800 group-hover:text-amber-700 mt-1">Propriétaire</span>
                <span class="text-[9px] text-slate-400">Hery R.</span>
              </button>

              <button
                type="button"
                @click="quickLogin('manager')"
                class="flex flex-col items-center p-2.5 rounded-xl bg-white border border-slate-200 hover:border-indigo-500 hover:bg-indigo-50/50 transition text-center shadow-2xs group"
              >
                <span class="text-xl">🏢</span>
                <span class="text-[11px] font-bold text-slate-800 group-hover:text-indigo-700 mt-1">Chef de Gare</span>
                <span class="text-[9px] text-slate-400">Jean R.</span>
              </button>
            </div>
          </div>

          <!-- Error Alert -->
          <div v-if="authStore.error" class="p-3 bg-rose-50 border border-rose-200 rounded-xl text-xs font-semibold text-rose-700">
            {{ authStore.error }}
          </div>

          <!-- Standard Login Form -->
          <form @submit.prevent="handleLogin" class="space-y-4">
            <div>
              <label class="block text-xs font-bold text-slate-700 mb-1">Adresse Email</label>
              <input
                v-model="email"
                type="email"
                required
                placeholder="ex: passenger@taxiborosy.mg"
                class="w-full px-4 py-2.5 rounded-xl border border-slate-300 focus:outline-none focus:ring-2 focus:ring-amber-500 text-sm"
              />
            </div>

            <div>
              <label class="block text-xs font-bold text-slate-700 mb-1">Mot de passe</label>
              <input
                v-model="password"
                type="password"
                required
                placeholder="••••••••"
                class="w-full px-4 py-2.5 rounded-xl border border-slate-300 focus:outline-none focus:ring-2 focus:ring-amber-500 text-sm"
              />
            </div>

            <button
              type="submit"
              :disabled="authStore.loading"
              class="w-full py-3 rounded-xl bg-gradient-to-r from-amber-500 to-orange-500 hover:from-amber-600 hover:to-orange-600 text-white font-bold text-sm shadow-md shadow-amber-500/25 transition disabled:opacity-50"
            >
              {{ authStore.loading ? 'Connexion en cours...' : 'Se connecter' }}
            </button>
          </form>

          <p class="text-center text-xs text-slate-500">
            Vous n'avez pas de compte ?
            <router-link to="/register" class="font-bold text-amber-600 hover:text-amber-700">Créer un compte</router-link>
          </p>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { IonPage, IonContent } from '@ionic/vue'
import { ref } from 'vue'
import { useAuthStore } from '../../stores/auth'
import { useRouter } from 'vue-router'

const authStore = useAuthStore()
const router = useRouter()

const email = ref('')
const password = ref('')

async function handleLogin() {
  try {
    const data = await authStore.login(email.value, password.value)
    redirectByRole(data.user.role)
  } catch (err) {
    console.error(err)
  }
}

async function quickLogin(role) {
  try {
    const data = await authStore.quickDemoLogin(role)
    redirectByRole(data.user.role)
  } catch (err) {
    console.error(err)
  }
}

function redirectByRole(role) {
  if (role === 'manager') {
    router.push('/manager/dashboard')
  } else if (role === 'vehicle_owner') {
    router.push('/owner/fleet')
  } else {
    router.push('/search')
  }
}
</script>
