<template>
  <ion-modal :is-open="ouvert" @did-dismiss="emit('update:ouvert', false)">
    <div class="flex h-full flex-col bg-encre-950">
      <div class="flex items-center justify-between gap-3 px-3.5 py-3">
        <div class="min-w-0">
          <h2 class="text-base font-semibold text-white">Scanner un billet</h2>
          <p class="truncate text-xs text-encre-300">{{ indication }}</p>
        </div>
        <button type="button" class="btn-scan" @click="emit('update:ouvert', false)">
          Fermer
        </button>
      </div>

      <!-- Le viseur occupe l'écran : à bout de bras, sous le soleil, un petit
           cadre au milieu d'une page blanche est inutilisable. -->
      <div class="relative flex-1 overflow-hidden bg-black">
        <video
          ref="video"
          class="h-full w-full object-cover"
          playsinline
          muted
          autoplay
        ></video>

        <div v-if="etat === 'scrute'" class="viseur" aria-hidden="true">
          <span></span><span></span><span></span><span></span>
        </div>

        <div
          v-if="etat !== 'scrute'"
          class="absolute inset-0 flex flex-col items-center justify-center gap-3 p-6 text-center"
        >
          <ion-spinner v-if="etat === 'demarrage'" name="crescent" class="text-white" />
          <p class="text-sm text-white">{{ message }}</p>
          <button
            v-if="etat === 'refus'"
            type="button"
            class="btn-scan"
            @click="demarrer"
          >
            Réessayer
          </button>
        </div>
      </div>

      <!-- Un code déchiré, un téléphone éteint, une caméra rayée : la saisie
           manuelle n'est pas un repli, c'est la moitié des cas au guichet. -->
      <form class="flex flex-col gap-2 px-3.5 py-3" @submit.prevent="soumettreManuel">
        <label class="block">
          <span class="lab mb-1.5 text-encre-300">Ou saisir le code du billet</span>
          <input
            v-model="codeManuel"
            class="champ num uppercase"
            placeholder="TB-XXXXXX"
            autocapitalize="characters"
            autocomplete="off"
            spellcheck="false"
          />
        </label>
        <button type="submit" class="btn-primaire" :disabled="!codeManuel.trim()">
          Chercher ce billet
        </button>
      </form>
    </div>
  </ion-modal>
</template>

<script setup>
import { ref, watch, onBeforeUnmount } from 'vue'
import { IonModal, IonSpinner } from '@ionic/vue'

const props = defineProps({
  ouvert: { type: Boolean, default: false },
})
const emit = defineEmits(['update:ouvert', 'code'])

const video = ref(null)
const etat = ref('arret') // arret | demarrage | scrute | refus
const message = ref('')
const codeManuel = ref('')

let flux = null
let detecteur = null
let jsQR = null
let minuteur = null
let canvas = null
let relance = null

const indication = ref('Présentez le QR du billet devant la caméra')

/** Le détecteur natif est bien plus rapide ; jsQR prend le relais ailleurs. */
async function preparerDecodeur() {
  if (typeof window.BarcodeDetector === 'function') {
    try {
      const formats = await window.BarcodeDetector.getSupportedFormats()
      if (formats.includes('qr_code')) {
        detecteur = new window.BarcodeDetector({ formats: ['qr_code'] })
        return
      }
    } catch {
      detecteur = null
    }
  }
  jsQR = (await import('jsqr')).default
}

function messagePourErreur(err) {
  const nom = err?.name || ''
  if (nom === 'NotAllowedError') {
    return "L'accès à la caméra a été refusé. Autorisez-le dans les réglages, ou saisissez le code."
  }
  if (nom === 'NotFoundError' || nom === 'OverconstrainedError') {
    return 'Aucune caméra disponible sur cet appareil. Saisissez le code du billet.'
  }
  if (nom === 'NotReadableError') {
    return 'La caméra est déjà utilisée par une autre application.'
  }
  return 'La caméra n’a pas pu démarrer. Saisissez le code du billet.'
}

