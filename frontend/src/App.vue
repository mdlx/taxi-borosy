<template>
  <div class="min-h-screen flex flex-col bg-slate-50 text-slate-900 selection:bg-amber-500 selection:text-white">
    <!-- Quick Demo Profile Switcher -->
    <DemoSwitcher />

    <!-- Navigation Header -->
    <Navbar />

    <!-- Main View Container -->
    <main class="flex-1 pb-16">
      <router-view v-slot="{ Component }">
        <transition name="fade" mode="out-in">
          <component :is="Component" />
        </transition>
      </router-view>
    </main>

    <!-- Footer -->
    <footer class="bg-white border-t border-slate-200 py-6 text-center text-xs text-slate-500">
      <div class="max-w-7xl mx-auto px-4 flex flex-col sm:flex-row items-center justify-between gap-3">
        <div class="flex items-center gap-2">
          <span class="font-black text-slate-800 text-sm">Taxi-Borosy</span>
          <span>• Plateforme de transport interurbain & fret Madagascar</span>
        </div>
        <p class="text-slate-400">
          Système d'acompte 30% obligatoire • Réservation de places en temps réel
        </p>
      </div>
    </footer>
  </div>
</template>

<script setup>
import { onMounted } from 'vue'
import DemoSwitcher from './components/DemoSwitcher.vue'
import Navbar from './components/Navbar.vue'
import { useAuthStore } from './stores/auth'

const authStore = useAuthStore()

onMounted(async () => {
  // Auto-login as passenger demo by default if not logged in
  if (!authStore.isAuthenticated) {
    try {
      await authStore.quickDemoLogin('passenger')
    } catch (e) {
      // ignore
    }
  }
})
</script>

<style>
.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.15s ease;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}
</style>
