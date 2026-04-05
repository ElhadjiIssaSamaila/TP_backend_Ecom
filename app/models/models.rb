# ============================================================
# MODELS — Theme N°4 Commerce en Ligne
# Conforme au MLD impose (5 tables : client, produit,
# commande, ligne, administrateur)
# ============================================================

# app/models/client.rb
class Client < ApplicationRecord
  self.primary_key = :id_client

  has_secure_password validations: false   # utilise mot_de_passe comme password_digest

  has_many :commandes, foreign_key: :id_client

  before_save { self.email = email.downcase }

  validates :nom,         presence: true
  validates :prenom,      presence: true
  validates :adresse,     presence: true
  validates :code_postal, presence: true
  validates :ville,       presence: true
  validates :email,       presence: true, uniqueness: true,
                          format: { with: URI::MailTo::EMAIL_REGEXP }

  # Authentification manuelle (mot_de_passe = champ du MLD impose)
  def authenticate_password(plain)
    BCrypt::Password.new(mot_de_passe) == plain
  end

  def self.register(params)
    client = new(params)
    client.mot_de_passe = BCrypt::Password.create(params[:mot_de_passe])
    client
  end
end

# ─────────────────────────────────────────────────────────────
# app/models/produit.rb
class Produit < ApplicationRecord
  self.primary_key = :id_produit

  has_many :lignes, foreign_key: :id_produit

  CATEGORIES = %w[informatique video divers].freeze

  validates :designation, presence: true
  validates :marque,      presence: true
  validates :prix,        presence: true, numericality: { greater_than: 0 }
  validates :categorie,   inclusion: { in: CATEGORIES }
  validates :stock,       numericality: { greater_than_or_equal_to: 0 }

  scope :par_categorie, ->(c)  { where(categorie: c) if c.present? }
  scope :tri_marque,    ->     { order(:marque, :designation) }
  scope :tri_prix_asc,  ->     { order(prix: :asc) }
  scope :tri_prix_desc, ->     { order(prix: :desc) }
end

# ─────────────────────────────────────────────────────────────
# app/models/commande.rb
class Commande < ApplicationRecord
  self.primary_key = :id_commande

  belongs_to :client,  foreign_key: :id_client,  primary_key: :id_client
  has_many   :lignes,  foreign_key: :id_commande, primary_key: :id_commande,
             dependent: :destroy

  STATUTS = %w[en_attente validee expediee annulee].freeze
  validates :montant_total, numericality: { greater_than: 0 }
  validates :statut, inclusion: { in: STATUTS }

  before_create { self.date_commande = Time.current }
end

# ─────────────────────────────────────────────────────────────
# app/models/ligne.rb
class Ligne < ApplicationRecord
  self.primary_key = :id_ligne

  belongs_to :commande, foreign_key: :id_commande, primary_key: :id_commande
  belongs_to :produit,  foreign_key: :id_produit,  primary_key: :id_produit

  validates :quantite,     numericality: { greater_than: 0 }
  validates :prix_unitaire, numericality: { greater_than: 0 }

  def sous_total
    quantite * prix_unitaire
  end
end

# ─────────────────────────────────────────────────────────────
# app/models/administrateur.rb
class Administrateur < ApplicationRecord
  self.primary_key = :id_admin

  before_save { self.email = email.downcase }
  validates :email, presence: true, uniqueness: true
  validates :nom,   presence: true

  def authenticate_password(plain)
    BCrypt::Password.new(mot_de_passe) == plain
  end

  def self.create_with_password(params)
    admin = new(params)
    admin.mot_de_passe = BCrypt::Password.create(params[:mot_de_passe])
    admin
  end
end
