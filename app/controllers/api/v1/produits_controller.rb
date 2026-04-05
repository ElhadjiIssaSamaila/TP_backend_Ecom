module Api
  module V1
    class ProduitsController < ApplicationController
      skip_before_action :authenticate_client!

      def index
        produits = Produit.all
        produits = produits.par_categorie(params[:categorie]) if params[:categorie].present?
        produits = case params[:tri]
          when "marque"    then produits.tri_marque
          when "prix_asc"  then produits.tri_prix_asc
          when "prix_desc" then produits.tri_prix_desc
          else produits.order(:id_produit)
        end
        render json: produits.map { |p| produit_json(p) }
      end

      def show
        produit = Produit.find(params[:id])
        render json: produit_json(produit)
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Produit non trouve" }, status: :not_found
      end

      private

      def produit_json(p)
        { id_produit: p.id_produit, designation: p.designation, marque: p.marque,
          prix: p.prix, categorie: p.categorie, description: p.description,
          stock: p.stock, photo_url: p.photo_url }
      end
    end
  end
end