module Api
  module V1
    class CheckinController < ApplicationController
      before_action :require_manager!

      def collect_remaining
        reservation = Reservation.find(params[:reservation_id])

        payment_method = params[:payment_method] || "cash"
        transaction_ref = params[:transaction_ref] || "GUICHET-#{SecureRandom.hex(3).upcase}"

        reservation.collect_remaining_and_board!(
          payment_method: payment_method,
          collected_by: current_user,
          transaction_ref: transaction_ref
        )

        render json: {
          message: "Solde de 70% (#{reservation.remaining_amount} Ar) encaissé avec succès. Passager embarqué !",
          reservation: {
            id: reservation.id,
            booking_code: reservation.booking_code,
            passenger_name: reservation.passenger_name,
            seat_number: reservation.seat_number,
            status: reservation.status,
            payment_status: reservation.payment_status,
            total_amount: reservation.total_amount.to_f,
            deposit_amount: reservation.deposit_amount.to_f,
            remaining_amount: reservation.remaining_amount.to_f
          }
        }
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Réservation introuvable" }, status: :not_found
      rescue => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      def verify_booking
        code = params[:code]&.strip&.upcase
        reservation = Reservation.includes(trip: :vehicle).find_by(booking_code: code)
        if reservation
          render json: {
            valid: true,
            reservation: {
              id: reservation.id,
              booking_code: reservation.booking_code,
              seat_number: reservation.seat_number,
              passenger_name: reservation.passenger_name,
              passenger_phone: reservation.passenger_phone,
              passenger_cin: reservation.passenger_cin,
              status: reservation.status,
              payment_status: reservation.payment_status,
              total_amount: reservation.total_amount.to_f,
              deposit_amount: reservation.deposit_amount.to_f,
              remaining_amount: reservation.remaining_amount.to_f,
              trip: {
                id: reservation.trip.id,
                departure_city: reservation.trip.departure_city,
                arrival_city: reservation.trip.arrival_city,
                departure_time: reservation.trip.departure_time,
                vehicle: reservation.trip.vehicle&.registration_number
              }
            }
          }
        else
          render json: { valid: false, error: "Code de réservation invalide" }, status: :not_found
        end
      end
    end
  end
end
