<template>
  <!-- La rareté se lit sans lire un chiffre. C'était le meilleur élément
       visuel de l'application, cantonné à un seul écran. -->
  <div class="flex min-w-0 items-center gap-2">
    <span class="block h-[5px] flex-1 overflow-hidden rounded-[2px] bg-encre-100">
      <i class="block h-full rounded-[2px]" :class="couleur" :style="{ width: `${pourcentage}%` }"></i>
    </span>
    <b class="num shrink-0 text-xs font-medium text-encre-700">{{ occupees }}/{{ total }}</b>
  </div>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
  occupees: { type: Number, default: 0 },
  total: { type: Number, default: 0 },
})

const pourcentage = computed(() => {
  if (!props.total) return 0
  return Math.min(100, Math.round((props.occupees / props.total) * 100))
})

// Un départ sans aucune vente est un problème d'exploitation, pas un détail.
const couleur = computed(() => (props.occupees === 0 ? 'bg-brique-600' : 'bg-vetiver-600'))
</script>