async function demarrer() {
  if (!navigator.mediaDevices?.getUserMedia) {
    etat.value = 'refus'
    message.value = 'Cet appareil ne permet pas la lecture de QR. Saisissez le code du billet.'
    return
  }

  etat.value = 'demarrage'
  message.value = 'Ouverture de la caméra…'
  // L'autorisation peut rester en attente indéfiniment : au bout de quelques
  // secondes, dire quoi faire plutôt que laisser tourner un sablier.
  relance = setTimeout(() => {
    if (etat.value === 'demarrage') {
      message.value =
        'En attente de l’autorisation caméra. Acceptez-la, ou saisissez le code du billet ci-dessous.'
    }
  }, 6000)

  try {
    flux = await navigator.mediaDevices.getUserMedia({
      video: { facingMode: { ideal: 'environment' }, width: { ideal: 1280 } },
      audio: false,
    })
  } catch (err) {
    etat.value = 'refus'
    message.value = messagePourErreur(err)
    return
  }

  try {
    video.value.srcObject = flux
    await video.value.play()
    await preparerDecodeur()
    etat.value = 'scrute'
    boucler()
  } catch (err) {
    etat.value = 'refus'
    message.value = messagePourErreur(err)
    arreter()
  }
}

// Dix images par seconde suffisent à saisir un code tendu à bout de bras, et
// laissent la batterie tranquille sur une journée de guichet.
function boucler() {
  minuteur = setInterval(analyser, 100)
}

async function analyser() {
  const v = video.value
  if (!v || v.readyState < 2) return

  let texte = null
  if (detecteur) {
    try {
      const trouves = await detecteur.detect(v)
      texte = trouves[0]?.rawValue || null
    } catch {
      texte = null
    }
  } else if (jsQR) {
    canvas ||= document.createElement('canvas')
    const largeur = Math.min(v.videoWidth, 640)
    const echelle = largeur / v.videoWidth || 1
    canvas.width = largeur
    canvas.height = Math.round(v.videoHeight * echelle)
    const ctx = canvas.getContext('2d', { willReadFrequently: true })
    ctx.drawImage(v, 0, 0, canvas.width, canvas.height)
    const image = ctx.getImageData(0, 0, canvas.width, canvas.height)
    texte = jsQR(image.data, image.width, image.height)?.data || null
  }

  if (texte) reussir(texte)
}

function reussir(texte) {
  arreter()
  if (navigator.vibrate) navigator.vibrate(40)
  emit('code', texte)
}

function soumettreManuel() {
  const saisi = codeManuel.value.trim()
  if (!saisi) return
  arreter()
  emit('code', saisi)
  codeManuel.value = ''
}

/** Laisser la caméra ouverte vide la batterie et allume la diode pour rien. */
function arreter() {
  if (relance) {
    clearTimeout(relance)
    relance = null
  }
  if (minuteur) {
    clearInterval(minuteur)
    minuteur = null
  }
  if (flux) {
    flux.getTracks().forEach((piste) => piste.stop())
    flux = null
  }
  if (video.value) video.value.srcObject = null
  etat.value = 'arret'
}

watch(
  () => props.ouvert,
  (ouvert) => (ouvert ? demarrer() : arreter()),
)

onBeforeUnmount(arreter)
</script>

<style scoped>
.btn-scan {
  min-height: 44px;
  padding-inline: 0.85rem;
  border-radius: var(--radius-controle);
  border: 1px solid rgba(255, 255, 255, 0.28);
  color: #fff;
  font-size: 0.875rem;
  font-weight: 600;
}

/* Quatre équerres plutôt qu'un cadre plein : elles guident le cadrage sans
   masquer ce que la caméra voit. */
.viseur {
  position: absolute;
  inset: 50% auto auto 50%;
  width: min(64vw, 260px);
  aspect-ratio: 1;
  transform: translate(-50%, -50%);
}
.viseur span {
  position: absolute;
  width: 30px;
  height: 30px;
  border: 3px solid #fff;
}
.viseur span:nth-child(1) {
  top: 0;
  left: 0;
  border-right: 0;
  border-bottom: 0;
  border-top-left-radius: 8px;
}
.viseur span:nth-child(2) {
  top: 0;
  right: 0;
  border-left: 0;
  border-bottom: 0;
  border-top-right-radius: 8px;
}
.viseur span:nth-child(3) {
  bottom: 0;
  left: 0;
  border-right: 0;
  border-top: 0;
  border-bottom-left-radius: 8px;
}
.viseur span:nth-child(4) {
  bottom: 0;
  right: 0;
  border-left: 0;
  border-top: 0;
  border-bottom-right-radius: 8px;
}
</style>
