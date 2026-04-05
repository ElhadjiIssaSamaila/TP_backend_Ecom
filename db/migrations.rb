# ============================================================
# MIGRATIONS Rails — Theme N°4 Commerce en Ligne
# Placer dans db/migrate/ avec le prefixe timestamp
# Executer : rails db:migrate
# ============================================================

# db/migrate/20240101000001_create_clients.rb
class CreateClients < ActiveRecord::Migration[7.1]
  def change
    create_table :clients, primary_key: :id_client do |t|
      t.string  :nom,          null: false, limit: 80
      t.string  :prenom,       null: false, limit: 80
      t.string  :adresse,      null: false, limit: 200
      t.string  :code_postal,  null: false, limit: 10
      t.string  :ville,        null: false, limit: 100
      t.string  :email,        null: false, limit: 150, index: { unique: true }
      t.string  :mot_de_passe, null: false, limit: 255
      t.string  :tel,          null: true,  limit: 20
    end
  end
end

# ─────────────────────────────────────────────────────────────
# db/migrate/20240101000002_create_produits.rb
class CreateProduits < ActiveRecord::Migration[7.1]
  def change
    create_table :produits, primary_key: :id_produit do |t|
      t.string  :designation, null: false, limit: 200
      t.string  :marque,      null: false, limit: 80
      t.decimal :prix,        null: false, precision: 8, scale: 2
      t.string  :categorie,   null: false, limit: 20  # informatique|video|divers
      t.text    :description
      t.integer :stock,       null: false, default: 0
      t.string  :photo_url,   limit: 255
    end
  end
end

# ─────────────────────────────────────────────────────────────
# db/migrate/20240101000003_create_commandes.rb
class CreateCommandes < ActiveRecord::Migration[7.1]
  def change
    create_table :commandes, primary_key: :id_commande do |t|
      t.integer  :id_client,         null: false
      t.datetime :date_commande,     null: false, default: -> { "CURRENT_TIMESTAMP" }
      t.decimal  :montant_total,     null: false, precision: 10, scale: 2
      t.string   :adresse_livraison, limit: 200
      t.string   :cp_livraison,      limit: 10
      t.string   :ville_livraison,   limit: 100
      t.string   :statut,            null: false, default: "en_attente", limit: 20
    end
    add_foreign_key :commandes, :clients, column: :id_client, primary_key: :id_client
  end
end

# ─────────────────────────────────────────────────────────────
# db/migrate/20240101000004_create_lignes.rb
class CreateLignes < ActiveRecord::Migration[7.1]
  def change
    create_table :lignes, primary_key: :id_ligne do |t|
      t.integer :id_commande,  null: false
      t.integer :id_produit,   null: false
      t.integer :quantite,     null: false
      t.decimal :prix_unitaire, null: false, precision: 8, scale: 2
    end
    add_foreign_key :lignes, :commandes, column: :id_commande, primary_key: :id_commande
    add_foreign_key :lignes, :produits,  column: :id_produit,  primary_key: :id_produit
  end
end

# ─────────────────────────────────────────────────────────────
# db/migrate/20240101000005_create_administrateurs.rb
class CreateAdministrateurs < ActiveRecord::Migration[7.1]
  def change
    create_table :administrateurs, primary_key: :id_admin do |t|
      t.string :email,        null: false, limit: 150, index: { unique: true }
      t.string :mot_de_passe, null: false, limit: 255
      t.string :nom,          null: false, limit: 100
    end
  end
end
