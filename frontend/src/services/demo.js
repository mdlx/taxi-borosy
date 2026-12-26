// Les accès de démonstration n'existent qu'en développement : le backend
// n'accepte `quick_demo_login` qu'en environnement local, et aucune variable
// ne peut le rouvrir. Le frontend n'affiche donc la puce que là où elle
// peut marcher.
export const DEMO_ACTIVE = import.meta.env.DEV
