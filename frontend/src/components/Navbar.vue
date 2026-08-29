<template>
  <header class="bg-white border-b border-slate-200 sticky top-0 z-40 shadow-xs">
    <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
      <div class="flex items-center justify-between h-16">
        <!-- Logo & Brand -->
        <div class="flex items-center gap-3">
          <router-link to="/" class="flex items-center gap-2 text-decoration-none">
            <div class="w-10 h-10 rounded-xl bg-gradient-to-tr from-amber-500 to-orange-600 flex items-center justify-center text-white font-black text-xl shadow-md shadow-amber-500/20">
              TB
            </div>
            <div>
              <span class="text-xl font-black tracking-tight text-slate-900 flex items-center gap-1.5">
                Taxi-Borosy
                <span class="text-[10px] uppercase font-bold tracking-widest bg-amber-100 text-amber-800 px-1.5 py-0.5 rounded">Mada</span>
              </span>
              <p class="text-[11px] text-slate-500 leading-none">Transport Interurbain & Fret</p>
            </div>
          </router-link>
        </div>

        <!-- Desktop Navigation according to Role -->
        <nav class="hidden md:flex items-center gap-1">
          <!-- Passenger Nav -->
          <template v-if="authStore.isPassenger || !authStore.isAuthenticated">
            <router-link
              to="/search"
              class="px-3 py-2 rounded-lg text-sm font-medium text-slate-600 hover:text-slate-900 hover:bg-slate-100 transition"
              active-class="text-amber-600 bg-amber-50 font-semibold"
            >
              🚐 Trouver un départ
            </router-link>
            <router-link
              to="/my-bookings"
              class="px-3 py-2 rounded-lg text-sm font-medium text-slate-600 hover:text-slate-900 hover:bg-slate-100 transition"
              active-class="text-amber-600 bg-amber-50 font-semibold"
            >
              🎟️ Mes Billets
            </router-link>
            <router-link
              to="/track-parcel"
              class="px-3 py-2 rounded-lg text-sm font-medium text-slate-600 hover:text-slate-900 hover:bg-slate-100 transition"
              active-class="text-amber-600 bg-amber-50 font-semibold"
            >
              📦 Suivi Colis
            </router-link>
          </template>

          <!-- Owner Nav -->
          <template v-if="authStore.isOwner">
            <router-link
              to="/owner/fleet"
              class="px-3 py-2 rounded-lg text-sm font-medium text-slate-600 hover:text-slate-900 hover:bg-slate-100 transition"
              active-class="text-amber-600 bg-amber-50 font-semibold"
            >
              🚐 Ma Flotte (Véhicules)
            </router-link>
            <router-link
              to="/owner/trips"
              class="px-3 py-2 rounded-lg text-sm font-medium text-slate-600 hover:text-slate-900 hover:bg-slate-100 transition"
              active-class="text-amber-600 bg-amber-50 font-semibold"
            >
              📋 Départs & Manifestes
            </router-link>
            <router-link
              to="/owner/stats"
              class="px-3 py-2 rounded-lg text-sm font-medium text-slate-600 hover:text-slate-900 hover:bg-slate-100 transition"
              active-class="text-amber-600 bg-amber-50 font-semibold"
            >
              💰 Revenus & Taux
            </router-link>
          </template>

          <!-- Manager Nav -->
          <template v-if="authStore.isManager">
            <router-link
              to="/manager/dashboard"
              class="px-3 py-2 rounded-lg text-sm font-medium text-slate-600 hover:text-slate-900 hover:bg-slate-100 transition"
              active-class="text-indigo-600 bg-indigo-50 font-semibold"
            >
              📊 Tableau de bord
            </router-link>
            <router-link
              to="/manager/trip-board"
              class="px-3 py-2 rounded-lg text-sm font-medium text-slate-600 hover:text-slate-900 hover:bg-slate-100 transition"
              active-class="text-indigo-600 bg-indigo-50 font-semibold"
            >
              📋 Départs & Guichet
            </router-link>
            <router-link
              to="/manager/schedule"
              class="px-3 py-2 rounded-lg text-sm font-medium text-slate-600 hover:text-slate-900 hover:bg-slate-100 transition"
              active-class="text-indigo-600 bg-indigo-50 font-semibold"
            >
              ➕ Nouveau départ
            </router-link>
            <router-link
              to="/manager/parcels"
              class="px-3 py-2 rounded-lg text-sm font-medium text-slate-600 hover:text-slate-900 hover:bg-slate-100 transition"
              active-class="text-indigo-600 bg-indigo-50 font-semibold"
            >
              📦 Fret & Colis
            </router-link>
          </template>
        </nav>

        <!-- Right Side: User profile or Auth links -->
        <div class="flex items-center gap-3">
          <div v-if="authStore.isAuthenticated" class="flex items-center gap-2">
            <div class="hidden sm:flex flex-col text-right">
              <span class="text-sm font-semibold text-slate-900 leading-tight">{{ authStore.userName }}</span>
              <span
                :class="[
                  'text-[10px] font-bold uppercase tracking-wider',
                  authStore.isManager ? 'text-indigo-600' : (authStore.isOwner ? 'text-amber-600' : 'text-emerald-600')
                ]"
              >
                {{ authStore.isManager ? 'Chef de Gare' : (authStore.isOwner ? 'Propriétaire' : 'Voyageur') }}
              </span>
            </div>
            <button
              @click="handleLogout"
              class="text-xs text-slate-500 hover:text-rose-600 bg-slate-100 hover:bg-rose-50 px-2.5 py-1.5 rounded-lg font-medium transition"
            >
              Déconnexion
            </button>
          </div>

          <div v-else class="flex items-center gap-2">
            <router-link
              to="/login"
              class="text-sm font-semibold text-slate-700 hover:text-slate-900 px-3 py-1.5 rounded-lg hover:bg-slate-100 transition"
            >
              Connexion
            </router-link>
            <router-link
              to="/register"
              class="text-sm font-semibold bg-amber-500 hover:bg-amber-600 text-white px-3.5 py-1.5 rounded-lg shadow-sm transition"
            >
              S'inscrire
            </router-link>
          </div>
        </div>
      </div>
    </div>

    <!-- Mobile Navigation bar (Bottom tabs feel) -->
    <div class="md:hidden border-t border-slate-200 bg-white/95 backdrop-blur px-2 py-1.5 flex justify-around">
      <template v-if="authStore.isPassenger || !authStore.isAuthenticated">
        <router-link to="/search" class="flex flex-col items-center text-[11px] text-slate-600 font-medium py-1 px-2" active-class="text-amber-600 font-bold">
          <span class="text-base">🚐</span> Trajets
        </router-link>
        <router-link to="/my-bookings" class="flex flex-col items-center text-[11px] text-slate-600 font-medium py-1 px-2" active-class="text-amber-600 font-bold">
          <span class="text-base">🎟️</span> Billets
        </router-link>
        <router-link to="/track-parcel" class="flex flex-col items-center text-[11px] text-slate-600 font-medium py-1 px-2" active-class="text-amber-600 font-bold">
          <span class="text-base">📦</span> Colis
        </router-link>
      </template>

      <template v-if="authStore.isOwner">
        <router-link to="/owner/fleet" class="flex flex-col items-center text-[11px] text-slate-600 font-medium py-1 px-2" active-class="text-amber-600 font-bold">
          <span class="text-base">🚐</span> Ma Flotte
        </router-link>
        <router-link to="/owner/trips" class="flex flex-col items-center text-[11px] text-slate-600 font-medium py-1 px-2" active-class="text-amber-600 font-bold">
          <span class="text-base">📋</span> Départs
        </router-link>
        <router-link to="/owner/stats" class="flex flex-col items-center text-[11px] text-slate-600 font-medium py-1 px-2" active-class="text-amber-600 font-bold">
          <span class="text-base">💰</span> Revenus
        </router-link>
      </template>

      <template v-if="authStore.isManager">
        <router-link to="/manager/dashboard" class="flex flex-col items-center text-[11px] text-slate-600 font-medium py-1 px-2" active-class="text-indigo-600 font-bold">
          <span class="text-base">📊</span> Stats
        </router-link>
        <router-link to="/manager/trip-board" class="flex flex-col items-center text-[11px] text-slate-600 font-medium py-1 px-2" active-class="text-indigo-600 font-bold">
          <span class="text-base">📋</span> Guichet
        </router-link>
        <router-link to="/manager/schedule" class="flex flex-col items-center text-[11px] text-slate-600 font-medium py-1 px-2" active-class="text-indigo-600 font-bold">
          <span class="text-base">➕</span> Départ
        </router-link>
        <router-link to="/manager/parcels" class="flex flex-col items-center text-[11px] text-slate-600 font-medium py-1 px-2" active-class="text-indigo-600 font-bold">
          <span class="text-base">📦</span> Colis
        </router-link>
      </template>
    </div>
  </header>
</template>

<script setup>
import { useAuthStore } from '../stores/auth'
import { useRouter } from 'vue-router'

const authStore = useAuthStore()
const router = useRouter()

function handleLogout() {
  authStore.logout()
  router.push('/login')
}
</script>
