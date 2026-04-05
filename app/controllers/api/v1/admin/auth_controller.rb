module Api
  module V1
    module Admin
      class AuthController < ApplicationController
        skip_before_action :authenticate_client!

        def connexion
          admin = Administrateur.find_by(email: params[:email]&.downcase)
          if admin&.authenticate_password(params[:mot_de_passe])
            render json: { admin: { id: admin.id_admin, nom: admin.nom, email: admin.email },
                           token: generate_admin_token(admin) }
          else
            render json: { error: "Identifiants incorrects" }, status: :unauthorized
          end
        end
      end
    end
  end
end