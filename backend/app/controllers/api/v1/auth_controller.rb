module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :set_current_user_from_token, only: [ :login, :register, :quick_demo_login ]

      def register
        role = params.dig(:user, :role).presence || "passenger"
        unless User::ROLES_INSCRIPTION.include?(role)
          return render json: { error: t("errors.role_not_allowed") }, status: :unprocessable_entity
        end

        user = User.new(user_params.merge(role: role))
        if user.save
          token = JsonWebToken.encode(user_id: user.id)
          render json: {
            token: token,
            user: serialize_user(user),
            message: t("success.account_created")
          }, status: :created
        else
          render json: { error: user.errors.full_messages.join(", ") }, status: :unprocessable_entity
        end
      end

      def login
        user = User.find_by(email: params[:email]&.strip&.downcase)
        if user&.authenticate(params[:password])
          token = JsonWebToken.encode(user_id: user.id)
          render json: {
            token: token,
            user: serialize_user(user),
            message: t("success.login")
          }
        else
          render json: { error: t("errors.wrong_credentials") }, status: :unauthorized
        end
      end

      def quick_demo_login
        return head :not_found unless Rails.configuration.x.demo_login

        role = params[:role] || "passenger"
        user = User.find_by(role: role) || User.first
        if user
          token = JsonWebToken.encode(user_id: user.id)
          render json: {
            token: token,
            user: serialize_user(user),
            message: t("success.demo_login", role: user.role)
          }
        else
          render json: { error: t("errors.role_not_found") }, status: :not_found
        end
      end

      def me
        if current_user
          render json: { user: serialize_user(current_user) }
        else
          render json: { error: t("errors.not_logged_in") }, status: :unauthorized
        end
      end

      private

      def user_params
        params.require(:user).permit(:first_name, :last_name, :email, :phone_number, :password)
      end

      def serialize_user(user)
        {
          id: user.id,
          first_name: user.first_name,
          last_name: user.last_name,
          full_name: user.full_name,
          email: user.email,
          phone_number: user.phone_number,
          role: user.role
        }
      end
    end
  end
end
