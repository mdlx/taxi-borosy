// Les accès de démonstration n'existent qu'en développement, ou dans un build
// qui les demande (VITE_DEMO=true, avec DEMO_LOGIN=true côté API).
export const DEMO_ACTIVE = import.meta.env.DEV || import.meta.env.VITE_DEMO === 'true'
