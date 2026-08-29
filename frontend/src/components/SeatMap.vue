<template>
  <div class="bg-white rounded-2xl border border-slate-200 p-5 shadow-xs">
    <!-- Vehicle Cabin Header (Windshield) -->
    <div class="max-w-md mx-auto">
      <div class="flex items-center justify-between pb-3 mb-4 border-b border-slate-100">
        <div>
          <h3 class="font-bold text-slate-800 text-base flex items-center gap-2">
            <span>🗺️</span> Plan de cabine interactif
          </h3>
          <p class="text-xs text-slate-500">Cliquez sur une place libre en vert pour la sélectionner</p>
        </div>
        <span class="text-xs font-semibold px-2.5 py-1 bg-slate-100 text-slate-700 rounded-full border border-slate-200">
          {{ vehicleTypeLabel }}
        </span>
      </div>

      <!-- Bus / Minibus Shape Frame -->
      <div class="relative bg-slate-100 rounded-3xl p-5 border-4 border-slate-300 shadow-inner">
        <!-- Windshield simulation -->
        <div class="w-full h-8 bg-gradient-to-b from-sky-200 to-sky-100 rounded-t-2xl border-2 border-sky-300 mb-6 flex items-center justify-center text-[11px] font-bold text-sky-800 tracking-wider uppercase shadow-xs">
          Pare-brise Avant
        </div>

        <!-- Seats Grid & Driver -->
        <div class="space-y-3">
          <!-- Render by rows -->
          <div
            v-for="rowIndex in computedRows"
            :key="'row-' + rowIndex"
            class="flex items-center justify-between gap-2"
          >
            <!-- Driver on Row 0 Col 0 -->
            <div
              v-if="rowIndex === 0"
              class="w-14 h-14 rounded-xl bg-slate-800 text-white flex flex-col items-center justify-center border-2 border-slate-700 shadow-sm opacity-90 cursor-not-allowed select-none"
              title="Poste de conduite (Chauffeur)"
            >
              <span class="text-lg leading-none">🧑‍✈️</span>
              <span class="text-[9px] font-bold mt-0.5 tracking-tight">Chauffeur</span>
            </div>

            <!-- Seat items in this row -->
            <div class="flex items-center justify-end gap-2 flex-1">
              <template v-for="seat in getSeatsByRow(rowIndex)" :key="seat.number">
                <button
                  type="button"
                  @click="handleSeatClick(seat)"
                  :disabled="isSeatOccupied(seat.number)"
                  :class="[
                    'w-14 h-14 rounded-xl flex flex-col items-center justify-center font-bold text-xs transition-all relative border-2',
                    getSeatClasses(seat.number)
                  ]"
                >
                  <span class="text-[10px] opacity-75 leading-none">N°</span>
                  <span class="text-sm font-black leading-tight">{{ seat.number }}</span>
                  <span class="text-[8px] font-medium tracking-tight truncate max-w-[48px]">
                    {{ getSeatStatusText(seat.number) }}
                  </span>

                  <!-- Selected Check badge -->
                  <div
                    v-if="selectedSeat === seat.number"
                    class="absolute -top-1.5 -right-1.5 w-5 h-5 bg-blue-600 text-white rounded-full flex items-center justify-center text-[10px] shadow"
                  >
                    ✓
                  </div>
                </button>
              </template>
            </div>
          </div>
        </div>

        <!-- Back of vehicle bumper -->
        <div class="w-full h-3 bg-slate-300 rounded-b-xl mt-6"></div>
      </div>

      <!-- Legend Indicator -->
      <div class="grid grid-cols-2 sm:grid-cols-4 gap-2 mt-4 pt-3 border-t border-slate-100 text-xs">
        <div class="flex items-center gap-1.5">
          <div class="w-3.5 h-3.5 rounded-md bg-emerald-500 border border-emerald-600"></div>
          <span class="text-slate-600">Libre (Disponible)</span>
        </div>
        <div class="flex items-center gap-1.5">
          <div class="w-3.5 h-3.5 rounded-md bg-blue-600 border border-blue-700"></div>
          <span class="text-slate-900 font-semibold">Votre choix</span>
        </div>
        <div class="flex items-center gap-1.5">
          <div class="w-3.5 h-3.5 rounded-md bg-rose-200 border border-rose-300"></div>
          <span class="text-slate-600">Réservé (30% payé)</span>
        </div>
        <div class="flex items-center gap-1.5">
          <div class="w-3.5 h-3.5 rounded-md bg-amber-400 border border-amber-500"></div>
          <span class="text-slate-600">Embarqué</span>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
  layout: {
    type: Object,
    default: () => ({ rows: 6, columns: 4, seats: [] }),
  },
  seatStatusMap: {
    type: Object,
    default: () => ({}),
  },
  selectedSeat: {
    type: [String, Number],
    default: null,
  },
  readOnly: {
    type: Boolean,
    default: false,
  },
})

const emit = defineEmits(['selectSeat'])

const vehicleTypeLabel = computed(() => {
  const t = props.layout?.type
  if (t === 'sprinter_19') return 'Mercedes Sprinter (19 places)'
  if (t === 'minibus_16') return 'Minibus HiAce (16 places)'
  if (t === 'suv_7') return '4x4 Tout-terrain (7 places)'
  return 'Véhicule standard'
})

const computedRows = computed(() => {
  const seats = props.layout?.seats || []
  if (seats.length === 0) return [0, 1, 2, 3, 4, 5]
  const maxRow = Math.max(...seats.map((s) => s.row || 0), 0)
  return Array.from({ length: maxRow + 1 }, (_, i) => i)
})

function getSeatsByRow(rowIndex) {
  const seats = props.layout?.seats || []
  return seats.filter((s) => s.row === rowIndex).sort((a, b) => (a.col || 0) - (b.col || 0))
}

function isSeatOccupied(seatNumber) {
  if (props.readOnly) return true
  const status = props.seatStatusMap[seatNumber]?.status
  return status === 'pending' || status === 'confirmed' || status === 'boarded'
}

function getSeatStatusText(seatNumber) {
  if (props.selectedSeat === seatNumber) return 'Choisi'
  const info = props.seatStatusMap[seatNumber]
  if (!info) return 'Libre'
  if (info.status === 'boarded') return 'Embarqué'
  if (info.status === 'confirmed' || info.status === 'pending') return 'Occupé'
  return 'Libre'
}

function getSeatClasses(seatNumber) {
  const isSelected = props.selectedSeat === seatNumber
  if (isSelected) {
    return 'bg-blue-600 border-blue-700 text-white shadow-md ring-4 ring-blue-300/50 scale-105 z-10 animate-pulse'
  }

  const info = props.seatStatusMap[seatNumber]
  if (!info) {
    return 'bg-emerald-50 hover:bg-emerald-100 border-emerald-400 text-emerald-800 hover:scale-105 cursor-pointer shadow-xs active:scale-95'
  }

  if (info.status === 'boarded') {
    return 'bg-amber-100 border-amber-300 text-amber-800 cursor-not-allowed opacity-80'
  }

  if (info.status === 'confirmed' || info.status === 'pending') {
    return 'bg-rose-100 border-rose-200 text-rose-800 cursor-not-allowed opacity-75'
  }

  return 'bg-emerald-50 border-emerald-400 text-emerald-800'
}

function handleSeatClick(seat) {
  if (props.readOnly || isSeatOccupied(seat.number)) return
  emit('selectSeat', seat.number)
}
</script>
