<template>
  <div class="bg-gradient-to-r from-indigo-900 via-slate-900 to-amber-950 text-white text-xs px-3 py-1.5 flex flex-wrap items-center justify-between border-b border-indigo-500/20 shadow-inner z-50 relative">
    <div class="flex items-center gap-2 font-medium">
      <span class="inline-flex items-center justify-center bg-amber-400 text-slate-950 font-bold px-1.5 py-0.5 rounded text-[10px] tracking-wider uppercase">
        Démo 1-Clic
      </span>
      <span class="text-slate-300 hidden sm:inline">Changer de profil instantanément :</span>
    </div>

    <div class="flex items-center gap-1.5">
      <button
        @click="switchToRole('passenger')"
        :class="[
          'px-2.5 py-1 rounded-md transition font-medium flex items-center gap-1',
          authStore.isPassenger ? 'bg-emerald-500 text-white shadow' : 'bg-slate-800 hover:bg-slate-700 text-slate-300'
        ]"
      >
        <span>👤</span> Passager
      </button>

      <button
        @click="switchToRole('vehicle_owner')"
        :class="[
          'px-2.5 py-1 rounded-md transition font-medium flex items-center gap-1',
          authStore.isOwner ? 'bg-amber-500 text-white shadow' : 'bg-slate-800 hover:bg-slate-700 text-slate-300'
        ]"
      >
        <span>🚐</span> Propriétaire
      </button>

      <button
        @click="switchToRole('manager')"
        :class="[
          'px-2.5 py-1 rounded-md transition font-medium flex items-center gap-1',
          authStore.isManager ? 'bg-indigo-500 text-white shadow' : 'bg-slate-800 hover:bg-slate-700 text-slate-300'
        ]"
      >
        <span>🏢</span> Chef de Gare (Manager)
      </button>

      <button
        v-if="authStore.isAuthenticated"
        @click="logout"
        class="text-slate-400 hover:text-rose-400 px-1.5 py-1 ml-1"
        title="Se déconnecter"
      >
        ✕
      </button>
    </div>
  </div>
</template>

<script setup>
import { useAuthStore } from '../stores/auth'
import { useRouter } from 'vue-router'

const authStore = useAuthStore()
const router = useRouter()

async function switchToRole(role) {
  try {
    await authStore.quickDemoLogin(role)
    if (role === 'passenger') {
      router.push('/search')
    } else if (role === 'vehicle_owner') {
      router.push('/owner/fleet')
    } else if (role === 'manager') {
      router.push('/manager/dashboard')
    }
  } catch (err) {
    console.error(err)
  }
}

function logout() {
  authStore.logout()
  router.push('/login')
}
</script>
