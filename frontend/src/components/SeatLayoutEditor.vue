<template>
  <div>
    <div class="mb-3 flex items-baseline justify-between gap-2">
      <span class="lab">Configuration des sièges</span>
      <span class="num text-xs text-encre-500">{{ placesActives.length }} places vendables</span>
    </div>

    <!-- Gabarits courants, puis réglage fin -->
    <div class="mb-3 flex gap-2">
      <button
        v-for="preset in PRESETS"
        :key="preset.cle"
        type="button"
        class="btn-secondaire btn-sm flex-1"
        :class="presetActif === preset.cle ? 'border-vetiver-600 bg-vetiver-100 text-vetiver-600' : ''"
        @click="appliquerPreset(preset)"
      >
        {{ preset.places }} places
      </button>
    </div>

    <div class="mb-3 flex gap-3">
      <div class="flex flex-1 items-center justify-between rounded-controle border border-encre-200 px-2 py-1">
        <span class="text-xs text-encre-500">Rangées</span>
        <span class="flex items-center gap-1">
          <button type="button" class="pas" :disabled="rangees <= 1" @click="reglerRangees(-1)">−</button>
          <b class="num w-5 text-center text-sm">{{ rangees }}</b>
          <button type="button" class="pas" :disabled="rangees >= 10" @click="reglerRangees(1)">+</button>
        </span>
      </div>
      <div class="flex flex-1 items-center justify-between rounded-controle border border-encre-200 px-2 py-1">
        <span class="text-xs text-encre-500">Colonnes</span>
        <span class="flex items-center gap-1">
          <button type="button" class="pas" :disabled="colonnes <= 2" @click="reglerColonnes(-1)">−</button>
          <b class="num w-5 text-center text-sm">{{ colonnes }}</b>
          <button type="button" class="pas" :disabled="colonnes >= 6" @click="reglerColonnes(1)">+</button>
        </span>
      </div>
    </div>

    <!-- Le couloir est l'exception : Sprinter et Crafter chargent quatre
         places de front. -->
    <button
      type="button"
      class="mb-3 flex w-full items-center justify-between gap-3 rounded-controle border border-encre-200 px-3 py-2 text-left"
      role="switch"
      :aria-checked="allee"
      @click="allee = !allee"
    >
      <span class="min-w-0 flex-1">
        <b class="block text-sm font-medium text-encre-950">Couloir central</b>
        <span class="block text-xs text-encre-500">
          {{ allee ? `Écart avant la colonne ${indexAllee + 1}` : 'Places jointives sur toute la largeur' }}
        </span>
      </span>
      <span class="bascule" :class="allee ? 'bascule-active' : ''" aria-hidden="true">
        <i></i>
      </span>
    </button>

    <p class="mb-2.5 text-xs text-encre-500">
      Touchez une case pour changer son état :
      <b class="text-encre-950">vendable</b> → <b class="text-encre-950">hors service</b> →
      <b class="text-encre-950">absente</b>.
    </p>

    <!-- Grille éditable. L'allée reste une gouttière, comme côté voyageur. -->
    <div class="carte overflow-x-auto p-3">
      <div class="mx-auto flex w-max flex-col gap-2">
        <div
          v-for="r in rangees"
          :key="`r-${r - 1}`"
          class="grid gap-2"
          :style="{ gridTemplateColumns: `repeat(${colonnes}, 2.75rem)` }"
        >
          <template v-for="c in colonnes" :key="`c-${r - 1}-${c - 1}`">
            <span
              v-if="estConducteur(r - 1, c - 1)"
              class="flex size-11 items-center justify-center rounded-controle bg-encre-950 text-encre-50"
              :class="decalage(c - 1) ? 'ml-3' : ''"
              role="img"
              aria-label="Poste de conduite"
              title="Poste de conduite"
            >
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6">
                <circle cx="12" cy="12" r="9" /><circle cx="12" cy="12" r="3" />
                <path d="M12 9V3M9.5 14.5 5 19M14.5 14.5 19 19" />
              </svg>
            </span>

            <button
              v-else
              type="button"
              class="size-11 rounded-controle border text-xs font-medium transition"
              :class="[classesCase(r - 1, c - 1), decalage(c - 1) ? 'ml-3' : '']"
              :aria-label="libelleCase(r - 1, c - 1)"
              @click="basculer(r - 1, c - 1)"
            >
              <span v-if="etat(r - 1, c - 1) === 'absente'" class="text-encre-300" aria-hidden="true">+</span>
              <span v-else class="num">{{ reference(r - 1, c - 1) }}</span>
            </button>
          </template>
        </div>
      </div>
    </div>

    <div class="mt-3 flex flex-wrap gap-3 text-xs text-encre-500">
      <span class="flex items-center gap-1.5"><i class="cle border-encre-300 bg-white"></i> Vendable</span>
      <span class="flex items-center gap-1.5"><i class="cle border-dashed border-encre-300 bg-encre-100"></i> Hors service</span>
      <span class="flex items-center gap-1.5"><i class="cle border-dashed border-encre-200 bg-transparent"></i> Absente</span>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, watch } from 'vue'

