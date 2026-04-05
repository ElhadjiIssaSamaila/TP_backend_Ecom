Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      # Auth client
      post "auth/inscription", to: "auth#inscription"
      post "auth/connexion",   to: "auth#connexion"

      # Produits (public)
      get  "produits",     to: "produits#index"
      get  "produits/:id", to: "produits#show"

      # Commandes (client authentifié)
      get  "commandes", to: "commandes#index"
      post "commandes", to: "commandes#create"

      # Admin
      namespace :admin do
        post "auth",                    to: "auth#connexion"
        get  "produits",                to: "produits#index"
        post "produits",                to: "produits#create"
        put  "produits/:id",            to: "produits#update"
        delete "produits/:id",          to: "produits#destroy"
        get  "commandes",               to: "commandes#index"
        put  "commandes/:id",           to: "commandes#update"
      end
    end
  end
end