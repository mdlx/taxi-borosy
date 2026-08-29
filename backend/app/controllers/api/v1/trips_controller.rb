module Api
  module V1
    class TripsController < ApplicationController
      before_action :authenticate_user!, only: [:create, :update, :destroy, :manifest]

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
        render json: { error: "Départ non trouvé" }, status: :not_found
      end

      def create
        require_vehicle_owner_or_manager!
        return if performed?

        trip = Trip.new(trip_params)
        trip.created_by = current_user

        # Ensure vehicle exists
        vehicle = Vehicle.find_by(id: params[:vehicle_id])
        unless vehicle
          render json: { error: "Véhicule non trouvé" }, status: :unprocessable_entity
          return
        end

        # Owners can only schedule trips for their own vehicles
        if current_user.vehicle_owner? && vehicle.owner_id != current_user.id
          render json: { error: "Vous ne pouvez programmer un voyage que pour vos propres véhicules" }, status: :forbidden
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
        
        # Check permissions
        is_owner = trip.vehicle.owner_id == current_user.id
        unless current_user.manager? || is_owner
          render json: { error: "Non autorisé" }, status: :forbidden
          return
        end

        if trip.update(trip_params)
          render json: serialize_trip(trip, detailed: true)
        else
          render json: { error: trip.errors.full_messages.join(", ") }, status: :unprocessable_entity
        end
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Départ non trouvé" }, status: :not_found
      end

      def destroy
        trip = Trip.find(params[:id])
        is_owner = trip.vehicle.owner_id == current_user.id
        unless current_user.manager? || is_owner
          render json: { error: "Non autorisé" }, status: :forbidden
          return
        end

        trip.update(status: "cancelled")
        render json: { message: "Départ annulé avec succès", trip: serialize_trip(trip) }
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Départ non trouvé" }, status: :not_found
      end

      def manifest
        trip = Trip.includes(:vehicle, :reservations, :parcels).find(params[:id])
        
        is_owner = trip.vehicle.owner_id == current_user.id
        unless current_user.manager? || is_owner
          render json: { error: "Non autorisé à consulter ce manifeste" }, status: :forbidden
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
            deposit_amount: r.deposit_amount.to_f,
            remaining_amount: r.remaining_amount.to_f,
            status: r.status, # pending, confirmed, boarded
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

        total_collected = trip.reservations.where(payment_status: %w[deposit_paid fully_paid]).sum(:deposit_amount) +
                          trip.reservations.where(payment_status: "fully_paid").sum(:remaining_amount)
        total_remaining = trip.reservations.where(payment_status: "deposit_paid").sum(:remaining_amount)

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
        render json: { error: "Départ non trouvé" }, status: :not_found
      end

      def cities
        departures = Trip.distinct.pluck(:departure_city)
        arrivals = Trip.distinct.pluck(:arrival_city)
        default_cities = ["Antananarivo", "Toamasina", "Mahajanga", "Fianarantsoa", "Antsirabe", "Toliara", "Antsiranana", "Morondava", "Ambatondrazaka"]
        all_cities = (departures + arrivals + default_cities).uniq.sort
        render json: { cities: all_cities }
      end

      private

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
          deposit_price: (trip.price_per_seat * 0.30).round(2).to_f,
          remaining_price: (trip.price_per_seat * 0.70).round(2).to_f,
          status: trip.status,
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
