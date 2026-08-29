<template>
  <div v-if="parcel" class="bg-white rounded-2xl border border-slate-200 p-6 shadow-xs">
    <!-- Header -->
    <div class="flex flex-wrap items-center justify-between gap-3 pb-4 mb-6 border-b border-slate-100">
      <div>
        <span class="text-xs font-bold text-amber-600 uppercase tracking-wider">Colis & Fret</span>
        <h3 class="text-xl font-black text-slate-900 flex items-center gap-2">
          <span>📦</span> N° {{ parcel.tracking_number }}
        </h3>
      </div>

      <span
        :class="[
          'px-3 py-1 rounded-full text-xs font-black uppercase tracking-wider',
          getStatusBadgeClass(parcel.status)
        ]"
      >
        {{ getStatusLabel(parcel.status) }}
      </span>
    </div>

    <!-- Timeline Stepper -->
    <div class="relative my-8 px-4">
      <div class="hidden sm:block absolute top-1/2 left-8 right-8 h-1 bg-slate-200 -translate-y-1/2 z-0"></div>
      
      <div class="grid grid-cols-1 sm:grid-cols-5 gap-4 relative z-10">
        <div
          v-for="(step, idx) in steps"
          :key="step.key"
          class="flex sm:flex-col items-center gap-3 sm:text-center"
        >
          <div
            :class="[
              'w-9 h-9 rounded-full flex items-center justify-center text-sm font-bold border-2 transition',
              isStepCompleted(step.key)
                ? 'bg-emerald-500 border-emerald-600 text-white shadow-sm'
                : (isStepActive(step.key)
                  ? 'bg-amber-500 border-amber-600 text-white animate-bounce'
                  : 'bg-white border-slate-300 text-slate-400')
            ]"
          >
            <span v-if="isStepCompleted(step.key)">✓</span>
            <span v-else>{{ idx + 1 }}</span>
          </div>

          <div>
            <p :class="['text-xs font-bold', isStepCompleted(step.key) || isStepActive(step.key) ? 'text-slate-900' : 'text-slate-400']">
              {{ step.label }}
            </p>
            <p class="text-[10px] text-slate-400 leading-tight hidden sm:block">{{ step.desc }}</p>
          </div>
        </div>
      </div>
    </div>

    <!-- Parcel Details Grid -->
    <div class="grid grid-cols-1 md:grid-cols-3 gap-4 pt-4 border-t border-slate-100 text-xs">
      <div class="bg-slate-50 p-3 rounded-xl">
        <p class="text-slate-400 font-semibold mb-1">Itinéraire</p>
        <p class="text-sm font-bold text-slate-900">{{ parcel.origin_city }} ➔ {{ parcel.destination_city }}</p>
        <p v-if="parcel.trip" class="text-[11px] text-slate-500 mt-1">Véhicule : {{ parcel.trip.vehicle }}</p>
      </div>

      <div class="bg-slate-50 p-3 rounded-xl">
        <p class="text-slate-400 font-semibold mb-1">Expéditeur</p>
        <p class="text-sm font-bold text-slate-900">{{ parcel.sender_name }}</p>
        <p class="text-[11px] text-slate-600">📞 {{ parcel.sender_phone }}</p>
      </div>

      <div class="bg-slate-50 p-3 rounded-xl">
        <p class="text-slate-400 font-semibold mb-1">Destinataire</p>
        <p class="text-sm font-bold text-slate-900">{{ parcel.receiver_name }}</p>
        <p class="text-[11px] text-slate-600">📞 {{ parcel.receiver_phone }}</p>
      </div>
    </div>

    <!-- Description and Weight -->
    <div class="mt-3 bg-amber-50/60 border border-amber-100 p-3 rounded-xl flex items-center justify-between text-xs">
      <div>
        <span class="font-bold text-amber-900">Description : </span>
        <span class="text-amber-800">{{ parcel.description || 'Colis standard' }}</span>
      </div>
      <div class="font-bold text-slate-800">
        Poids : {{ parcel.weight_kg }} kg • {{ Math.round(parcel.price).toLocaleString('fr-FR') }} Ar
      </div>
    </div>
  </div>
</template>

<script setup>
const props = defineProps({
  parcel: {
    type: Object,
    default: null,
  },
})

const steps = [
  { key: 'registered', label: 'Enregistré', desc: 'Au guichet' },
  { key: 'loaded', label: 'Chargé', desc: 'Dans le véhicule' },
  { key: 'in_transit', label: 'En route', desc: 'Sur la nationale' },
  { key: 'arrived', label: 'Arrivé', desc: 'En gare destination' },
  { key: 'delivered', label: 'Remis', desc: 'Au destinataire' },
]

const statusOrder = ['registered', 'loaded', 'in_transit', 'arrived', 'delivered']

function isStepCompleted(stepKey) {
  if (!props.parcel?.status) return false
  const currentIdx = statusOrder.indexOf(props.parcel.status)
  const stepIdx = statusOrder.indexOf(stepKey)
  return currentIdx > stepIdx
}

function isStepActive(stepKey) {
  return props.parcel?.status === stepKey
}

function getStatusBadgeClass(status) {
  switch (status) {
    case 'delivered':
      return 'bg-emerald-100 text-emerald-800'
    case 'in_transit':
      return 'bg-blue-100 text-blue-800 animate-pulse'
    case 'loaded':
      return 'bg-amber-100 text-amber-800'
    case 'arrived':
      return 'bg-indigo-100 text-indigo-800'
    default:
      return 'bg-slate-100 text-slate-800'
  }
}

function getStatusLabel(status) {
  switch (status) {
    case 'registered': return 'Enregistré au guichet'
    case 'loaded': return 'Chargé dans le véhicule'
    case 'in_transit': return 'En cours d\'acheminement'
    case 'arrived': return 'Arrivé en gare routière'
    case 'delivered': return 'Livré / Retiré'
    default: return status
  }
}
</script>
