module Api
  module V1
    class TripsController < ApplicationController
      before_action :authenticate_user!, only: [ :create, :update, :destroy, :manifest ]
      # Tant que l'application ne sert qu'aux guichets, l'API ne détaille plus
      # ses départs : la recherche publique n'existe que si elle est ouverte.
      before_action :exiger_la_connexion_si_ferme, only: [ :index, :show ]

      def index
        trips = Trip.includes(:vehicle, :created_by, :reservations).order(departure_time: :asc)

        if params[:departure_city].present?
          trips = trips.where("LOWER(departure_city) LIKE ?", "%#{params[:departure_city].strip.downcase}%")
        end

        if params[:arrival_city].present?
          trips = trips.where("LOWER(arrival_city) LIKE ?", "%#{params[:arrival_city].strip.downcase}%")
        end

        if params[:date].present?
          date = Date.parse(params[:date]) rescue nil
          if date
            trips = trips.where(departure_time: date.beginning_of_day..date.end_of_day)
          end
        end

        if params[:status].present?
          trips = trips.where(status: params[:status])
        end

        if params[:owner_id].present? || (current_user&.vehicle_owner? && params[:my_trips].to_s == "true")
          owner_id = params[:owner_id] || current_user.id
          trips = trips.joins(:vehicle).where(vehicles: { owner_id: owner_id })
        end

        render json: trips.map { |t| serialize_trip(t) }
      end

      def show
        trip = Trip.includes(:vehicle, :reservations).find(params[:id])
        render json: serialize_trip(trip, detailed: true)
      rescue ActiveRecord::RecordNotFound
        render json: { error: t("errors.trip_not_found_alt") }, status: :not_found
      end

      def create
        require_vehicle_owner_or_manager!
        return if performed?

        trip = Trip.new(trip_params)
        trip.created_by = current_user

        vehicle = Vehicle.find_by(id: params[:vehicle_id])
        unless vehicle
          render json: { error: t("errors.vehicle_not_found") }, status: :unprocessable_entity
          return
        end

        if current_user.vehicle_owner? && vehicle.owner_id != current_user.id
          render json: { error: t("errors.own_vehicles_only") }, status: :forbidden
          return
        end

        trip.vehicle = vehicle

        if trip.save
          render json: serialize_trip(trip, detailed: true), status: :created
        else
          render json: { error: trip.errors.full_messages.join(", ") }, status: :unprocessable_entity
        end
      end

      def update
        trip = Trip.find(params[:id])

        is_owner = trip.vehicle.owner_id == current_user.id
        unless current_user.manager? || is_owner
          render json: { error: t("errors.not_authorized") }, status: :forbidden
          return
        end

        modifs = trip_params

        # Annuler par ce chemin laisserait les billets payés sans remboursement.
        if modifs[:status] == "cancelled"
          annuler_avec_ses_billets(trip)
          return render json: serialize_trip(trip, detailed: true)
        end

        # Un départ qui porte des billets vendus ne change plus que d'état ou
        # de note : déplacer l'heure ou la destination après coup ferait
        # voyager des passagers déjà payés.
        if trip.active_reservations.exists?
          ecarts = modifs.keys - %w[status notes]
          if ecarts.any?
            return render json: { error: t("errors.trip_has_tickets") }, status: :unprocessable_entity
          end
        end

        # Le véhicule se change sans billets vendus, et seulement parmi ceux
        # du propriétaire : le contrôle de tout à l'heure portait sur l'ancien
        # véhicule, ce qui laissait réaffecter un départ sur la flotte d'autrui.
        if modifs.key?("vehicle_id")
          nouveau = Vehicle.find_by(id: modifs[:vehicle_id])
          if nouveau.nil?
            return render json: { error: t("errors.vehicle_not_found") }, status: :unprocessable_entity
          end
          if current_user.vehicle_owner? && nouveau.owner_id != current_user.id
            return render json: { error: t("errors.own_vehicles_only") }, status: :forbidden
          end
        end

        if trip.update(modifs)
          render json: serialize_trip(trip, detailed: true)
        else
          render json: { error: trip.errors.full_messages.join(", ") }, status: :unprocessable_entity
        end
      rescue ActiveRecord::RecordNotFound
        render json: { error: t("errors.trip_not_found_alt") }, status: :not_found
      rescue ActiveRecord::RecordInvalid, Reservation::OperationRefusee => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      # Annuler un départ emporte ses billets : chaque place vendue est
      # remboursée et journalisée dans la même transaction, sinon les
      # recettes resteraient dues sur un voyage qui n'aura pas lieu.
      def destroy
        trip = Trip.find(params[:id])
        is_owner = trip.vehicle.owner_id == current_user.id
        unless current_user.manager? || is_owner
          render json: { error: t("errors.not_authorized") }, status: :forbidden
          return
        end

        annuler_avec_ses_billets(trip)

        render json: { message: t("success.trip_cancelled"), trip: serialize_trip(trip) }
      rescue ActiveRecord::RecordNotFound
        render json: { error: t("errors.trip_not_found_alt") }, status: :not_found
      rescue ActiveRecord::RecordInvalid, Reservation::OperationRefusee => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      def manifest
        trip = Trip.includes(:vehicle, :reservations, :parcels).find(params[:id])

        is_owner = trip.vehicle.owner_id == current_user.id
        unless current_user.manager? || is_owner
          render json: { error: t("errors.manifest_forbidden") }, status: :forbidden
          return
        end

        manifest_passengers = trip.reservations.where.not(status: "cancelled").order(:seat_number).map do |r|
          {
            reservation_id: r.id,
            seat_number: r.seat_number,
            booking_code: r.booking_code,
            passenger_name: r.passenger_name,
            passenger_phone: r.passenger_phone,
            passenger_cin: r.passenger_cin,
            total_amount: r.total_amount.to_f,
            amount_paid: r.amount_paid.to_f,
            amount_due: r.amount_due.to_f,
            status: r.status,
            payment_status: r.payment_status,
            booked_at: r.created_at
          }
        end

        manifest_parcels = trip.parcels.where.not(status: "cancelled").map do |p|
          {
            parcel_id: p.id,
            tracking_number: p.tracking_number,
            sender_name: p.sender_name,
            sender_phone: p.sender_phone,
            receiver_name: p.receiver_name,
            receiver_phone: p.receiver_phone,
            weight_kg: p.weight_kg.to_f,
            price: p.price.to_f,
            status: p.status,
            is_paid: p.is_paid
          }
        end

        total_collected = trip.reservations.total_encaisse
        total_remaining = trip.reservations.total_a_encaisser

        render json: {
          trip: serialize_trip(trip),
          summary: {
            total_seats: trip.vehicle.total_seats,
            reserved_seats: manifest_passengers.count,
            available_seats: trip.available_seats_count,
            boarded_count: manifest_passengers.count { |p| p[:status] == "boarded" },
            parcels_count: manifest_parcels.count,
            total_revenue_expected: trip.reservations.where.not(status: "cancelled").sum(:total_amount).to_f,
            total_collected: total_collected.to_f,
            total_remaining_to_collect: total_remaining.to_f
          },
          passengers: manifest_passengers,
          parcels: manifest_parcels
        }
      rescue ActiveRecord::RecordNotFound
        render json: { error: t("errors.trip_not_found_alt") }, status: :not_found
      end

      def cities
        departures = Trip.distinct.pluck(:departure_city)
        arrivals = Trip.distinct.pluck(:arrival_city)
        default_cities = [ "Antananarivo", "Toamasina", "Mahajanga", "Fianarantsoa", "Antsirabe", "Toliara", "Antsiranana", "Morondava", "Ambatondrazaka" ]
        all_cities = (departures + arrivals + default_cities).uniq.sort
        render json: { cities: all_cities }
      end

      private

      # Le départ est verrouillé, comme à la vente : aucun billet ne peut être
      # vendu entre le remboursement des autres et l'annulation.
      def annuler_avec_ses_billets(trip)
        trip.with_lock do
          trip.active_reservations.each do |reservation|
            reservation.cancel!(agent: current_user, embarquement_annule: true)
          end
          trip.update!(status: "cancelled")
        end
      end

      def exiger_la_connexion_si_ferme
        authenticate_user! unless Rails.configuration.x.ouvert_au_public
      end

      def trip_params
        params.require(:trip).permit(:vehicle_id, :departure_city, :arrival_city, :departure_time, :estimated_arrival_time, :price_per_seat, :status, :notes)
      end

      def serialize_trip(trip, detailed: false)
        data = {
          id: trip.id,
          departure_city: trip.departure_city,
          arrival_city: trip.arrival_city,
          departure_time: trip.departure_time,
          estimated_arrival_time: trip.estimated_arrival_time,
          price_per_seat: trip.price_per_seat.to_f,
          status: trip.status,
          reservable: trip.reservable?,
          notes: trip.notes,
          available_seats_count: trip.available_seats_count,
          total_seats: trip.vehicle&.total_seats || 0,
          vehicle: {
            id: trip.vehicle_id,
            registration_number: trip.vehicle&.registration_number,
            brand: trip.vehicle&.brand,
            model: trip.vehicle&.model,
            vehicle_type: trip.vehicle&.vehicle_type,
            owner_name: trip.vehicle&.owner&.full_name
          }
        }

        if detailed
          data[:seat_layout] = trip.vehicle&.seat_layout || Vehicle.default_layout_for(trip.vehicle&.vehicle_type || "sprinter_19")
          data[:seat_status_map] = trip.seat_status_map
        end

        data
      end
    end
  end
end
