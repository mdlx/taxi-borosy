module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :set_current_user_from_token, only: [ :login, :register, :quick_demo_login ]
      before_action :authenticate_user!, only: [ :logout ]

      # Par numéro visé et non par adresse IP : tout un guichet partage la même.
      rate_limit to: 10, within: 5.minutes, only: :login,
                 by: -> { PhoneNumber.normalize(params[:phone_number]) || request.remote_ip },
                 with: -> { render json: { error: t("errors.too_many_attempts") }, status: :too_many_requests }

      # Une inscription au compte-gouttes ne sert à rien : c'est un compte
      # qu'on crée, pas un mot de passe qu'on devine.
      rate_limit to: 10, within: 5.minutes, only: :register,
                 by: -> { request.remote_ip },
                 with: -> { render json: { error: t("errors.too_many_attempts") }, status: :too_many_requests }

      def register
        unless Rails.configuration.x.ouvert_au_public
          return render json: { error: t("errors.registration_closed") }, status: :forbidden
        end

        role = params.dig(:user, :role).presence || "passenger"
        unless User::ROLES_INSCRIPTION.include?(role)
          return render json: { error: t("errors.role_not_allowed") }, status: :unprocessable_entity
        end

        user = User.new(user_params.merge(role: role))
        if user.save
          token = JsonWebToken.encode(user_id: user.id, v: user.token_version)
          render json: {
            token: token,
            user: serialize_user(user),
            message: t("success.account_created")
          }, status: :created
        else
          render json: { error: user.errors.full_messages.join(", ") }, status: :unprocessable_entity
        end
      end

      # La connexion d'un chef de gare se termine par un code reçu par SMS :
      # le mot de passe seul ne suffit plus à ouvrir la caisse. Sans passerelle
      # SMS configurée (développement, tests), la connexion reste celle d'avant.
      def login
        user = User.find_by_phone(params[:phone_number])
        unless user&.authenticate(params[:password])
          return render json: { error: t("errors.wrong_credentials") }, status: :unauthorized
        end

        return repondre_connexion(user) unless user.manager? && SmsSender.configured?

        if params[:otp].present?
          if OtpCode.verifier(user, params[:otp])
            return repondre_connexion(user)
          end

          return render json: { error: t("errors.otp_invalid"), otp_required: true }, status: :unauthorized
        end

        code = OtpCode.emettre(user)
        if code.nil?
          return render json: { error: t("errors.otp_too_many") }, status: :too_many_requests
        end

        envoye = SmsSender.deliver(
          to: user.phone_number,
          body: "Taxi-Borosy : votre code de connexion est #{code}. Il expire dans 10 minutes.",
          key: "otp-#{user.id}-#{SecureRandom.hex(6)}"
        )
        unless envoye
          return render json: { error: t("errors.otp_sms_failed") }, status: :service_unavailable
        end

        render json: { otp_required: true, message: t("success.otp_sent") }
      end

      # La connexion de démonstration n'existe qu'en local : en production elle
      # ouvrirait un compte sans mot de passe, chef de gare compris. Aucun
      # repli sur `User.first` — un rôle inconnu n'ouvre rien.
      def quick_demo_login
        return head :not_found unless Rails.configuration.x.demo_login

        role = params[:role] || "passenger"
        user = User.find_by(role: role)
        if user
          token = JsonWebToken.encode(user_id: user.id, v: user.token_version)
          render json: {
            token: token,
            user: serialize_user(user),
            message: t("success.demo_login", role: user.role)
          }
        else
          render json: { error: t("errors.role_not_found") }, status: :not_found
        end
      end

      # La déconnexion révoque le jeton en incrémentant la version du compte :
      # un jeton volé reste valide jusqu'à son expiration, sauf s'il porte une
      # version antérieure.
      def logout
        current_user.increment!(:token_version)
        head :no_content
      end

      def me
        if current_user
          render json: { user: serialize_user(current_user) }
        else
          render json: { error: t("errors.not_logged_in") }, status: :unauthorized
        end
      end

      private

      def repondre_connexion(user)
        token = JsonWebToken.encode(user_id: user.id, v: user.token_version)
        render json: {
          token: token,
          user: serialize_user(user),
          message: t("success.login")
        }
      end

      def user_params
        params.require(:user).permit(:first_name, :last_name, :phone_number, :password)
      end

      def serialize_user(user)
        {
          id: user.id,
          first_name: user.first_name,
          last_name: user.last_name,
          full_name: user.full_name,
          phone_number: user.phone_number,
          role: user.role
        }
      end
    end
  end
end
