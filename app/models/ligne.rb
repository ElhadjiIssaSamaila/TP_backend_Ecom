class Ligne < ApplicationRecord
  self.primary_key = :id_ligne
  belongs_to :commande, foreign_key: :id_commande, primary_key: :id_commande
  belongs_to :produit,  foreign_key: :id_produit,  primary_key: :id_produit
  validates :quantite, :prix_unitaire, numericality: { greater_than: 0 }
end