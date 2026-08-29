class ApplicationController < ActionController::API
  before_action :set_current_user_from_token

  def current_user
    @current_user
  end

  def authenticate_user!
    render json: { error: "Non autorisé, veuillez vous connecter" }, status: :unauthorized unless @current_user
  end

  def require_manager!
    authenticate_user!
    return if performed?
    render json: { error: "Accès réservé aux managers" }, status: :forbidden unless @current_user.manager?
  end

  def require_vehicle_owner_or_manager!
    authenticate_user!
    return if performed?
    render json: { error: "Accès refusé" }, status: :forbidden unless @current_user.vehicle_owner? || @current_user.manager?
  end

  private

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
