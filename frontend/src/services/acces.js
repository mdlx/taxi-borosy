// Tant que l'application ne sert qu'aux guichets, les écrans du voyageur sont
// fermés. À ouvrir avec VITE_OUVERT_AU_PUBLIC=true, et OUVERT_AU_PUBLIC=true
// côté API : c'est elle qui refuse réellement.
export const OUVERT_AU_PUBLIC = import.meta.env.VITE_OUVERT_AU_PUBLIC === 'true'

/** Écran d'accueil de chaque rôle. */
export const ACCUEILS = {
  manager: '/manager/dashboard',
  vehicle_owner: '/owner/fleet',
  passenger: OUVERT_AU_PUBLIC ? '/search' : '/track-parcel',
}
