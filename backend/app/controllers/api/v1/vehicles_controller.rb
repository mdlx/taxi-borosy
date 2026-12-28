module Api
  module V1
    class VehiclesController < ApplicationController
      before_action :authenticate_user!, except: [ :index, :show ]

      def index
        if current_user&.manager?
          vehicles = Vehicle.includes(:owner).all.order(created_at: :desc)
        elsif current_user&.vehicle_owner?
          vehicles = current_user.vehicles.order(created_at: :desc)
        else
          vehicles = Vehicle.where(status: "active").order(created_at: :desc)
        end

        render json: vehicles.map { |v| serialize_vehicle(v) }
      end

      def show
        vehicle = Vehicle.find(params[:id])
        render json: serialize_vehicle(vehicle, detailed: true)
      rescue ActiveRecord::RecordNotFound
        render json: { error: t("errors.vehicle_not_found") }, status: :not_found
      end

      def create
        require_vehicle_owner_or_manager!
        return if performed?

        vehicle = Vehicle.new(vehicle_params)

        if current_user.vehicle_owner?
          vehicle.owner = current_user
        elsif current_user.manager? && params[:owner_id].present?
          vehicle.owner_id = params[:owner_id]
        else
          vehicle.owner = current_user
        end

        if vehicle.save
          render json: serialize_vehicle(vehicle, detailed: true), status: :created
        else
          render json: { error: vehicle.errors.full_messages.join(", ") }, status: :unprocessable_entity
        end
      end

      def update
        vehicle = Vehicle.find(params[:id])
        if current_user.manager? || vehicle.owner_id == current_user.id
          return if bloquer_si_reservations(vehicle)

          if vehicle.update(vehicle_params)
            render json: serialize_vehicle(vehicle, detailed: true)
          else
            render json: { error: vehicle.errors.full_messages.join(", ") }, status: :unprocessable_entity
          end
        else
          render json: { error: t("errors.not_authorized") }, status: :forbidden
        end
      rescue ActiveRecord::RecordNotFound
        render json: { error: t("errors.vehicle_not_found") }, status: :not_found
      end

      def destroy
        vehicle = Vehicle.find(params[:id])
        if current_user.manager? || vehicle.owner_id == current_user.id
          return if bloquer_si_reservations(vehicle)

          # `restrict_with_error` : un véhicule qui a déjà porté des départs
          # garde leur historique financier. Le propriétaire le met hors
          # service plutôt que de l'effacer.
          if vehicle.destroy
            render json: { message: t("success.vehicle_deleted") }
          else
            render json: { error: vehicle.errors.full_messages.join(", ") }, status: :unprocessable_entity
          end
        else
          render json: { error: t("errors.not_authorized") }, status: :forbidden
        end
      rescue ActiveRecord::RecordNotFound
        render json: { error: t("errors.vehicle_not_found") }, status: :not_found
      end

      def layout_template
        type = params[:type] || "sprinter_19"
        render json: Vehicle.default_layout_for(type)
      end

      private

      # Un véhicule dont des billets courent ne se modifie plus : le plan de
      # cabine porte les numéros de place vendus. Il ne se retire pas
      # davantage — la suppression emporterait ses départs et leurs billets.
      def bloquer_si_reservations(vehicle)
        en_cours = vehicle.reservations_en_cours
        nombre = en_cours.count
        return false if nombre.zero?

        departs = en_cours.distinct.count(:trip_id)
        render json: {
          error: t("errors.vehicle_has_reservations",
                   brand: vehicle.brand, model: vehicle.model,
                   count: nombre, trips: departs)
        }, status: :unprocessable_entity
        true
      end

      def vehicle_params
        params.require(:vehicle).permit(:registration_number, :brand, :model, :vehicle_type, :total_seats, :status, :notes, seat_layout: {})
      end

      def serialize_vehicle(vehicle, detailed: false)
        data = {
          id: vehicle.id,
          registration_number: vehicle.registration_number,
          brand: vehicle.brand,
          model: vehicle.model,
          vehicle_type: vehicle.vehicle_type,
          total_seats: vehicle.total_seats,
          status: vehicle.status,
          notes: vehicle.notes,
          owner: {
            id: vehicle.owner_id,
            name: vehicle.owner&.full_name
          }
        }
        if current_user&.manager? || (current_user && vehicle.owner_id == current_user.id)
          data[:owner][:phone] = vehicle.owner&.phone_number
        end
        data[:seat_layout] = vehicle.seat_layout if detailed || vehicle.seat_layout.present?
        data[:active_reservations_count] = vehicle.reservations_en_cours.count
        data[:editable] = data[:active_reservations_count].zero?
        data
      end
    end
  end
end