const props = defineProps({
  /** Plan existant, au format stocké dans vehicles.seat_layout. */
  modelValue: { type: Object, default: null },
})
const emit = defineEmits(['update:modelValue'])

// Quatre places de front, sans couloir : c'est la configuration réelle des
// Sprinter et Crafter en service sur les lignes nationales. 19 places =
// 5 rangées × 4 colonnes moins le poste de conduite.
const PRESETS = [
  { cle: 'suv_7', places: 7, rangees: 3, colonnes: 3, allee: false },
  { cle: 'minibus_16', places: 16, rangees: 5, colonnes: 4, allee: false },
  { cle: 'sprinter_19', places: 19, rangees: 5, colonnes: 4, allee: false },
]

const CONDUCTEUR = { row: 0, col: 0 }

// Les dimensions se déduisent des sièges réels : le plan Sprinter livré par
// l'API annonce columns: 4 alors que sa banquette arrière occupe la colonne 4.
// Se fier à l'en-tête ferait disparaître une place.
function dimensions(plan) {
  const places = plan?.seats || []
  if (!places.length) return { r: plan?.rows || 6, c: plan?.columns || 4 }
  return {
    r: Math.max(plan?.rows || 0, ...places.map((s) => (s.row ?? 0) + 1)),
    c: Math.max(plan?.columns || 0, ...places.map((s) => (s.col ?? 0) + 1)),
  }
}

const dim = dimensions(props.modelValue)
const rangees = ref(dim.r)
const colonnes = ref(dim.c)
/** Un plan sans `aisle_after` n'a pas de couloir : c'est le cas par défaut. */
const allee = ref(Number.isInteger(props.modelValue?.aisle_after))

/** État par case : 'vendable' | 'hors_service' | 'absente'. */
const etats = ref(new Map())

function cle(r, c) {
  return `${r}:${c}`
}

// Un plan déjà enregistré est relu : ce qui n'y figure pas est « absente ».
function chargerDepuis(plan) {
  const carte = new Map()
  if (plan?.seats?.length) {
    for (const place of plan.seats) {
      carte.set(cle(place.row, place.col), place.state === 'disabled' ? 'hors_service' : 'vendable')
    }
  }
  etats.value = carte
}

chargerDepuis(props.modelValue)
if (!props.modelValue?.seats?.length) appliquerPreset(PRESETS[2], false)

function estConducteur(r, c) {
  return r === CONDUCTEUR.row && c === CONDUCTEUR.col
}

function etat(r, c) {
  return etats.value.get(cle(r, c)) || 'absente'
}

// L'allée sépare les deux moitiés, comme dans le plan côté voyageur.
const indexAllee = computed(() => (allee.value ? Math.ceil(colonnes.value / 2) : null))
function decalage(c) {
  return indexAllee.value !== null && c >= indexAllee.value
}

/** Référence lisible : rangée en lettre, colonne en chiffre (A1, B3…). */
function reference(r, c) {
  return `${String.fromCharCode(65 + r)}${c + 1}`
}

function classesCase(r, c) {
  const e = etat(r, c)
  if (e === 'vendable') return 'border-encre-300 bg-white text-encre-700'
  if (e === 'hors_service') return 'border-dashed border-encre-300 bg-encre-100 text-encre-500'
  return 'border-dashed border-encre-200 bg-transparent'
}

