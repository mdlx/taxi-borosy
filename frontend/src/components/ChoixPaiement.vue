<template>
  <!-- Demandé à chaque encaissement : la caisse du soir se compte par moyen. -->
  <ion-action-sheet
    :is-open="montant > 0"
    :header="`Encaisser ${Math.round(montant).toLocaleString('fr-FR')} Ar`"
    sub-header="Payé par"
    :buttons="boutons"
    @did-dismiss="emit('ferme')"
  />
</template>

<script setup>
import { IonActionSheet } from '@ionic/vue'
import { MOYENS_DE_PAIEMENT } from '../services/paiement'

/** Somme à encaisser ; 0 = fermé. */
defineProps({ montant: { type: Number, default: 0 } })
const emit = defineEmits(['choisi', 'ferme'])

const boutons = [
  ...MOYENS_DE_PAIEMENT.map((m) => ({ text: m.nom, handler: () => emit('choisi', m.code) })),
  { text: 'Retour', role: 'cancel' },
]
</script>
