import { createRouter, createWebHistory } from '@ionic/vue-router'
import { useAuthStore } from '../stores/auth'
import { ACCUEILS, OUVERT_AU_PUBLIC } from '../services/acces'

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

// La vente au guichet passe par les mêmes écrans que la réservation en ligne.
const reservation = OUVERT_AU_PUBLIC ? {} : { requiresAuth: true, roles: ['manager'] }

const routes = [
  { path: '/', redirect: OUVERT_AU_PUBLIC ? '/search' : '/login' },
  { path: '/login', name: 'login', component: LoginView },
  { path: '/register', name: 'register', component: RegisterView, meta: { public: true } },

  // Voyageur
  { path: '/search', name: 'search', component: SearchTripsView, meta: { public: true } },
  { path: '/trip/:id/seats', name: 'select-seat', component: SelectSeatView, meta: reservation },
  { path: '/trip/:id/checkout', name: 'checkout', component: CheckoutView, meta: reservation },
  { path: '/my-bookings', name: 'my-bookings', component: MyBookingsView, meta: { requiresAuth: true, public: true } },
  { path: '/track-parcel', name: 'track-parcel', component: TrackParcelView },

  // Propriétaire de véhicule
  { path: '/owner/fleet', name: 'owner-fleet', component: FleetView, meta: { requiresAuth: true, roles: ['vehicle_owner', 'manager'] } },
  { path: '/owner/trips', name: 'owner-trips', component: OwnerTripsView, meta: { requiresAuth: true, roles: ['vehicle_owner'] } },
  { path: '/owner/stats', name: 'owner-stats', component: OwnerStatsView, meta: { requiresAuth: true, roles: ['vehicle_owner'] } },
  // Le manifeste devient une page navigable, plutôt qu'un tableau de six
  // colonnes enfermé dans une modale.
  { path: '/owner/trips/:id', name: 'owner-manifest', component: OwnerManifestView, meta: { requiresAuth: true, roles: ['vehicle_owner'] } },

  // Chef de gare
  { path: '/manager/dashboard', name: 'manager-dashboard', component: DashboardView, meta: { requiresAuth: true, roles: ['manager'] } },
  { path: '/manager/schedule', name: 'manager-schedule', component: ScheduleTripView, meta: { requiresAuth: true, roles: ['manager'] } },
  { path: '/manager/trip-board', name: 'manager-trip-board', component: TripBoardView, meta: { requiresAuth: true, roles: ['manager'] } },
  { path: '/manager/manifest/:id', name: 'manager-manifest', component: ManifestView, meta: { requiresAuth: true, roles: ['manager'] } },
  { path: '/manager/parcels', name: 'manager-parcels', component: ParcelDeskView, meta: { requiresAuth: true, roles: ['manager'] } },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
})

router.beforeEach(async (to, from, next) => {
  const authStore = useAuthStore()

  // Un identifiant n'est jamais qu'un nombre : la valeur vient de l'URL et
  // repart dans un lien ou une requête. On n'accepte que des chiffres.
  if (to.params.id !== undefined && !/^\d+$/.test(String(to.params.id))) {
    return next(ACCUEILS[authStore.userRole] || '/')
  }

  // On ne fait pas confiance au rôle stocké dans le localStorage : la session
  // est vérifiée auprès du serveur une seule fois (promesse mémorisée), et
  // les gardes ci-dessous s'appuient sur la réponse de GET /auth/me.
  await authStore.verifierSession()

  // Une session ouverte n'a rien à faire sur l'écran de connexion.
  if (to.path === '/login' && authStore.isAuthenticated) {
    return next(ACCUEILS[authStore.userRole])
  }

  if (to.meta.public && !OUVERT_AU_PUBLIC) {
    return next(ACCUEILS[authStore.userRole] || '/login')
  }

  if (to.meta.requiresAuth && !authStore.isAuthenticated) {
    return next('/login')
  }

  // Les routes déclaraient leur rôle sans que personne ne le lise : un
  // voyageur connecté atteignait le manifeste et le guichet colis. L'API
  // refusait bien les actions (403), mais l'écran s'affichait, vide.
  if (to.meta.roles && !to.meta.roles.includes(authStore.userRole)) {
    return next(ACCUEILS[authStore.userRole] || '/login')
  }

  next()
})

export default router
