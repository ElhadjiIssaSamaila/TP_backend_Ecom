class Client < ApplicationRecord
  self.primary_key = :id_client
  has_secure_password validations: false
  has_many :commandes, foreign_key: :id_client
  before_save { self.email = email.downcase }
  validates :nom, :prenom, :adresse, :code_postal, :ville, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  def authenticate_password(plain)
    BCrypt::Password.new(mot_de_passe) == plain
  end
end