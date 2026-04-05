# ============================================================
# config/routes.rb
# ============================================================
Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do

      # ── Authentification clients ──────────────────────────
      post "auth/inscription", to: "auth#inscription"
      post "auth/connexion",   to: "auth#connexion"

      # ── Catalogue produits (public) ───────────────────────
      resources :produits, only: [:index, :show], param: :id

      # ── Commandes (client connecte) ───────────────────────
      resources :commandes, only: [:index, :create]

      # ── Espace administration (prive) ─────────────────────
      namespace :admin do
        post "auth", to: "auth#connexion"

        resources :produits,  only: [:index, :create, :update, :destroy]
        resources :commandes, only: [:index, :update]
      end

    end
  end

  # Sante de l'API
  get "/health", to: proc { [200, {}, [{ ok: true }.to_json]] }
end


# ============================================================
# config/database.yml
# ============================================================
# default: &default
#   adapter: mysql2
#   encoding: utf8mb4
#   pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
#   username: <%= ENV["DB_USERNAME"] || "root" %>
#   password: <%= ENV["DB_PASSWORD"] || "" %>
#   host: localhost
#
# development:
#   <<: *default
#   database: magasina
#
# test:
#   <<: *default
#   database: magasina_test
#
# production:
#   <<: *default
#   database: magasina_production


# ============================================================
# config/application.rb — Ajouter api_only
# ============================================================
# module ECommerce
#   class Application < Rails::Application
#     config.api_only = true
#   end
# end


# ============================================================
# config/initializers/cors.rb
# ============================================================
Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins "http://localhost:3000"   # URL Next.js dev
    resource "*",
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options],
      expose:  ["Authorization"]
  end
end


# ============================================================
# Gemfile — Gems necessaires
# ============================================================
# gem "mysql2",    "~> 0.5"
# gem "jwt",       "~> 2.7"
# gem "rack-cors", "~> 2.0"
# gem "bcrypt",    "~> 3.1"
# gem "mail"
#
# Gems a commenter (inutiles en mode API) :
# # gem "sprockets-rails"
# # gem "importmap-rails"
# # gem "turbo-rails"
# # gem "stimulus-rails"
