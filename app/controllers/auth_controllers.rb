# ============================================================
# app/controllers/application_controller.rb
# ============================================================
class ApplicationController < ActionController::API
  before_action :authenticate_client!, except: [:index, :show]

  private

  # ── Authentification CLIENT ────────────────────────────────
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

  # ── Authentification ADMIN ─────────────────────────────────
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


# ============================================================
# app/controllers/api/v1/auth_controller.rb
# Gere inscription et connexion des clients
# ============================================================
module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_client!

      # POST /api/v1/auth/inscription
      def inscription
        client = Client.new(inscription_params)
        client.mot_de_passe = BCrypt::Password.create(params[:mot_de_passe])

        if client.save
          token = generate_client_token(client)
          render json: { client: client_json(client), token: token }, status: :created
        else
          render json: { errors: client.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # POST /api/v1/auth/connexion
      def connexion
        client = Client.find_by(email: params[:email]&.downcase)
        if client&.authenticate_password(params[:mot_de_passe])
          token = generate_client_token(client)
          render json: { client: client_json(client), token: token }
        else
          render json: { error: "Email ou mot de passe incorrect" }, status: :unauthorized
        end
      end

      private

      def inscription_params
        params.permit(:nom, :prenom, :adresse, :code_postal, :ville, :email, :tel)
      end

      def client_json(c)
        { id_client: c.id_client, nom: c.nom, prenom: c.prenom,
          email: c.email, adresse: c.adresse, code_postal: c.code_postal,
          ville: c.ville, tel: c.tel }
      end
    end
  end
end


# ============================================================
# app/controllers/api/v1/admin/auth_controller.rb
# Connexion de l'administrateur
# ============================================================
module Api
  module V1
    module Admin
      class AuthController < ApplicationController
        skip_before_action :authenticate_client!

        # POST /api/v1/admin/auth
        def connexion
          admin = Administrateur.find_by(email: params[:email]&.downcase)
          if admin&.authenticate_password(params[:mot_de_passe])
            token = generate_admin_token(admin)
            render json: { admin: { id: admin.id_admin, nom: admin.nom, email: admin.email },
                           token: token }
          else
            render json: { error: "Identifiants administrateur incorrects" }, status: :unauthorized
          end
        end
      end
    end
  end
end
