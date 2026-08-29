<template>
  <!-- Ligne de départ à trois registres : l'heure (colonne fixe, en mono, qui
       sert de rail de lecture), l'identité de la course, la mesure.
       Quatre écrans affichaient la même chose en quatre mises en page. -->
  <component
    :is="lien ? 'router-link' : 'div'"
    :to="lien || undefined"
    class="flex items-start gap-3 bg-white px-3.5 py-3 text-left"
    :class="[surligne ? 'bg-vetiver-100' : '', lien ? 'active:bg-encre-100' : '']"
  >
    <div class="w-[3.25rem] shrink-0">
      <b class="num block whitespace-nowrap text-base font-semibold leading-tight">{{ heure }}</b>
      <span class="num block whitespace-nowrap text-[0.6875rem] leading-tight text-encre-500">
        {{ sousHeure }}
      </span>
    </div>

    <div class="min-w-0 flex-1">
      <div class="flex items-start justify-between gap-2">
        <span class="truncate text-sm font-semibold">
          {{ abreger(trip.departure_city) }} → {{ abreger(trip.arrival_city) }}
        </span>
        <StatusPill :statut="trip.status" type="trajet" />
      </div>

      <p class="mt-0.5 truncate text-xs text-encre-500">
        {{ trip.vehicle?.brand }} {{ trip.vehicle?.model }} ·
        <span class="num">{{ trip.vehicle?.registration_number }}</span>
      </p>

      <div class="mt-2 flex items-center gap-3">
        <OccupancyGauge :occupees="placesOccupees" :total="trip.total_seats" class="max-w-[130px]" />
        <span class="num ml-auto shrink-0 text-sm font-semibold">
          {{ formatPrix(trip.price_per_seat) }} Ar
        </span>
      </div>

      <slot />
    </div>
  </component>
</template>

<script setup>
import { computed } from 'vue'
import StatusPill from './StatusPill.vue'
import OccupancyGauge from './OccupancyGauge.vue'

const props = defineProps({
  trip: { type: Object, required: true },
  lien: { type: [String, Object], default: null },
  surligne: { type: Boolean, default: false },
  /** true = affiche la date sous l'heure, false = le quai */
  avecDate: { type: Boolean, default: false },
})

const heure = computed(() =>
  new Date(props.trip.departure_time).toLocaleTimeString('fr-FR', {
    hour: '2-digit',
    minute: '2-digit',
  }),
)

const sousHeure = computed(() => {
  if (props.avecDate) {
    return new Date(props.trip.departure_time).toLocaleDateString('fr-FR', {
      day: 'numeric',
      month: 'short',
    })
  }
  return quai.value
})

// Le quai vit dans `notes`, en texte libre. On en extrait ce qui ressemble à
// un identifiant de quai, sinon on n'affiche rien plutôt qu'une phrase tronquée.
const quai = computed(() => {
  const m = /\b(?:quai|emplacement)\s*:?\s*([\w-]{1,4})\b/i.exec(props.trip.notes || '')
  return m ? `quai ${m[1]}` : ''
})

const placesOccupees = computed(
  () => (props.trip.total_seats || 0) - (props.trip.available_seats_count || 0),
)

function abreger(ville) {
  return ville === 'Antananarivo' ? 'Tana' : ville
}

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>
