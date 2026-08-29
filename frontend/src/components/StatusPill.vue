<template>
  <!-- Une pastille, un vocabulaire. Les statuts étaient traduits par des
       ternaires imbriqués recopiés dans quatre vues, avec des libellés qui
       ne concordaient pas d'un écran à l'autre. -->
  <span class="pastille" :class="classe">
    <span v-if="point" class="point" aria-hidden="true"></span>
    {{ libelle }}
  </span>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
  statut: { type: String, default: '' },
  /** trajet | reservation | vehicule | colis */
  type: { type: String, default: 'trajet' },
})

const VOCABULAIRE = {
  trajet: {
    scheduled: ['Programmé', '', false],
    boarding: ['Embarque', 'pastille-ok', true],
    departed: ['Parti', '', false],
    in_progress: ['En route', 'pastille-ok', true],
    completed: ['Terminé', '', false],
    cancelled: ['Annulé', 'pastille-alerte', false],
  },
  reservation: {
    pending: ['En attente', 'pastille-du', false],
    confirmed: ['À embarquer', 'pastille-ok', true],
    boarded: ['À bord', 'pastille-ok', true],
    completed: ['Terminé', '', false],
    cancelled: ['Annulé', 'pastille-alerte', false],
  },
  vehicule: {
    active: ['En service', 'pastille-ok', true],
    maintenance: ['Atelier', 'pastille-du', true],
    inactive: ['Hors service', '', false],
  },
  colis: {
    registered: ['Enregistré', '', false],
    loaded: ['Chargé', 'pastille-du', false],
    in_transit: ['En route', 'pastille-ok', true],
    arrived: ['Arrivé', 'pastille-ok', false],
    delivered: ['Remis', '', false],
  },
}

const entree = computed(() => VOCABULAIRE[props.type]?.[props.statut] || [props.statut, '', false])
const libelle = computed(() => entree.value[0])
const classe = computed(() => entree.value[1])
const point = computed(() => entree.value[2])
</script>
