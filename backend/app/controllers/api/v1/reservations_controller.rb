module Api
  module V1
    class ReservationsController < ApplicationController
      def create
        trip = Trip.find(params[:trip_id])

        reservation = trip.reservations.build(reservation_params)
        reservation.user = current_user if current_user

        if reservation.save
          # If online booking with 30% advance deposit payment
          if params[:pay_now] != false
            payment_method = params[:payment_method] || "mvola"
            reservation.confirm_deposit!(
              payment_method: payment_method,
              transaction_ref: params[:transaction_ref],
              collected_by: current_user&.manager? ? current_user : nil
            )
          end

          render json: {
            message: "Réservation enregistrée avec succès !",
            reservation: serialize_reservation(reservation)
          }, status: :created
        else
          render json: { error: reservation.errors.full_messages.join(", ") }, status: :unprocessable_entity
        end
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Départ introuvable" }, status: :not_found
      end

      def my_bookings
        if current_user
          reservations = current_user.reservations.includes(trip: :vehicle).order(created_at: :desc)
        elsif params[:phone].present?
          reservations = Reservation.includes(trip: :vehicle).where(passenger_phone: params[:phone]).order(created_at: :desc)
        else
          return render json: { error: "Veuillez vous connecter ou fournir un numéro de téléphone" }, status: :unauthorized
        end

        render json: reservations.map { |r| serialize_reservation(r) }
      end

      def show
        reservation = Reservation.includes(trip: :vehicle, payments: :collected_by).find_by!(booking_code: params[:id]) rescue nil
        reservation ||= Reservation.includes(trip: :vehicle, payments: :collected_by).find(params[:id])

        render json: serialize_reservation(reservation, detailed: true)
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Réservation introuvable" }, status: :not_found
      end

      def pay_deposit
        reservation = Reservation.find(params[:id])
        if reservation.payment_status == "deposit_paid" || reservation.payment_status == "fully_paid"
          return render json: { error: "L'acompte a déjà été réglé" }, status: :unprocessable_entity
        end

        reservation.confirm_deposit!(
          payment_method: params[:payment_method] || "mvola",
          transaction_ref: params[:transaction_ref]
        )

        render json: {
          message: "Acompte de 30% payé avec succès ! Billet validé.",
          reservation: serialize_reservation(reservation)
        }
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Réservation introuvable" }, status: :not_found
      end

      def cancel
        reservation = Reservation.find(params[:id])
        if reservation.status == "boarded"
          return render json: { error: "Impossible d'annuler un passager déjà embarqué" }, status: :unprocessable_entity
        end

        reservation.update!(status: "cancelled")
        render json: { message: "Réservation annulée avec succès", reservation: serialize_reservation(reservation) }
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Réservation introuvable" }, status: :not_found
      end

      private

      def reservation_params
        params.require(:reservation).permit(:seat_number, :passenger_name, :passenger_phone, :passenger_cin)
      end

      def serialize_reservation(reservation, detailed: false)
        data = {
          id: reservation.id,
          booking_code: reservation.booking_code,
          seat_number: reservation.seat_number,
          passenger_name: reservation.passenger_name,
          passenger_phone: reservation.passenger_phone,
          passenger_cin: reservation.passenger_cin,
          total_amount: reservation.total_amount.to_f,
          deposit_amount: reservation.deposit_amount.to_f,
          remaining_amount: reservation.remaining_amount.to_f,
          status: reservation.status,
          payment_status: reservation.payment_status,
          created_at: reservation.created_at,
          trip: {
            id: reservation.trip.id,
            departure_city: reservation.trip.departure_city,
            arrival_city: reservation.trip.arrival_city,
            departure_time: reservation.trip.departure_time,
            status: reservation.trip.status,
            vehicle_registration: reservation.trip.vehicle&.registration_number,
            vehicle_brand: reservation.trip.vehicle&.brand,
            vehicle_model: reservation.trip.vehicle&.model
          }
        }

        if detailed
          data[:payments] = reservation.payments.map do |p|
            {
              id: p.id,
              amount: p.amount.to_f,
              payment_type: p.payment_type,
              payment_method: p.payment_method,
              transaction_ref: p.transaction_ref,
              created_at: p.created_at
            }
          end
        end

        data
      end
    end
  end
end
