# ============================================================
# app/controllers/api/v1/produits_controller.rb
# Catalogue public — lecture seule
# ============================================================
module Api
  module V1
    class ProduitsController < ApplicationController
      skip_before_action :authenticate_client!, only: [:index, :show]

      # GET /api/v1/produits?categorie=informatique&tri=prix_asc
      def index
        produits = Produit.all

        # Filtre par categorie
        produits = produits.par_categorie(params[:categorie]) if params[:categorie].present?

        # Tri par marque ou par prix
        produits = case params[:tri]
          when "marque"     then produits.tri_marque
          when "prix_asc"   then produits.tri_prix_asc
          when "prix_desc"  then produits.tri_prix_desc
          else produits.order(:id_produit)
        end

        render json: produits.map { |p| produit_json(p) }
      end

      # GET /api/v1/produits/:id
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


# ============================================================
# app/controllers/api/v1/commandes_controller.rb
# Finaliser une commande (client authentifie requis)
# ============================================================
module Api
  module V1
    class CommandesController < ApplicationController
      # GET /api/v1/commandes — Historique du client connecte
      def index
        commandes = current_client.commandes
          .includes(:lignes)
          .order(date_commande: :desc)
        render json: commandes.map { |c| commande_resume(c) }
      end

      # POST /api/v1/commandes — Finaliser la commande
      # Body : { panier: [{id_produit, quantite}], adresse_livraison?, cp_livraison?, ville_livraison? }
      def create
        panier = params[:panier] || []
        return render json: { error: "Panier vide" }, status: :unprocessable_entity if panier.empty?

        # Calculer le total et verifier le stock
        lignes_data = []
        total = 0.0
        panier.each do |item|
          produit = Produit.find_by(id_produit: item[:id_produit])
          unless produit
            return render json: { error: "Produit #{item[:id_produit]} introuvable" }, status: :not_found
          end
          if produit.stock < item[:quantite].to_i
            return render json: { error: "Stock insuffisant pour #{produit.designation}" },
                          status: :unprocessable_entity
          end
          lignes_data << { produit: produit, quantite: item[:quantite].to_i, prix: produit.prix }
          total += produit.prix * item[:quantite].to_i
        end

        # Creer la commande en transaction
        commande = nil
        ActiveRecord::Base.transaction do
          commande = Commande.create!(
            id_client:         current_client.id_client,
            montant_total:     total.round(2),
            adresse_livraison: params[:adresse_livraison],
            cp_livraison:      params[:cp_livraison],
            ville_livraison:   params[:ville_livraison],
            statut:            "validee"
          )
          lignes_data.each do |ld|
            Ligne.create!(
              id_commande:  commande.id_commande,
              id_produit:   ld[:produit].id_produit,
              quantite:     ld[:quantite],
              prix_unitaire: ld[:prix]
            )
            # Decrementer le stock
            ld[:produit].update!(stock: ld[:produit].stock - ld[:quantite])
          end
        end

        # Envoyer l'email de confirmation
        CommandeMailer.confirmation(commande, current_client).deliver_later rescue nil

        render json: {
          id_commande: commande.id_commande,
          montant_total: commande.montant_total,
          statut: commande.statut,
          message: "Commande validee ! Un email de confirmation vous a ete envoye."
        }, status: :created

      rescue ActiveRecord::RecordInvalid => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      private

      def commande_resume(c)
        { id_commande: c.id_commande, date_commande: c.date_commande,
          montant_total: c.montant_total, statut: c.statut,
          nb_articles: c.lignes.sum(&:quantite) }
      end
    end
  end
end
