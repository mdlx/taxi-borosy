class ApplicationController < ActionController::API
  # ActionController::API, contrairement à ActionController::Base, ne fournit
  # pas `t` : sans cette inclusion, chaque message traduit lève NoMethodError.
  include AbstractController::Translation

  # Un guichet partage une adresse IP avec toute sa file d'attente : la
  # limite reste large, mais elle barre les automates qui tournent en boucle
  # sur l'API (énumération de codes, réservation massive).
  rate_limit to: 1200, within: 5.minutes,
             by: -> { request.remote_ip },
             with: -> { render json: { error: t("errors.too_many_attempts") }, status: :too_many_requests }

  before_action :set_current_user_from_token
  before_action :set_locale

  def current_user
    @current_user
  end

  def authenticate_user!
    render json: { error: t("errors.unauthorized") }, status: :unauthorized unless @current_user
  end

  def require_manager!
    authenticate_user!
    return if performed?
    render json: { error: t("errors.manager_only") }, status: :forbidden unless @current_user.manager?
  end

  def require_vehicle_owner_or_manager!
    authenticate_user!
    return if performed?
    render json: { error: t("errors.forbidden") }, status: :forbidden unless @current_user.vehicle_owner? || @current_user.manager?
  end

  private

  def set_locale
    header = request.headers["Accept-Language"]&.strip&.split(",")&.first&.strip&.to_sym
    I18n.locale = I18n.available_locales.include?(header) ? header : I18n.default_locale
  end

  def set_current_user_from_token
    header = request.headers["Authorization"]
    token = header.split(" ").last if header.present?
    if token.present?
      decoded = JsonWebToken.decode(token)
      if decoded && decoded[:user_id]
        user = User.find_by(id: decoded[:user_id])
        # Le jeton porte la version du compte : une déconnexion l'incrémente et
        # invalide en un appel tous les jetons émis avant, y compris ceux déjà
        # volés.
        @current_user = user if user && decoded[:v].to_i == user.token_version
      end
    end
  end
end
