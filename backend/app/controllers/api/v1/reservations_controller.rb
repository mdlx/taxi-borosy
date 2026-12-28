module Api
  module V1
    class ReservationsController < ApplicationController
      before_action :authenticate_user!, only: [ :my_bookings, :cancel, :show ]

      rescue_from Reservation::OperationRefusee, ActiveRecord::RecordInvalid do |e|
        render json: { error: e.message }, status: :unprocessable_entity
      end

      # Au guichet, `pay_now` encaisse le prix entier ; sinon la place est
      # retenue et se règle à la gare. Un voyageur ne peut que retenir une place :
      # lui seul ne peut pas déclarer un billet payé.
      #
      # Accepte une place (seat_number) ou plusieurs (seat_numbers), pour un
      # groupe qui voyage ensemble. Les places d'un même groupe sont réservées
      # dans une seule transaction : sans cela, une place prise entre deux
      # appels laisserait le groupe avec deux sièges sur trois, déjà payés.
      def create
        unless Rails.configuration.x.ouvert_au_public || current_user&.manager?
          return render json: { error: t("errors.booking_closed") }, status: :forbidden
        end

        trip = Trip.find(params[:trip_id])
        numeros = numeros_de_place

        if numeros.empty?
          return render json: { error: t("errors.no_seat_selected") }, status: :unprocessable_entity
        end

        reservations = []
        motif = nil

        ActiveRecord::Base.transaction do
          # Les réservations d'un même départ passent une par une : sans ce
          # verrou, deux clients simultanés obtiendraient la même place.
          trip.lock!

          numeros.each do |numero|
            reservation = trip.reservations.build(
              reservation_params.merge(seat_number: numero)
            )
            reservation.user = current_user if current_user && !current_user.manager?

            unless reservation.save
              motif = reservation.errors[:base].first
              raise ActiveRecord::Rollback
            end

            if current_user&.manager? && ActiveModel::Type::Boolean.new.cast(params[:pay_now])
              reservation.encaisser!(
                payment_method: params[:payment_method] || "cash",
                transaction_ref: params[:transaction_ref],
                collected_by: current_user
              )
            end

            reservations << reservation
          end
        end

        if reservations.size != numeros.size
          return render json: { error: motif || message_echec(trip, numeros) }, status: :unprocessable_entity
        end

        render json: {
          message: message_succes(reservations.size),
          # `reservation` reste au singulier pour les clients existants.
          reservation: serialize_reservation(reservations.first),
          reservations: reservations.map { |r| serialize_reservation(r) }
        }, status: :created
      rescue ActiveRecord::RecordNotFound
        render json: { error: t("errors.trip_not_found") }, status: :not_found
      rescue ActiveRecord::RecordNotUnique
        # L'index unique a tranché là où le verrou applicatif ne couvrait pas :
        # la place vient d'être prise entre-temps.
        render json: { error: t("errors.seat_race") }, status: :unprocessable_entity
      end

      def my_bookings
        reservations = current_user.reservations.includes(trip: :vehicle).order(created_at: :desc)

        render json: reservations.map { |r| serialize_reservation(r) }
      end

      # Le code du billet est un justificatif, pas une clé : il n'ouvre que
      # les billets de celui qui le présente, connecté. Le guichet, lui,
      # ouvre n'importe quel code depuis son manifeste. Sans cette borne, le
      # code (six caractères) se devine et livre nom, téléphone et CIN.
      def show
        accessible = reservations_accessibles.includes(trip: :vehicle, payments: :collected_by)
        reservation = accessible.find_by(booking_code: params[:id].to_s.strip.upcase)
        reservation ||= accessible.find(params[:id])

        render json: serialize_reservation(reservation, detailed: true)
      rescue ActiveRecord::RecordNotFound
        render json: { error: t("errors.reservation_not_found") }, status: :not_found
      end

      def cancel
        reservation = reservations_accessibles.find(params[:id])
        rembourse = reservation.cancel!(agent: current_user)
        render json: { message: t("success.reservation_cancelled"), refund_amount: rembourse.to_f, reservation: serialize_reservation(reservation) }
      rescue ActiveRecord::RecordNotFound
        render json: { error: t("errors.reservation_not_found") }, status: :not_found
      end

      private

      # Le chef de gare voit tout, un voyageur seulement ce qu'il a réservé.
      # Le reste répond 404, pour ne pas confirmer qu'un identifiant existe.
      def reservations_accessibles
        return Reservation.none if current_user.nil?

        current_user.manager? ? Reservation.all : current_user.reservations
      end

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
        t("success.reservation_created")
      end

      # La transaction est annulée en bloc : on indique lesquelles ont manqué
      # plutôt qu'un « erreur lors de la réservation » sans objet.
      def message_echec(trip, numeros)
        prises = trip.reservations.where(seat_number: numeros)
                     .where.not(status: "cancelled")
                     .pluck(:seat_number)

        if prises.any?
          t("errors.seats_taken", seats: prises.join(", "))
        else
          t("errors.reservation_failed")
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
          amount_paid: reservation.amount_paid.to_f,
          amount_due: reservation.amount_due.to_f,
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
