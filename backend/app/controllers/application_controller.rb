class ApplicationController < ActionController::API
  # ActionController::API, contrairement à ActionController::Base, ne fournit
  # pas `t` : sans cette inclusion, chaque message traduit lève NoMethodError.
  include AbstractController::Translation

  before_action :set_current_user_from_token
  before_action :set_locale

  def current_user
    @current_user
  end

  def authenticate_user!
    render json: { error: t('errors.unauthorized') }, status: :unauthorized unless @current_user
  end

  def require_manager!
    authenticate_user!
    return if performed?
    render json: { error: t('errors.manager_only') }, status: :forbidden unless @current_user.manager?
  end

  def require_vehicle_owner_or_manager!
    authenticate_user!
    return if performed?
    render json: { error: t('errors.forbidden') }, status: :forbidden unless @current_user.vehicle_owner? || @current_user.manager?
  end

  private

  def set_locale
    header = request.headers['Accept-Language']&.strip&.split(',')&.first&.strip&.to_sym
    I18n.locale = I18n.available_locales.include?(header) ? header : I18n.default_locale
  end

  def set_current_user_from_token
    header = request.headers["Authorization"]
    token = header.split(" ").last if header.present?
    if token.present?
      decoded = JsonWebToken.decode(token)
      if decoded && decoded[:user_id]
        @current_user = User.find_by(id: decoded[:user_id])
      end
    end
  end
end
