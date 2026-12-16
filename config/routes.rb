Rails.application.routes.draw do
  resource :session
  resource :registration, only: %i[new create]
  resources :passwords, param: :token
  resources :products
  post "recettes", to: "recipe_suggestions#create", as: :recipe_suggestions
  root "products#index"
  post "products/:id/increment", to: "quantities#increment", as: :increment_product
  post "products/:id/decrement", to: "quantities#decrement", as: :decrement_product
  resources :shopping_items, only: [ :index, :create, :destroy ]
  post "products/:id/finish", to: "shopping_items#finish_product", as: :finish_product
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
