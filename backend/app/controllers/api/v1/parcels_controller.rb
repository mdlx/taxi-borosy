module Api
  module V1
    class ParcelsController < ApplicationController
      before_action :authenticate_user!, except: [:track]

      def index
        if current_user.manager?
          parcels = Parcel.includes(:trip, :registered_by).order(created_at: :desc)
        elsif current_user.vehicle_owner?
          parcels = Parcel.joins(trip: :vehicle).where(vehicles: { owner_id: current_user.id }).order(created_at: :desc)
        else
          parcels = Parcel.where("sender_phone = ? OR receiver_phone = ?", current_user.phone_number, current_user.phone_number).order(created_at: :desc)
        end

        if params[:trip_id].present?
          parcels = parcels.where(trip_id: params[:trip_id])
        end

        if params[:status].present?
          parcels = parcels.where(status: params[:status])
        end

        render json: parcels.map { |p| serialize_parcel(p) }
      end

      def show
        parcel = Parcel.find(params[:id])
        render json: serialize_parcel(parcel)
      rescue ActiveRecord::RecordNotFound
        render json: { error: t('errors.parcel_not_found') }, status: :not_found
      end

      def track
        code = params[:tracking_number]&.strip&.upcase
        parcel = Parcel.includes(:trip).find_by(tracking_number: code)
        if parcel
          render json: {
            found: true,
            parcel: serialize_parcel(parcel)
          }
        else
          render json: { found: false, error: t('errors.invalid_tracking') }, status: :not_found
        end
      end

      def create
        require_manager!
        return if performed?

        parcel = Parcel.new(parcel_params)
        parcel.registered_by = current_user

        if parcel.save
          render json: {
            message: t('success.parcel_created'),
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
            message: t('success.parcel_status_updated'),
            parcel: serialize_parcel(parcel)
          }
        else
          render json: { error: parcel.errors.full_messages.join(", ") }, status: :unprocessable_entity
        end
      rescue ActiveRecord::RecordNotFound
        render json: { error: t('errors.parcel_not_found') }, status: :not_found
      end

      private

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
