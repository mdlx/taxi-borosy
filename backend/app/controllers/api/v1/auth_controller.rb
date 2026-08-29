module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :set_current_user_from_token, only: [:login, :register, :quick_demo_login]

      def register
        user = User.new(user_params)
        if user.save
          token = JsonWebToken.encode(user_id: user.id)
          render json: {
            token: token,
            user: serialize_user(user),
            message: "Compte créé avec succès"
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
            message: "Connexion réussie"
          }
        else
          render json: { error: "Email ou mot de passe incorrect" }, status: :unauthorized
        end
      end

      def quick_demo_login
        role = params[:role] || "passenger"
        user = User.find_by(role: role) || User.first
        if user
          token = JsonWebToken.encode(user_id: user.id)
          render json: {
            token: token,
            user: serialize_user(user),
            message: "Connexion rapide (Démo) réussie en tant que #{user.role}"
          }
        else
          render json: { error: "Aucun utilisateur trouvé pour ce rôle" }, status: :not_found
        end
      end

      def me
        if current_user
          render json: { user: serialize_user(current_user) }
        else
          render json: { error: "Non connecté" }, status: :unauthorized
        end
      end

      private

      def user_params
        params.require(:user).permit(:first_name, :last_name, :email, :phone_number, :password, :role)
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
