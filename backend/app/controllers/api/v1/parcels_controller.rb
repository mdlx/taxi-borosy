module Api
  module V1
    class ParcelsController < ApplicationController
      before_action :authenticate_user!, except: [ :track ]

      def index
        parcels = parcels_accessibles.includes(trip: :vehicle).order(created_at: :desc)

        if params[:trip_id].present?
          parcels = parcels.where(trip_id: params[:trip_id])
        end

        if params[:status].present?
          parcels = parcels.where(status: params[:status])
        end

        render json: parcels.map { |p| serialize_parcel_for_user(p) }
      end

      def show
        parcel = parcels_accessibles.find(params[:id])
        render json: serialize_parcel_for_user(parcel)
      rescue ActiveRecord::RecordNotFound
        render json: { error: t("errors.parcel_not_found") }, status: :not_found
      end

      def track
        code = params[:tracking_number]&.strip&.upcase
        parcel = Parcel.includes(:trip).find_by(tracking_number: code)
        if parcel
          render json: {
            found: true,
            parcel: serialize_parcel_public(parcel)
          }
        else
          render json: { found: false, error: t("errors.invalid_tracking") }, status: :not_found
        end
      end

      def create
        require_manager!
        return if performed?

        parcel = Parcel.new(parcel_params)
        parcel.registered_by = current_user

        if parcel.save
          render json: {
            message: t("success.parcel_created"),
            parcel: serialize_parcel(parcel)
          }, status: :created
        else
          render json: { error: parcel.errors.full_messages.join(", ") }, status: :unprocessable_entity
        end
      end

      def update_status
        require_manager!
        return if performed?

        parcel = Parcel.find(params[:id])
        if parcel.update(status: params[:status])
          render json: {
            message: t("success.parcel_status_updated"),
            parcel: serialize_parcel(parcel)
          }
        else
          render json: { error: parcel.errors.full_messages.join(", ") }, status: :unprocessable_entity
        end
      rescue ActiveRecord::RecordNotFound
        render json: { error: t("errors.parcel_not_found") }, status: :not_found
      end

      private

      def parcels_accessibles
        if current_user.manager?
          Parcel.all
        elsif current_user.vehicle_owner?
          Parcel.where(trip_id: Trip.joins(:vehicle).where(vehicles: { owner_id: current_user.id }))
        else
          Parcel.where(sender_phone: current_user.phone_number)
                .or(Parcel.where(receiver_phone: current_user.phone_number))
        end
      end

      # Le numéro saisi à l'inscription n'est pas vérifié : un voyageur ne
      # reçoit donc que ce que montre déjà le suivi public.
      def serialize_parcel_for_user(parcel)
        current_user.passenger? ? serialize_parcel_public(parcel) : serialize_parcel(parcel)
      end

      # Un numéro de suivi circule de main en main : ni téléphone, ni CIN.
      def serialize_parcel_public(parcel)
        serialize_parcel(parcel).except(:sender_phone, :receiver_phone, :receiver_cin)
      end

      def parcel_params
        params.require(:parcel).permit(
          :trip_id, :sender_name, :sender_phone, :receiver_name, :receiver_phone,
          :receiver_cin, :origin_city, :destination_city, :description, :weight_kg, :price, :is_paid
        )
      end

      def serialize_parcel(parcel)
        {
          id: parcel.id,
          tracking_number: parcel.tracking_number,
          sender_name: parcel.sender_name,
          sender_phone: parcel.sender_phone,
          receiver_name: parcel.receiver_name,
          receiver_phone: parcel.receiver_phone,
          receiver_cin: parcel.receiver_cin,
          origin_city: parcel.origin_city,
          destination_city: parcel.destination_city,
          description: parcel.description,
          weight_kg: parcel.weight_kg.to_f,
          price: parcel.price.to_f,
          status: parcel.status,
          is_paid: parcel.is_paid,
          created_at: parcel.created_at,
          trip: parcel.trip ? {
            id: parcel.trip.id,
            departure_city: parcel.trip.departure_city,
            arrival_city: parcel.trip.arrival_city,
            departure_time: parcel.trip.departure_time,
            vehicle: parcel.trip.vehicle&.registration_number
          } : nil
        }
      end
    end
  end
end