function libelleCase(r, c) {
  const e = etat(r, c)
  const mot = e === 'vendable' ? 'vendable' : e === 'hors_service' ? 'hors service' : 'absente'
  return `Place ${reference(r, c)}, ${mot}. Toucher pour changer d’état.`
}

const CYCLE = { vendable: 'hors_service', hors_service: 'absente', absente: 'vendable' }

function basculer(r, c) {
  const suivant = CYCLE[etat(r, c)]
  const carte = new Map(etats.value)
  carte.set(cle(r, c), suivant)
  etats.value = carte
}

function reglerRangees(delta) {
  rangees.value = Math.min(10, Math.max(1, rangees.value + delta))
}
function reglerColonnes(delta) {
  colonnes.value = Math.min(6, Math.max(2, colonnes.value + delta))
}

const presetActif = computed(
  () => PRESETS.find((p) => p.places === placesActives.value.length)?.cle || null,
)

function appliquerPreset(preset, emettre = true) {
  rangees.value = preset.rangees
  colonnes.value = preset.colonnes
  allee.value = preset.allee === true
  const carte = new Map()
  let restantes = preset.places
  for (let r = 0; r < preset.rangees && restantes > 0; r += 1) {
    for (let c = 0; c < preset.colonnes && restantes > 0; c += 1) {
      if (estConducteur(r, c)) continue
      carte.set(cle(r, c), 'vendable')
      restantes -= 1
    }
  }
  etats.value = carte
  if (emettre) emettre_plan()
}

const placesActives = computed(() => {
  const liste = []
  for (let r = 0; r < rangees.value; r += 1) {
    for (let c = 0; c < colonnes.value; c += 1) {
      if (estConducteur(r, c)) continue
      const e = etat(r, c)
      if (e === 'absente') continue
      liste.push({ r, c, etat: e })
    }
  }
  return liste.filter((p) => p.etat === 'vendable')
})

/** Reconstruit le plan au format attendu par l'API. */
function construirePlan() {
  const seats = []
  let numero = 0
  for (let r = 0; r < rangees.value; r += 1) {
    for (let c = 0; c < colonnes.value; c += 1) {
      if (estConducteur(r, c)) continue
      const e = etat(r, c)
      if (e === 'absente') continue
      numero += 1
      seats.push({
        number: String(numero),
        row: r,
        col: c,
        state: e === 'hors_service' ? 'disabled' : 'active',
        // Le côté est déduit de la position, et sert au libellé côté voyageur.
        label: `Place ${numero} (${cote(c)})`,
      })
    }
  }
  return {
    rows: rangees.value,
    columns: colonnes.value,
    type: 'custom',
    aisle_after: indexAllee.value,
    seats,
    driver: { ...CONDUCTEUR, label: 'Chauffeur' },
  }
}

/** Sans couloir, une place centrale est « au milieu », pas « côté allée ». */
function cote(c) {
  if (c === 0 || c === colonnes.value - 1) return 'Fenêtre'
  return indexAllee.value === null ? 'Milieu' : 'Allée'
}

function emettre_plan() {
  emit('update:modelValue', construirePlan())
}

watch([etats, rangees, colonnes, allee], emettre_plan, { deep: true, immediate: true })
</script>

<style scoped>
.pas {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-width: 32px;
  min-height: 32px;
  border-radius: var(--radius-controle);
  background: var(--color-encre-100, #e7ebe6);
  font-size: 1rem;
  line-height: 1;
  color: var(--color-encre-700, #3a4744);
}
.pas:disabled {
  opacity: 0.4;
}
.bascule {
  display: inline-flex;
  align-items: center;
  flex: none;
  width: 44px;
  height: 26px;
  padding: 3px;
  border-radius: 999px;
  background: var(--color-encre-200, #d6dcd7);
  transition: background 0.15s ease;
}
.bascule i {
  display: block;
  width: 20px;
  height: 20px;
  border-radius: 999px;
  background: #fff;
  transition: transform 0.15s ease;
}
.bascule-active {
  background: var(--color-vetiver-600, #0e5b4a);
}
.bascule-active i {
  transform: translateX(18px);
}
.cle {
  display: block;
  width: 0.8125rem;
  height: 0.8125rem;
  flex: none;
  border-radius: 3px;
  border-width: 1px;
  border-style: solid;
}
</style>
