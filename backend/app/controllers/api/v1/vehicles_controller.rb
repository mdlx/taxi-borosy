module Api
  module V1
    class VehiclesController < ApplicationController
      before_action :authenticate_user!, except: [:index, :show]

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
        render json: { error: "Véhicule non trouvé" }, status: :not_found
      end

      def create
        require_vehicle_owner_or_manager!
        return if performed?

        vehicle = Vehicle.new(vehicle_params)
        
        # If created by owner, assign to current_user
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
          if vehicle.update(vehicle_params)
            render json: serialize_vehicle(vehicle, detailed: true)
          else
            render json: { error: vehicle.errors.full_messages.join(", ") }, status: :unprocessable_entity
          end
        else
          render json: { error: "Non autorisé" }, status: :forbidden
        end
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Véhicule non trouvé" }, status: :not_found
      end

      def destroy
        vehicle = Vehicle.find(params[:id])
        if current_user.manager? || vehicle.owner_id == current_user.id
          vehicle.destroy
          render json: { message: "Véhicule supprimé avec succès" }
        else
          render json: { error: "Non autorisé" }, status: :forbidden
        end
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Véhicule non trouvé" }, status: :not_found
      end

      def layout_template
        type = params[:type] || "sprinter_19"
        render json: Vehicle.default_layout_for(type)
      end

      private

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
            name: vehicle.owner&.full_name,
            phone: vehicle.owner&.phone_number
          }
        }
        data[:seat_layout] = vehicle.seat_layout if detailed || vehicle.seat_layout.present?
        data
      end
    end
  end
end
