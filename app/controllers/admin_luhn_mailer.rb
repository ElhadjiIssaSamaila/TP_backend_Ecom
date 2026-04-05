# ============================================================
# app/controllers/api/v1/admin/produits_controller.rb
# Interface d'administration privee — CRUD produits
# ============================================================
module Api
  module V1
    module Admin
      class ProduitsController < ApplicationController
        skip_before_action :authenticate_client!
        before_action :authenticate_admin!
        before_action :set_produit, only: [:show, :update, :destroy]

        # GET /api/v1/admin/produits
        def index
          produits = Produit.order(:categorie, :marque, :designation)
          render json: produits
        end

        # POST /api/v1/admin/produits
        def create
          produit = Produit.new(produit_params)
          if produit.save
            render json: produit, status: :created
          else
            render json: { errors: produit.errors.full_messages }, status: :unprocessable_entity
          end
        end

        # PUT /api/v1/admin/produits/:id
        def update
          if @produit.update(produit_params)
            render json: @produit
          else
            render json: { errors: @produit.errors.full_messages }, status: :unprocessable_entity
          end
        end

        # DELETE /api/v1/admin/produits/:id
        def destroy
          @produit.destroy
          head :no_content
        end

        private

        def set_produit
          @produit = Produit.find(params[:id])
        rescue ActiveRecord::RecordNotFound
          render json: { error: "Produit non trouve" }, status: :not_found
        end

        def produit_params
          params.permit(:designation, :marque, :prix, :categorie, :description, :stock, :photo_url)
        end
      end
    end
  end
end


# ============================================================
# app/controllers/api/v1/admin/commandes_controller.rb
# ============================================================
module Api
  module V1
    module Admin
      class CommandesController < ApplicationController
        skip_before_action :authenticate_client!
        before_action :authenticate_admin!

        # GET /api/v1/admin/commandes
        def index
          commandes = Commande.includes(:client, :lignes)
            .order(date_commande: :desc)
            .limit(100)
          render json: commandes.map { |c|
            { id_commande: c.id_commande,
              client: "#{c.client.prenom} #{c.client.nom}",
              email: c.client.email,
              date: c.date_commande,
              montant: c.montant_total,
              statut: c.statut,
              articles: c.lignes.size }
          }
        end

        # PUT /api/v1/admin/commandes/:id — Changer le statut
        def update
          commande = Commande.find(params[:id])
          if commande.update(statut: params[:statut])
            render json: commande
          else
            render json: { errors: commande.errors.full_messages }, status: :unprocessable_entity
          end
        end
      end
    end
  end
end


# ============================================================
# app/services/luhn_service.rb
# Verification du numero de carte bancaire (algorithme de Luhn)
# ============================================================
class LuhnService
  # Retourne true si le numero est valide selon la cle de Luhn
  def self.valid?(numero)
    # Supprimer espaces et tirets
    digits = numero.to_s.gsub(/[\s\-]/, "")
    return false unless digits.match?(/\A\d{13,19}\z/)

    total = 0
    digits.reverse.chars.each_with_index do |char, index|
      n = char.to_i
      if index.odd?           # Doubler un chiffre sur deux
        n *= 2
        n -= 9 if n > 9       # Si > 9, soustraire 9
      end
      total += n
    end

    (total % 10).zero?         # Valide si divisible par 10
  end
end


# ============================================================
# app/mailers/commande_mailer.rb
# Envoi des emails de confirmation au client et au depot
# ============================================================
class CommandeMailer < ApplicationMailer
  default from: "noreply@magasina.fr"

  # Email de confirmation envoye au client ET au depot
  def confirmation(commande, client)
    @commande = commande
    @client   = client
    @lignes   = commande.lignes.includes(:produit)

    # Email au client
    mail(
      to: client.email,
      subject: "Confirmation de votre commande N°#{commande.id_commande} — Magasina"
    ) do |format|
      format.text { render plain: email_text }
    end
  end

  # Email separe pour le depot
  def notification_depot(commande, client)
    @commande = commande
    @client   = client
    @lignes   = commande.lignes.includes(:produit)

    mail(
      to: "depot@magasina.fr",   # Email du depot — a configurer
      subject: "Nouvelle commande a preparer N°#{commande.id_commande}"
    ) do |format|
      format.text { render plain: email_text_depot }
    end
  end

  private

  def email_text
    lines = ["Bonjour #{@client.prenom} #{@client.nom},",
             "",
             "Votre commande N°#{@commande.id_commande} a ete validee.",
             "Date : #{@commande.date_commande.strftime('%d/%m/%Y a %H:%M')}",
             "",
             "Articles commandes :"]
    @lignes.each do |l|
      lines << "  - #{l.produit.designation} x#{l.quantite} = #{(l.quantite * l.prix_unitaire).round(2)} EUR"
    end
    lines << ""
    lines << "TOTAL : #{@commande.montant_total} EUR"
    lines << ""
    livraison = @commande.adresse_livraison.present? ?
      "#{@commande.adresse_livraison}, #{@commande.cp_livraison} #{@commande.ville_livraison}" :
      "#{@client.adresse}, #{@client.code_postal} #{@client.ville}"
    lines << "Adresse de livraison : #{livraison}"
    lines << ""
    lines << "Merci pour votre achat !"
    lines << "L'equipe Magasina"
    lines.join("\n")
  end

  def email_text_depot
    lines = ["NOUVELLE COMMANDE N°#{@commande.id_commande}",
             "Client : #{@client.prenom} #{@client.nom} (#{@client.email})",
             "Date   : #{@commande.date_commande.strftime('%d/%m/%Y a %H:%M')}",
             "", "Articles :"]
    @lignes.each { |l| lines << "  #{l.produit.designation} (#{l.produit.marque}) x#{l.quantite}" }
    livraison = @commande.adresse_livraison.present? ?
      "#{@commande.adresse_livraison}, #{@commande.cp_livraison} #{@commande.ville_livraison}" :
      "#{@client.adresse}, #{@client.code_postal} #{@client.ville}"
    lines << "\nLivraison : #{livraison}"
    lines.join("\n")
  end
end
