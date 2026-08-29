<template>
  <div class="bg-white rounded-2xl border border-slate-200 p-5 shadow-xs hover:shadow-md transition-all flex flex-col justify-between group">
    <div>
      <!-- Header: Date, Time & Status -->
      <div class="flex items-center justify-between gap-2 pb-3 mb-3 border-b border-slate-100">
        <div class="flex items-center gap-2">
          <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-bold bg-amber-50 text-amber-800 border border-amber-200">
            🕒 {{ formatDateTime(trip.departure_time) }}
          </span>
          <span
            :class="[
              'text-[11px] font-semibold px-2 py-0.5 rounded-md uppercase tracking-wider',
              trip.status === 'boarding' ? 'bg-amber-100 text-amber-800 animate-pulse' :
              trip.status === 'scheduled' ? 'bg-emerald-50 text-emerald-700' : 'bg-slate-100 text-slate-700'
            ]"
          >
            {{ trip.status === 'boarding' ? 'Embarquement' : (trip.status === 'scheduled' ? 'Programmé' : trip.status) }}
          </span>
        </div>

        <span class="text-xs font-semibold text-slate-500">
          {{ trip.vehicle?.brand }} {{ trip.vehicle?.model }} ({{ trip.vehicle?.registration_number }})
        </span>
      </div>

      <!-- Route: Departure -> Arrival -->
      <div class="flex items-center gap-3 my-3">
        <div class="flex-1">
          <p class="text-xs font-medium text-slate-400 uppercase tracking-wider">Départ</p>
          <h4 class="text-base sm:text-lg font-bold text-slate-900 leading-snug">{{ trip.departure_city }}</h4>
        </div>

        <div class="flex flex-col items-center px-2">
          <span class="text-xs font-bold text-amber-600">➔</span>
          <span class="text-[10px] text-slate-400">Direct</span>
        </div>

        <div class="flex-1 text-right">
          <p class="text-xs font-medium text-slate-400 uppercase tracking-wider">Destination</p>
          <h4 class="text-base sm:text-lg font-bold text-slate-900 leading-snug">{{ trip.arrival_city }}</h4>
        </div>
      </div>

      <!-- Notes / Location if present -->
      <p v-if="trip.notes" class="text-xs text-slate-500 bg-slate-50 p-2 rounded-lg mb-3">
        📍 {{ trip.notes }}
      </p>

      <!-- Availability info -->
      <div class="flex items-center justify-between text-xs py-2 bg-slate-50/75 rounded-xl px-3 mb-4">
        <span class="text-slate-600">Capacité : <strong>{{ trip.total_seats }} places</strong></span>
        <span
          :class="[
            'font-bold px-2 py-0.5 rounded-full',
            trip.available_seats_count > 5 ? 'bg-emerald-100 text-emerald-800' : 'bg-rose-100 text-rose-800'
          ]"
        >
          {{ trip.available_seats_count }} place(s) restante(s)
        </span>
      </div>
    </div>

    <!-- Pricing and Booking Button -->
    <div class="pt-3 border-t border-slate-100 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
      <!-- Price breakdown -->
      <div>
        <div class="flex items-baseline gap-1.5">
          <span class="text-xl sm:text-2xl font-black text-slate-900">{{ formatPrice(trip.price_per_seat) }}</span>
          <span class="text-xs text-slate-500 font-medium">Ar / place</span>
        </div>
        <div class="flex items-center gap-2 text-[11px] text-slate-600 mt-0.5">
          <span class="bg-amber-100 text-amber-900 font-bold px-1.5 py-0.5 rounded">
            Acompte 30% : {{ formatPrice(trip.deposit_price) }} Ar
          </span>
          <span class="text-slate-500">
            (Reste 70% : {{ formatPrice(trip.remaining_price) }} Ar)
          </span>
        </div>
      </div>

      <!-- Book Action -->
      <button
        @click="$emit('selectTrip', trip)"
        :disabled="trip.available_seats_count <= 0 || trip.status === 'completed' || trip.status === 'cancelled'"
        class="w-full sm:w-auto px-5 py-2.5 rounded-xl font-bold text-sm bg-gradient-to-r from-amber-500 to-orange-500 hover:from-amber-600 hover:to-orange-600 text-white shadow-sm shadow-amber-500/20 disabled:opacity-50 disabled:cursor-not-allowed transition transform active:scale-95 flex items-center justify-center gap-2"
      >
        <span>Choisir ma place</span>
        <span>→</span>
      </button>
    </div>
  </div>
</template>

<script setup>
defineProps({
  trip: {
    type: Object,
    required: true,
  },
})

defineEmits(['selectTrip'])

function formatPrice(val) {
  if (!val && val !== 0) return '0'
  return Math.round(val).toLocaleString('fr-FR')
}

function formatDateTime(dtStr) {
  if (!dtStr) return ''
  const d = new Date(dtStr)
  return d.toLocaleDateString('fr-FR', {
    weekday: 'short',
    day: 'numeric',
    month: 'short',
    hour: '2-digit',
    minute: '2-digit',
  })
}
</script>
