module Api
  module V1
    class CommandesController < ApplicationController
      def index
        commandes = current_client.commandes.includes(:lignes).order(date_commande: :desc)
        render json: commandes.map { |c| { id_commande: c.id_commande, date_commande: c.date_commande,
          montant_total: c.montant_total, statut: c.statut, nb_articles: c.lignes.sum(&:quantite) } }
      end

      def create
        panier = params[:panier] || []
        return render json: { error: "Panier vide" }, status: :unprocessable_entity if panier.empty?

        lignes_data = []
        total = 0.0
        panier.each do |item|
          produit = Produit.find_by(id_produit: item[:id_produit])
          return render json: { error: "Produit introuvable" }, status: :not_found unless produit
          return render json: { error: "Stock insuffisant pour #{produit.designation}" }, status: :unprocessable_entity if produit.stock < item[:quantite].to_i
          lignes_data << { produit: produit, quantite: item[:quantite].to_i, prix: produit.prix }
          total += produit.prix * item[:quantite].to_i
        end

        commande = nil
        ActiveRecord::Base.transaction do
          commande = Commande.create!(id_client: current_client.id_client,
            montant_total: total.round(2), statut: "validee",
            adresse_livraison: params[:adresse_livraison],
            cp_livraison: params[:cp_livraison],
            ville_livraison: params[:ville_livraison])
          lignes_data.each do |ld|
            Ligne.create!(id_commande: commande.id_commande, id_produit: ld[:produit].id_produit,
              quantite: ld[:quantite], prix_unitaire: ld[:prix])
            ld[:produit].update!(stock: ld[:produit].stock - ld[:quantite])
          end
        end

        render json: { id_commande: commande.id_commande, montant_total: commande.montant_total,
          statut: commande.statut }, status: :created
      rescue ActiveRecord::RecordInvalid => e
        render json: { error: e.message }, status: :unprocessable_entity
      end
    end
  end
end