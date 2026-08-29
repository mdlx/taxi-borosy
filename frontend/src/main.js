import { createApp } from 'vue'
import { createPinia } from 'pinia'
import { IonicVue } from '@ionic/vue'
import router from './router'
import App from './App.vue'

/* Polices embarquées : l'app doit se rendre à l'identique hors ligne
   une fois empaquetée par Capacitor. */
import '@fontsource-variable/archivo'
import '@fontsource/ibm-plex-mono/400.css'
import '@fontsource/ibm-plex-mono/500.css'
import '@fontsource/ibm-plex-mono/600.css'

/* Le CSS d'Ionic est importé depuis style.css, dans une couche dédiée :
   voir la note sur l'ordre des couches. */

import './style.css'

const app = createApp(App)
const pinia = createPinia()

app.use(pinia)
app.use(IonicVue, { mode: 'md' })
app.use(router)

router.isReady().then(() => {
  app.mount('#app')
})
