class Produit < ApplicationRecord
  self.primary_key = :id_produit
  has_many :lignes, foreign_key: :id_produit
  CATEGORIES = %w[informatique video divers].freeze
  validates :designation, :marque, presence: true
  validates :prix, numericality: { greater_than: 0 }
  validates :categorie, inclusion: { in: CATEGORIES }
  validates :stock, numericality: { greater_than_or_equal_to: 0 }
  scope :par_categorie, ->(c) { where(categorie: c) if c.present? }
  scope :tri_marque,    ->    { order(:marque, :designation) }
  scope :tri_prix_asc,  ->    { order(prix: :asc) }
  scope :tri_prix_desc, ->    { order(prix: :desc) }
end