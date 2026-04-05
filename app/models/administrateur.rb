class Administrateur < ApplicationRecord
  self.primary_key = :id_admin
  before_save { self.email = email.downcase }
  validates :email, presence: true, uniqueness: true
  validates :nom, presence: true

  def authenticate_password(plain)
    BCrypt::Password.new(mot_de_passe) == plain
  end
end