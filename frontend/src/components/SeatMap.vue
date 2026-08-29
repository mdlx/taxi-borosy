<template>
  <div>
    <div class="mb-3 flex items-baseline justify-between gap-2">
      <span class="lab">{{ readOnly ? 'Plan de cabine' : 'Touchez les places à réserver' }}</span>
      <span class="text-xs text-encre-500">{{ libelleVehicule }}</span>
    </div>

    <!-- Pas de pare-brise dessiné ni de pare-chocs : l'allée est une gouttière,
         donc « fenêtre » et « couloir » se lisent par position. -->
    <div class="flex flex-col items-center gap-2">
      <div
        v-for="rangee in rangees"
        :key="`r-${rangee}`"
        class="grid items-center gap-2"
        :style="{ gridTemplateColumns: `repeat(${nbColonnes}, 2.75rem)` }"
      >
        <!-- Un volant plutôt qu'un « CHAUF. » à 9 px : à 44 px de large,
             l'abréviation ne tient pas au plancher typographique de 12 px. -->
        <span
          v-if="rangee === 0"
          class="flex size-11 items-center justify-center rounded-controle bg-encre-950 text-encre-50"
          style="grid-column: 1"
          role="img"
          aria-label="Poste de conduite"
          title="Poste de conduite"
        >
          <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6">
            <circle cx="12" cy="12" r="9" />
            <circle cx="12" cy="12" r="3" />
            <path d="M12 9V3M9.5 14.5 5 19M14.5 14.5 19 19" />
          </svg>
        </span>

        <button
          v-for="place in placesDeRangee(rangee)"
          :key="place.number"
          type="button"
          class="size-11 rounded-controle border text-sm font-medium transition"
          :class="[classesPlace(place), estApresAllee(place) ? 'ml-3' : '']"
          :style="{ gridColumn: (place.col ?? 0) + 1 }"
          :disabled="estHorsService(place) || estOccupee(place.number)"
          :aria-label="libelleAccessible(place)"
          :aria-pressed="estChoisie(place.number)"
          @click="choisir(place)"
        >
          <span class="num">{{ place.number }}</span>
        </button>
      </div>
    </div>

    <div class="mt-3 flex flex-wrap items-center gap-3 text-xs text-encre-500">
      <span class="flex items-center gap-1.5">
        <i class="cle border-encre-300 bg-white"></i> Libre
      </span>
      <span class="flex items-center gap-1.5">
        <i class="cle border-dashed border-encre-300 bg-encre-100"></i> Occupée ou hors service
      </span>
      <span class="flex items-center gap-1.5">
        <i class="cle border-vetiver-600 bg-vetiver-600"></i> Vos places
      </span>
    </div>
    <p class="num mt-2 text-center text-xs text-encre-500">
      {{ indexAllee !== null ? '← fenêtre · allée · fenêtre →' : '← fenêtre · milieu · fenêtre →' }}
    </p>
  </div>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
  layout: { type: Object, default: () => ({ rows: 6, columns: 4, seats: [] }) },
  seatStatusMap: { type: Object, default: () => ({}) },
  /** Places choisies. Un groupe qui voyage ensemble en réserve plusieurs. */
  selectedSeats: { type: Array, default: () => [] },
  readOnly: { type: Boolean, default: false },
})

const emit = defineEmits(['selectSeat'])

const LIBELLES = {
  sprinter_19: 'Sprinter · 19 places',
  minibus_16: 'Minibus HiAce · 16 places',
  suv_7: '4×4 tout-terrain · 7 places',
}
const libelleVehicule = computed(() => LIBELLES[props.layout?.type] || 'Véhicule standard')

const places = computed(() => props.layout?.seats || [])

const rangees = computed(() => {
  if (!places.value.length) return []
  const max = Math.max(...places.value.map((s) => s.row || 0), 0)
  return Array.from({ length: max + 1 }, (_, i) => i)
})

/** Colonnes réelles du gabarit, déduites des places elles-mêmes. */
const nbColonnes = computed(() => {
  if (!places.value.length) return 4
  return Math.max(...places.value.map((s) => (s.col ?? 0) + 1), 1)
})

/** Le couloir est déclaré par le plan (`aisle_after` = index de la colonne
    devant laquelle il s'ouvre), et non déduit du nombre de colonnes : un
    Sprinter tient quatre places de front, sans couloir. Il se matérialise par
    un écart, pas par une colonne fantôme — sinon la banquette arrière, qui la
    franchit, désaligne toutes les autres rangées. */
const indexAllee = computed(() => {
  const valeur = props.layout?.aisle_after
  return Number.isInteger(valeur) ? valeur : null
})

function placesDeRangee(rangee) {
  return places.value
    .filter((s) => s.row === rangee)
    .sort((a, b) => (a.col ?? 0) - (b.col ?? 0))
}

function estApresAllee(place) {
  // Toutes les colonnes au-delà de l'allée se décalent : n'en décaler qu'une
  // creuserait l'allée mais resserrerait la colonne suivante.
  return indexAllee.value !== null && (place.col ?? 0) >= indexAllee.value
}

function estChoisie(numero) {
  return props.selectedSeats.includes(numero)
}

/** Une place hors service existe dans la cabine mais n'est pas vendue. */
function estHorsService(place) {
  return place.state === 'disabled'
}

function estOccupee(numero) {
  if (props.readOnly) return true
  const statut = props.seatStatusMap[numero]?.status
  return statut === 'pending' || statut === 'confirmed' || statut === 'boarded'
}

// Trois états seulement, contre quatre couleurs plus une animation.
function classesPlace(place) {
  if (estChoisie(place.number)) {
    return 'border-vetiver-600 bg-vetiver-600 text-white font-semibold'
  }
  if (estHorsService(place) || estOccupee(place.number)) {
    return 'border-dashed border-encre-300 bg-encre-100 text-encre-500 cursor-not-allowed'
  }
  return 'border-encre-300 bg-white text-encre-700 active:bg-vetiver-100'
}

/** Le back-end qualifie déjà chaque place dans `label` (« Place 2 (Avant
    Fenêtre) ») : cette donnée fait foi. La géométrie ne sert que de repli
    pour les gabarits qui ne la renseignent pas. */
function cotePlace(place) {
  const label = (place.label || '').toLowerCase()
  if (label.includes('fenêtre') || label.includes('fenetre')) return 'côté fenêtre'
  if (label.includes('allée') || label.includes('allee') || label.includes('couloir')) {
    return 'côté allée'
  }
  if (label.includes('milieu')) return 'au milieu'
  const col = place.col ?? 0
  if (col === 0 || col === nbColonnes.value - 1) return 'côté fenêtre'
  return indexAllee.value !== null ? 'côté allée' : 'au milieu'
}

function libelleAccessible(place) {
  if (estHorsService(place)) return `Place ${place.number}, hors service`
  if (estOccupee(place.number)) return `Place ${place.number}, occupée`
  const choisie = estChoisie(place.number) ? ', choisie' : ''
  return `Place ${place.number}, libre, ${cotePlace(place)}${choisie}`
}

function choisir(place) {
  if (props.readOnly || estHorsService(place) || estOccupee(place.number)) return
  emit('selectSeat', place.number, cotePlace(place))
}
</script>

<style scoped>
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
