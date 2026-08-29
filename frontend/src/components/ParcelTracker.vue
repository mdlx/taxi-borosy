<template>
  <div v-if="parcel">
    <div class="mb-4 flex items-center justify-between gap-2">
      <span class="num text-base font-semibold">{{ parcel.tracking_number }}</span>
      <StatusPill :statut="parcel.status" type="colis" />
    </div>

    <!-- Frise verticale : cinq étapes réparties sur 360 px laissaient 60 px
         par libellé, d'où les textes à 10 px. À la verticale, chaque étape
         reprend sa place et gagne l'information qui manquait : quand. -->
    <ol class="ml-1.5 border-l-[1.5px] border-encre-300 pl-4">
      <li
        v-for="etape in ETAPES"
        :key="etape.cle"
        class="relative pb-3.5 last:pb-0"
        :class="estAVenir(etape.cle) ? 'opacity-50' : ''"
      >
        <span
          class="absolute rounded-full"
          :class="pastilleEtape(etape.cle)"
          aria-hidden="true"
        ></span>
        <b class="block text-sm font-semibold">{{ etape.libelle }}</b>
        <span class="num block text-xs text-encre-500">{{ detailEtape(etape) }}</span>
      </li>
    </ol>

    <div class="carte mt-4 p-3.5">
      <dl class="flex flex-col gap-2.5 text-sm">
        <div class="flex items-baseline justify-between gap-3">
          <dt class="text-encre-500">Itinéraire</dt>
          <dd class="text-right font-semibold">
            {{ parcel.origin_city }} → {{ parcel.destination_city }}
          </dd>
        </div>
        <div v-if="parcel.trip" class="flex items-baseline justify-between gap-3">
          <dt class="text-encre-500">Véhicule</dt>
          <dd class="num text-right">{{ parcel.trip.vehicle }}</dd>
        </div>
        <div class="flex items-baseline justify-between gap-3">
          <dt class="text-encre-500">Expéditeur</dt>
          <dd class="text-right">
            {{ parcel.sender_name }}
            <span class="num block text-xs text-encre-500">{{ parcel.sender_phone }}</span>
          </dd>
        </div>
        <div class="flex items-baseline justify-between gap-3">
          <dt class="text-encre-500">Destinataire</dt>
          <dd class="text-right">
            {{ parcel.receiver_name }}
            <span class="num block text-xs text-encre-500">{{ parcel.receiver_phone }}</span>
          </dd>
        </div>
        <div class="flex items-baseline justify-between gap-3 border-t border-encre-200 pt-2.5">
          <dt class="text-encre-500">{{ parcel.description || 'Colis standard' }}</dt>
          <dd class="num text-right font-semibold">
            {{ parcel.weight_kg }} kg · {{ formatPrix(parcel.price) }} Ar
          </dd>
        </div>
      </dl>
    </div>
  </div>
</template>

<script setup>
import StatusPill from './StatusPill.vue'

const props = defineProps({
  parcel: { type: Object, default: null },
})

const ETAPES = [
  { cle: 'registered', libelle: 'Enregistré au guichet', detail: 'Dépôt' },
  { cle: 'loaded', libelle: 'Chargé dans le véhicule', detail: 'À bord' },
  { cle: 'in_transit', libelle: 'En route', detail: 'Sur la nationale' },
  { cle: 'arrived', libelle: 'Arrivé en gare', detail: 'À retirer' },
  { cle: 'delivered', libelle: 'Remis au destinataire', detail: 'Terminé' },
]

const ORDRE = ETAPES.map((e) => e.cle)

function indexCourant() {
  return ORDRE.indexOf(props.parcel?.status)
}

function estFranchie(cle) {
  return ORDRE.indexOf(cle) < indexCourant()
}
function estCourante(cle) {
  return props.parcel?.status === cle
}
function estAVenir(cle) {
  return ORDRE.indexOf(cle) > indexCourant()
}

// L'étape en cours se distingue par un anneau, pas par une animation infinie.
function pastilleEtape(cle) {
  const base = 'left-[-1.4375rem] top-1'
  if (estCourante(cle)) return `${base} size-3.5 border-[3px] border-vetiver-600 bg-white top-0.5 left-[-1.5rem]`
  if (estFranchie(cle)) return `${base} size-2.5 border-[1.5px] border-vetiver-600 bg-vetiver-600`
  return `${base} size-2.5 border-[1.5px] border-encre-300 bg-white`
}

function detailEtape(etape) {
  if (estCourante(etape.cle) || estFranchie(etape.cle)) {
    const ville =
      etape.cle === 'registered' ? props.parcel.origin_city
      : etape.cle === 'arrived' || etape.cle === 'delivered' ? props.parcel.destination_city
      : etape.detail
    return ville
  }
  return '—'
}

function formatPrix(v) {
  return Math.round(v || 0).toLocaleString('fr-FR')
}
</script>
