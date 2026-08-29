<template>
  <!-- La règle métier centrale du produit est un rapport : elle mérite une
       forme, pas un encadré répété dans six variantes. Plein vétiver = payé,
       hachures ocre = restant dû à la gare. -->
  <div>
    <div
      class="flex overflow-hidden rounded-[3px] border border-encre-200 bg-encre-100"
      :style="{ height: hauteur }"
      role="img"
      :aria-label="`${pourcentagePaye} % réglé, ${formater(restant)} ariary restant à percevoir`"
    >
      <i class="block bg-vetiver-600" :style="{ width: `${pourcentagePaye}%` }"></i>
      <i v-if="restant > 0" class="block du" :style="{ width: `${100 - pourcentagePaye}%` }"></i>
    </div>

    <div v-if="!compact" class="mt-1.5 flex justify-between gap-3 text-xs">
      <span class="text-vetiver-600">
        {{ libellePaye }} <b class="num font-medium">{{ formater(paye) }}&nbsp;Ar</b>
      </span>
      <span v-if="restant > 0" class="text-ocre-600">
        {{ libelleRestant }} <b class="num font-medium">{{ formater(restant) }}&nbsp;Ar</b>
      </span>
      <span v-else class="text-encre-500">Soldé</span>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
  paye: { type: Number, default: 0 },
  total: { type: Number, default: 0 },
  libellePaye: { type: String, default: 'Encaissé ·' },
  libelleRestant: { type: String, default: 'Reste ·' },
  taille: { type: String, default: 'moyen' }, // fin | moyen | epais
  compact: { type: Boolean, default: false },
})

const HAUTEURS = { fin: '6px', moyen: '10px', epais: '14px' }
const hauteur = computed(() => HAUTEURS[props.taille] || HAUTEURS.moyen)

const restant = computed(() => Math.max(0, (props.total || 0) - (props.paye || 0)))
const pourcentagePaye = computed(() => {
  if (!props.total) return 0
  return Math.min(100, Math.round(((props.paye || 0) / props.total) * 100))
})

function formater(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>

<style scoped>
.du {
  background: repeating-linear-gradient(
    135deg,
    var(--color-ocre-600, #8a6318) 0 2px,
    transparent 2px 6px
  );
  opacity: 0.85;
}
</style>
