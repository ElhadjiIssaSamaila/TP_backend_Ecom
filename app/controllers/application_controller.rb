class ApplicationController < ActionController::API
  before_action :authenticate_client!, except: [:index, :show]

  private

  def authenticate_client!
    token = request.headers["Authorization"]&.split(" ")&.last
    return render json: { error: "Token manquant" }, status: :unauthorized unless token
    begin
      payload = JWT.decode(token, jwt_secret, true, algorithm: "HS256")[0]
      @current_client = Client.find(payload["id_client"])
    rescue JWT::DecodeError, ActiveRecord::RecordNotFound
      render json: { error: "Token invalide" }, status: :unauthorized
    end
  end

  def authenticate_admin!
    token = request.headers["Authorization"]&.split(" ")&.last
    return render json: { error: "Token admin manquant" }, status: :unauthorized unless token
    begin
      payload = JWT.decode(token, jwt_secret_admin, true, algorithm: "HS256")[0]
      @current_admin = Administrateur.find(payload["id_admin"])
    rescue JWT::DecodeError, ActiveRecord::RecordNotFound
      render json: { error: "Acces refuse" }, status: :forbidden
    end
  end

  def current_client = @current_client
  def current_admin  = @current_admin
  def jwt_secret       = Rails.application.secret_key_base
  def jwt_secret_admin = "#{Rails.application.secret_key_base}_admin"

  def generate_client_token(client)
    JWT.encode({ id_client: client.id_client, exp: 24.hours.from_now.to_i }, jwt_secret, "HS256")
  end

  def generate_admin_token(admin)
    JWT.encode({ id_admin: admin.id_admin, role: "admin", exp: 8.hours.from_now.to_i }, jwt_secret_admin, "HS256")
  end
end