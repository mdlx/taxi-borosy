<template>
  <ion-page>
    <ion-content>
      <div class="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div class="flex items-center gap-3 mb-6">
          <router-link :to="`/trip/${route.params.id}/seats`" class="p-2 rounded-xl bg-white border border-slate-200 text-slate-700 hover:bg-slate-50 transition">
            ← Modifier le siège
          </router-link>
          <div>
            <h1 class="text-2xl font-black text-slate-900 tracking-tight">Règlement de l'acompte (30%)</h1>
            <p class="text-xs text-slate-500">Complétez vos coordonnées et confirmez le paiement de l'avance</p>
          </div>
        </div>

        <!-- Success Confirmation View -->
        <div v-if="confirmedBooking" class="bg-white rounded-3xl border border-slate-200 p-8 shadow-xl text-center space-y-6">
          <div class="w-16 h-16 bg-emerald-100 text-emerald-600 rounded-full flex items-center justify-center text-3xl mx-auto animate-bounce">
            ✓
          </div>

          <div>
            <span class="text-xs font-bold uppercase tracking-wider text-emerald-600">Paiement validé avec succès</span>
            <h2 class="text-2xl font-black text-slate-900 mt-1">Votre réservation est confirmée !</h2>
            <p class="text-sm text-slate-600 mt-1">
              Code de réservation : <strong class="text-amber-600 font-mono text-base">{{ confirmedBooking.booking_code }}</strong>
            </p>
          </div>

          <!-- Ticket preview card -->
          <div class="bg-slate-50 border border-slate-200 rounded-2xl p-5 text-left space-y-3">
            <div class="flex items-center justify-between border-b border-slate-200 pb-3">
              <div>
                <p class="text-xs text-slate-400">Passager</p>
                <p class="font-bold text-slate-900 text-sm">{{ confirmedBooking.passenger_name }} ({{ confirmedBooking.passenger_phone }})</p>
              </div>
              <div class="text-right">
                <p class="text-xs text-slate-400">Siège attribué</p>
                <p class="font-black text-lg text-blue-600">Place N° {{ confirmedBooking.seat_number }}</p>
              </div>
            </div>

            <div class="grid grid-cols-2 gap-4 text-xs">
              <div>
                <p class="text-slate-400">Trajet</p>
                <p class="font-bold text-slate-800">{{ confirmedBooking.trip?.departure_city }} ➔ {{ confirmedBooking.trip?.arrival_city }}</p>
              </div>
              <div>
                <p class="text-slate-400">Acompte 30% Payé</p>
                <p class="font-black text-emerald-600">{{ Math.round(confirmedBooking.deposit_amount).toLocaleString('fr-FR') }} Ar</p>
              </div>
            </div>

            <!-- 70% remaining notice -->
            <div class="p-3 bg-amber-50 border border-amber-200 rounded-xl flex items-center justify-between text-xs">
              <span class="font-bold text-amber-900">Solde restant (70%) :</span>
              <span class="font-black text-amber-900 text-sm">
                {{ Math.round(confirmedBooking.remaining_amount).toLocaleString('fr-FR') }} Ar (à régler à l'embarquement)
              </span>
            </div>
          </div>

          <div class="flex items-center justify-center gap-3">
            <router-link
              to="/my-bookings"
              class="px-6 py-3 bg-slate-900 hover:bg-slate-800 text-white font-bold rounded-xl text-sm transition shadow"
            >
              Voir mes billets
            </router-link>
            <router-link
              to="/search"
              class="px-6 py-3 bg-slate-100 hover:bg-slate-200 text-slate-800 font-bold rounded-xl text-sm transition"
            >
              Autre voyage
            </router-link>
          </div>
        </div>

        <!-- Booking Form -->
        <div v-else class="grid grid-cols-1 md:grid-cols-3 gap-6 items-start">
          <div class="md:col-span-2 space-y-6">
            <!-- Passenger details form -->
            <div class="bg-white rounded-2xl border border-slate-200 p-6 shadow-xs space-y-4">
              <h3 class="text-base font-bold text-slate-900 flex items-center gap-2">
                <span>👤</span> Informations du passager
              </h3>

              <div>
                <label class="block text-xs font-bold text-slate-700 mb-1">Nom et prénom complet *</label>
                <input
                  v-model="form.passengerName"
                  required
                  placeholder="ex: Faly Rasolofo"
                  class="w-full px-4 py-2.5 rounded-xl border border-slate-300 text-sm font-medium focus:ring-2 focus:ring-amber-500 focus:outline-none"
                />
              </div>

              <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                  <label class="block text-xs font-bold text-slate-700 mb-1">Numéro de téléphone *</label>
                  <input
                    v-model="form.passengerPhone"
                    required
                    placeholder="+261 34 00 000 00"
                    class="w-full px-4 py-2.5 rounded-xl border border-slate-300 text-sm font-medium focus:ring-2 focus:ring-amber-500 focus:outline-none"
                  />
                </div>

                <div>
                  <label class="block text-xs font-bold text-slate-700 mb-1">N° CIN (Carte d'identité)</label>
                  <input
                    v-model="form.passengerCin"
                    placeholder="101 221 445 612"
                    class="w-full px-4 py-2.5 rounded-xl border border-slate-300 text-sm font-medium focus:ring-2 focus:ring-amber-500 focus:outline-none"
                  />
                </div>
              </div>
            </div>

            <!-- Payment Method Selection for 30% advance -->
            <div class="bg-white rounded-2xl border border-slate-200 p-6 shadow-xs space-y-4">
              <h3 class="text-base font-bold text-slate-900 flex items-center gap-2">
                <span>💳</span> Mode de paiement de l'acompte (30%)
              </h3>

              <div class="grid grid-cols-3 gap-3">
                <button
                  type="button"
                  @click="form.paymentMethod = 'mvola'"
                  :class="[
                    'p-3.5 rounded-2xl border text-center font-bold text-xs transition flex flex-col items-center gap-1.5',
                    form.paymentMethod === 'mvola' ? 'border-amber-500 bg-amber-50/70 text-amber-900 ring-2 ring-amber-300' : 'border-slate-200 text-slate-700 hover:bg-slate-50'
                  ]"
                >
                  <span class="text-2xl">🟡</span>
                  <span>MVola</span>
                  <span class="text-[10px] text-slate-400">Telma Money</span>
                </button>

                <button
                  type="button"
                  @click="form.paymentMethod = 'orange_money'"
                  :class="[
                    'p-3.5 rounded-2xl border text-center font-bold text-xs transition flex flex-col items-center gap-1.5',
                    form.paymentMethod === 'orange_money' ? 'border-orange-500 bg-orange-50/70 text-orange-900 ring-2 ring-orange-300' : 'border-slate-200 text-slate-700 hover:bg-slate-50'
                  ]"
                >
                  <span class="text-2xl">🟠</span>
                  <span>Orange Money</span>
                  <span class="text-[10px] text-slate-400">Orange Madagascar</span>
                </button>

                <button
                  type="button"
                  @click="form.paymentMethod = 'airtel_money'"
                  :class="[
                    'p-3.5 rounded-2xl border text-center font-bold text-xs transition flex flex-col items-center gap-1.5',
                    form.paymentMethod === 'airtel_money' ? 'border-red-500 bg-red-50/70 text-red-900 ring-2 ring-red-300' : 'border-slate-200 text-slate-700 hover:bg-slate-50'
                  ]"
                >
                  <span class="text-2xl">🔴</span>
                  <span>Airtel Money</span>
                  <span class="text-[10px] text-slate-400">Airtel Mada</span>
                </button>
              </div>
            </div>
          </div>

          <!-- Sidebar Summary -->
          <div class="bg-white rounded-2xl border border-slate-200 p-6 shadow-md space-y-5">
            <h3 class="font-black text-slate-900 text-base pb-3 border-b border-slate-100">
              Récapitulatif financier
            </h3>

            <div class="space-y-2 text-xs">
              <div class="flex justify-between">
                <span class="text-slate-500">Siège :</span>
                <span class="font-bold text-blue-600">Place N° {{ seatNumber }}</span>
              </div>
              <div class="flex justify-between">
                <span class="text-slate-500">Prix total billet :</span>
                <span class="font-bold text-slate-800">{{ Math.round(totalPrice).toLocaleString('fr-FR') }} Ar</span>
              </div>
            </div>

            <div class="p-3 bg-amber-500 text-white rounded-xl shadow-xs">
              <div class="flex justify-between items-center text-xs">
                <span class="font-bold uppercase tracking-wider">Acompte à payer :</span>
                <span class="text-xl font-black">{{ Math.round(depositAmount).toLocaleString('fr-FR') }} Ar</span>
              </div>
              <p class="text-[10px] text-amber-100 mt-1">30% du billet pour bloquer la place</p>
            </div>

            <div class="flex justify-between text-xs text-slate-500">
              <span>Solde à la gare (70%) :</span>
              <span class="font-bold text-slate-700">{{ Math.round(remainingAmount).toLocaleString('fr-FR') }} Ar</span>
            </div>

            <!-- Submit Payment Button -->
            <button
              @click="submitPayment"
              :disabled="bookingsStore.loading || !form.passengerName || !form.passengerPhone"
              class="w-full py-3.5 rounded-xl font-black text-sm bg-gradient-to-r from-emerald-500 to-teal-600 hover:from-emerald-600 hover:to-teal-700 text-white shadow-lg shadow-emerald-500/25 transition transform active:scale-95 disabled:opacity-50 flex items-center justify-center gap-2"
            >
              <span>{{ bookingsStore.loading ? 'Traitement du paiement...' : 'Payer l\'acompte et valider' }}</span>
              <span>✓</span>
            </button>

            <p class="text-[10px] text-slate-400 text-center">
              Paiement sécurisé et instantané via passerelle Mobile Money
            </p>
          </div>
        </div>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup>
