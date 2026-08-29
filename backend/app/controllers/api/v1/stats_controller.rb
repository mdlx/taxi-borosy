module Api
  module V1
    class StatsController < ApplicationController
      before_action :authenticate_user!

      def overview
        if current_user.manager?
          render json: manager_stats
        elsif current_user.vehicle_owner?
          render json: owner_stats
        else
          render json: passenger_stats
        end
      end

      private

      def manager_stats
        total_trips = Trip.count
        active_trips_today = Trip.where(departure_time: Date.today.beginning_of_day..Date.today.end_of_day).count
        total_vehicles = Vehicle.count
        active_vehicles = Vehicle.where(status: "active").count
        
        valid_reservations = Reservation.where.not(status: "cancelled")
        total_passengers = valid_reservations.count
        boarded_passengers = valid_reservations.where(status: "boarded").count

        deposit_collected = Reservation.where(payment_status: %w[deposit_paid fully_paid]).sum(:deposit_amount)
        remaining_collected = Reservation.where(payment_status: "fully_paid").sum(:remaining_amount)
        total_collected = deposit_collected + remaining_collected
        total_remaining_to_collect = Reservation.where(payment_status: "deposit_paid").sum(:remaining_amount)

        total_parcels = Parcel.count
        parcels_in_transit = Parcel.where(status: %w[registered loaded in_transit]).count
        parcels_revenue = Parcel.where(is_paid: true).sum(:price)

        {
          role: "manager",
          trips: {
            total: total_trips,
            today: active_trips_today
          },
          vehicles: {
            total: total_vehicles,
            active: active_vehicles
          },
          passengers: {
            total: total_passengers,
            boarded: boarded_passengers
          },
          finance: {
            total_collected: total_collected.to_f,
            deposit_collected: deposit_collected.to_f,
            remaining_to_collect: total_remaining_to_collect.to_f,
            parcels_revenue: parcels_revenue.to_f,
            grand_total: (total_collected + parcels_revenue).to_f
          },
          parcels: {
            total: total_parcels,
            in_transit: parcels_in_transit
          }
        }
      end

      def owner_stats
        vehicles = current_user.vehicles
        vehicle_ids = vehicles.pluck(:id)
        trips = Trip.where(vehicle_id: vehicle_ids)
        trip_ids = trips.pluck(:id)
        
        reservations = Reservation.where(trip_id: trip_ids).where.not(status: "cancelled")
        total_seats = vehicles.sum(:total_seats)
        
        revenue_earned = reservations.where(payment_status: %w[deposit_paid fully_paid]).sum(:deposit_amount) +
                         reservations.where(payment_status: "fully_paid").sum(:remaining_amount)

        {
          role: "vehicle_owner",
          vehicles_count: vehicles.count,
          trips_count: trips.count,
          passengers_count: reservations.count,
          boarded_count: reservations.where(status: "boarded").count,
          revenue_earned: revenue_earned.to_f,
          pending_revenue: reservations.where(payment_status: "deposit_paid").sum(:remaining_amount).to_f,
          vehicles_list: vehicles.map { |v|
            v_trips = trips.where(vehicle_id: v.id)
            v_res = reservations.where(trip_id: v_trips.pluck(:id))
            {
              id: v.id,
              registration_number: v.registration_number,
              brand_model: "#{v.brand} #{v.model}",
              total_seats: v.total_seats,
              trips_count: v_trips.count,
              passengers_count: v_res.count,
              revenue: (v_res.where(payment_status: %w[deposit_paid fully_paid]).sum(:deposit_amount) +
                        v_res.where(payment_status: "fully_paid").sum(:remaining_amount)).to_f
            }
          }
        }
      end

      def passenger_stats
        reservations = current_user.reservations.where.not(status: "cancelled")
        {
          role: "passenger",
          bookings_count: reservations.count,
          active_trips: reservations.joins(:trip).where("trips.departure_time >= ?", Time.current).count
        }
      end
    end
  end
end
