module Api
  module V1
    class CheckinController < ApplicationController
      before_action :require_manager!

      def collect_remaining
        reservation = Reservation.find(params[:reservation_id])

        embarquer = params[:board].nil? || ActiveModel::Type::Boolean.new.cast(params[:board])
        reservation.encaisser!(
          payment_method: params[:payment_method] || "cash",
          transaction_ref: params[:transaction_ref],
          collected_by: current_user,
          embarquer: embarquer
        )

        render json: {
          message: t(embarquer ? "success.boarded" : "success.collected"),
          reservation: {
            id: reservation.id,
            booking_code: reservation.booking_code,
            passenger_name: reservation.passenger_name,
            seat_number: reservation.seat_number,
            status: reservation.status,
            payment_status: reservation.payment_status,
            total_amount: reservation.total_amount.to_f,
            amount_paid: reservation.amount_paid.to_f,
            amount_due: reservation.amount_due.to_f
          }
        }
      rescue ActiveRecord::RecordNotFound
        render json: { error: t("errors.reservation_not_found") }, status: :not_found
      rescue Reservation::OperationRefusee, ActiveRecord::RecordInvalid => e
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
              amount_paid: reservation.amount_paid.to_f,
              amount_due: reservation.amount_due.to_f,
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
          render json: { valid: false, error: t("errors.invalid_booking_code") }, status: :not_found
        end
      end
    end
  end
end