import { IonPage, IonContent } from '@ionic/vue'
import { reactive, ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useTripsStore } from '../../stores/trips'
import { useBookingsStore } from '../../stores/bookings'
import { useAuthStore } from '../../stores/auth'

const route = useRoute()
const router = useRouter()
const tripsStore = useTripsStore()
const bookingsStore = useBookingsStore()
const authStore = useAuthStore()

const seatNumber = ref(route.query.seat || '1')
const confirmedBooking = ref(null)

const form = reactive({
  passengerName: authStore.userName !== 'Utilisateur' ? authStore.userName : '',
  passengerPhone: authStore.user?.phone_number || '',
  passengerCin: '',
  paymentMethod: 'mvola',
})

onMounted(async () => {
  if (!tripsStore.currentTrip) {
    await tripsStore.fetchTripById(route.params.id)
  }
})

const trip = computed(() => tripsStore.currentTrip)
const totalPrice = computed(() => trip.value?.price_per_seat || 45000)
const depositAmount = computed(() => trip.value?.deposit_price || (totalPrice.value * 0.30))
const remainingAmount = computed(() => trip.value?.remaining_price || (totalPrice.value * 0.70))

async function submitPayment() {
  try {
    const data = await bookingsStore.createBooking(route.params.id, {
      seatNumber: seatNumber.value,
      passengerName: form.passengerName,
      passengerPhone: form.passengerPhone,
      passengerCin: form.passengerCin,
      paymentMethod: form.paymentMethod,
      payNow: true,
    })
    confirmedBooking.value = data.reservation
  } catch (err) {
    alert(err.response?.data?.error || 'Erreur lors de la réservation')
  }
}
</script>
