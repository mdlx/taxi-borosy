<template>
  <ion-header class="ion-no-border">
    <ion-toolbar>
      <ion-buttons v-if="backHref" slot="start">
        <ion-back-button :default-href="backHref" text="" />
      </ion-buttons>

      <div class="min-w-0 flex-1">
        <h1 class="truncate text-[1.0625rem] font-semibold leading-tight text-encre-950">
          {{ titre }}
        </h1>
        <p v-if="sousTitre" class="truncate text-xs leading-tight text-encre-500">
          {{ sousTitre }}
        </p>
      </div>

      <ion-buttons slot="end">
        <slot name="actions" />
        <DemoSwitcher v-if="demo" />
      </ion-buttons>
    </ion-toolbar>
  </ion-header>
</template>

<script setup>
import { IonHeader, IonToolbar, IonButtons, IonBackButton } from '@ionic/vue'
import DemoSwitcher from './DemoSwitcher.vue'

defineProps({
  titre: { type: String, required: true },
  sousTitre: { type: String, default: '' },
  /** Chemin de repli du bouton retour ; absent = pas de bouton. */
  backHref: { type: String, default: '' },
  demo: { type: Boolean, default: false },
})
</script>

<style scoped>
ion-toolbar {
  --background: #ffffff;
  --border-color: #d6dcd7;
  display: flex;
}
</style>
