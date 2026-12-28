Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      # Auth
      post "auth/register", to: "auth#register"
      post "auth/login", to: "auth#login"
      post "auth/logout", to: "auth#logout"
      post "auth/quick_demo_login", to: "auth#quick_demo_login"
      get "auth/me", to: "auth#me"

      # Vehicles
      get "vehicles/layout_template", to: "vehicles#layout_template"
      resources :vehicles

      # Trips
      get "trips/cities", to: "trips#cities"
      resources :trips do
        member do
          get :manifest
        end
        resources :reservations, only: [ :create ]
      end

      # Reservations
      resources :reservations, only: [ :show ] do
        collection do
          get :my_bookings
        end
        member do
          post :cancel
        end
      end

      # Check-in & Desk (Manager)
      post "checkin/collect_remaining", to: "checkin#collect_remaining"
      get "checkin/verify_booking", to: "checkin#verify_booking"

      # Parcels
      get "parcels/track/:tracking_number", to: "parcels#track"
      resources :parcels, only: [ :index, :show, :create ] do
        member do
          patch :status, to: "parcels#update_status"
        end
      end

      # Stats
      get "stats/overview", to: "stats#overview"
    end
  end
end
