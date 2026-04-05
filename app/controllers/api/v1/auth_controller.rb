module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_client!

      def inscription
        client = Client.new(inscription_params)
        client.mot_de_passe = BCrypt::Password.create(params[:mot_de_passe])
        if client.save
          render json: { client: client_json(client), token: generate_client_token(client) }, status: :created
        else
          render json: { errors: client.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def connexion
        client = Client.find_by(email: params[:email]&.downcase)
        if client&.authenticate_password(params[:mot_de_passe])
          render json: { client: client_json(client), token: generate_client_token(client) }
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