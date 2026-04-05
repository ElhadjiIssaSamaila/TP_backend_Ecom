class Commande < ApplicationRecord
  self.primary_key = :id_commande
  belongs_to :client, foreign_key: :id_client, primary_key: :id_client
  has_many :lignes, foreign_key: :id_commande, primary_key: :id_commande, dependent: :destroy
  STATUTS = %w[en_attente validee expediee annulee].freeze
  validates :montant_total, numericality: { greater_than: 0 }
  validates :statut, inclusion: { in: STATUTS }
  before_create { self.date_commande = Time.current }
end