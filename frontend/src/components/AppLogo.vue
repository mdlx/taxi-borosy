<template>
  <span class="inline-flex items-center align-middle" :style="{ gap: `${taille * 0.28}px` }">
    <!-- Le signe est une place vue de dessus : c'est l'unité que l'entreprise
         vend, et c'est ce que dessine déjà le plan de cabine. La couture de
         l'assise tombe à 30 % — l'acompte — et laisse 70 % en dessous. -->
    <svg
      :width="taille"
      :height="taille"
      viewBox="0 0 32 32"
      fill="currentColor"
      role="img"
      :aria-label="mot ? 'Taxi-Borosy' : 'Taxi-Borosy, logo'"
      focusable="false"
    >
      <rect x="8.5" y="3" width="15" height="5.6" rx="2.8" />
      <rect x="3" y="10.4" width="4.6" height="17.6" rx="2.3" />
      <rect x="24.4" y="10.4" width="4.6" height="17.6" rx="2.3" />
      <rect x="9.2" y="10.4" width="13.6" height="4.9" rx="2.4" />
      <rect x="9.2" y="16.5" width="13.6" height="11.5" rx="2.8" />
    </svg>

    <span
      v-if="mot"
      class="mot"
      :style="{ fontSize: `${Math.round(taille * 0.62)}px` }"
      aria-hidden="true"
    >Taxi-Borosy</span>
  </span>
</template>

<script setup>
defineProps({
  /** Côté du signe, en pixels. Le mot suit. */
  taille: { type: Number, default: 32 },
  /** Verrouillage horizontal signe + mot, ou signe seul. */
  mot: { type: Boolean, default: true },
})
</script>

<style scoped>
.mot {
  font-family: var(--font-sans);
  font-weight: 700;
  letter-spacing: -0.03em;
  line-height: 1;
  color: var(--color-encre-950);
  white-space: nowrap;
}
</style>
