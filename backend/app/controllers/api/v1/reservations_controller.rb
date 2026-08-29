module Api
  module V1
    class ReservationsController < ApplicationController
      # Accepte une place (seat_number) ou plusieurs (seat_numbers), pour un
      # groupe qui voyage ensemble. Les places d'un même groupe sont réservées
      # dans une seule transaction : sans cela, une place prise entre deux
      # appels laisserait le groupe avec deux sièges sur trois, déjà payés.
      def create
        trip = Trip.find(params[:trip_id])
        numeros = numeros_de_place

        if numeros.empty?
          return render json: { error: "Aucune place sélectionnée" }, status: :unprocessable_entity
        end

        reservations = []

        ActiveRecord::Base.transaction do
          numeros.each do |numero|
            reservation = trip.reservations.build(
              reservation_params.merge(seat_number: numero)
            )
            reservation.user = current_user if current_user

            unless reservation.save
              raise ActiveRecord::Rollback,
                    "Place #{numero} : #{reservation.errors.full_messages.join(', ')}"
            end

            if params[:pay_now] != false
              reservation.confirm_deposit!(
                payment_method: params[:payment_method] || "mvola",
                transaction_ref: params[:transaction_ref],
                collected_by: current_user&.manager? ? current_user : nil
              )
            end

            reservations << reservation
          end
        end

        if reservations.size != numeros.size
          return render json: { error: message_echec(trip, numeros) }, status: :unprocessable_entity
        end

        render json: {
          message: message_succes(reservations.size),
          # `reservation` reste au singulier pour les clients existants.
          reservation: serialize_reservation(reservations.first),
          reservations: reservations.map { |r| serialize_reservation(r) }
        }, status: :created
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

      # Places demandées, dédoublonnées en conservant l'ordre de sélection.
      def numeros_de_place
        bruts = params[:seat_numbers] || params.dig(:reservation, :seat_numbers)
        bruts = Array(bruts).presence || [ params.dig(:reservation, :seat_number) ]
        bruts.compact_blank.map(&:to_s).uniq
      end

      def message_succes(nombre)
        return "Réservation enregistrée avec succès !" if nombre == 1

        "#{nombre} places réservées avec succès !"
      end

      # La transaction est annulée en bloc : on indique lesquelles ont manqué
      # plutôt qu'un « erreur lors de la réservation » sans objet.
      def message_echec(trip, numeros)
        prises = trip.reservations.where(seat_number: numeros)
                     .where.not(status: "cancelled")
                     .pluck(:seat_number)

        if prises.any?
          "Place#{'s' if prises.size > 1} #{prises.join(', ')} déjà réservée#{'s' if prises.size > 1}. " \
            "Aucune place n'a été débitée, choisissez-en d'autres."
        else
          "La réservation a échoué. Aucune place n'a été débitée."
        end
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
