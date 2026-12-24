import { createRouter, createWebHistory } from '@ionic/vue-router'
import { useAuthStore } from '../stores/auth'

// Auth
import LoginView from '../views/auth/LoginView.vue'
import RegisterView from '../views/auth/RegisterView.vue'

// Passenger
import SearchTripsView from '../views/passenger/SearchTripsView.vue'
import SelectSeatView from '../views/passenger/SelectSeatView.vue'
import CheckoutView from '../views/passenger/CheckoutView.vue'
import MyBookingsView from '../views/passenger/MyBookingsView.vue'
import TrackParcelView from '../views/passenger/TrackParcelView.vue'

// Owner
import FleetView from '../views/owner/FleetView.vue'
import OwnerTripsView from '../views/owner/OwnerTripsView.vue'
import OwnerStatsView from '../views/owner/OwnerStatsView.vue'
import OwnerManifestView from '../views/owner/OwnerManifestView.vue'

// Manager
import DashboardView from '../views/manager/DashboardView.vue'
import ScheduleTripView from '../views/manager/ScheduleTripView.vue'
import TripBoardView from '../views/manager/TripBoardView.vue'
import ManifestView from '../views/manager/ManifestView.vue'
import ParcelDeskView from '../views/manager/ParcelDeskView.vue'

const routes = [
  { path: '/', redirect: '/search' },
  { path: '/login', name: 'login', component: LoginView },
  { path: '/register', name: 'register', component: RegisterView },

  // Voyageur
  { path: '/search', name: 'search', component: SearchTripsView },
  { path: '/trip/:id/seats', name: 'select-seat', component: SelectSeatView },
  { path: '/trip/:id/checkout', name: 'checkout', component: CheckoutView },
  { path: '/my-bookings', name: 'my-bookings', component: MyBookingsView, meta: { requiresAuth: true } },
  { path: '/track-parcel', name: 'track-parcel', component: TrackParcelView },

  // Propriétaire de véhicule
  { path: '/owner/fleet', name: 'owner-fleet', component: FleetView, meta: { requiresAuth: true, role: 'vehicle_owner' } },
  { path: '/owner/trips', name: 'owner-trips', component: OwnerTripsView, meta: { requiresAuth: true, role: 'vehicle_owner' } },
  { path: '/owner/stats', name: 'owner-stats', component: OwnerStatsView, meta: { requiresAuth: true, role: 'vehicle_owner' } },
  // Le manifeste devient une page navigable, plutôt qu'un tableau de six
  // colonnes enfermé dans une modale.
  { path: '/owner/trips/:id', name: 'owner-manifest', component: OwnerManifestView, meta: { requiresAuth: true, role: 'vehicle_owner' } },

  // Chef de gare
  { path: '/manager/dashboard', name: 'manager-dashboard', component: DashboardView, meta: { requiresAuth: true, role: 'manager' } },
  { path: '/manager/schedule', name: 'manager-schedule', component: ScheduleTripView, meta: { requiresAuth: true, role: 'manager' } },
  { path: '/manager/trip-board', name: 'manager-trip-board', component: TripBoardView, meta: { requiresAuth: true, role: 'manager' } },
  { path: '/manager/manifest/:id', name: 'manager-manifest', component: ManifestView, meta: { requiresAuth: true, role: 'manager' } },
  { path: '/manager/parcels', name: 'manager-parcels', component: ParcelDeskView, meta: { requiresAuth: true, role: 'manager' } },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
})

/** Écran d'accueil de chaque rôle, vers lequel on renvoie un accès refusé. */
const accueilParRole = {
  manager: '/manager/dashboard',
  vehicle_owner: '/owner/fleet',
  passenger: '/search',
}

router.beforeEach((to, from, next) => {
  const authStore = useAuthStore()

  if (to.meta.requiresAuth && !authStore.isAuthenticated) {
    return next('/login')
  }

  // Les routes déclaraient `meta.role` sans que personne ne le lise : un
  // voyageur connecté atteignait le manifeste et le guichet colis. L'API
  // refusait bien les actions (403), mais l'écran s'affichait, vide.
  if (to.meta.role && authStore.userRole !== to.meta.role) {
    return next(accueilParRole[authStore.userRole] || '/search')
  }

  next()
})

export default router
