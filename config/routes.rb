# [ВЛАСНА ЛОГІКА] RESTful-маршрути за SRS GameZone
Rails.application.routes.draw do
  root "home#index"

  resources :products, only: %i[index show] do
    resources :reviews, only: :create
  end

  resource :cart, only: :show do
    delete :clear
  end
  resources :cart_items, only: %i[create update destroy]

  get    "wishlist", to: "wishlists#show", as: :wishlist
  post   "wishlist/:product_id", to: "wishlists#add", as: :add_to_wishlist
  delete "wishlist/:product_id", to: "wishlists#remove", as: :remove_from_wishlist

  get    "compare", to: "comparisons#show", as: :compare
  post   "compare/:product_id", to: "comparisons#add", as: :add_to_compare
  delete "compare/:product_id", to: "comparisons#remove", as: :remove_from_compare
  delete "compare", to: "comparisons#clear", as: :clear_compare

  resources :orders, only: %i[index show new create]
  resources :contact_messages, only: %i[new create]
  get "contacts", to: "contact_messages#new"

  get    "signup", to: "users#new"
  resources :users, only: :create
  get    "login",  to: "sessions#new"
  post   "login",  to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  namespace :admin do
    root "dashboard#index"
    resources :categories, :products, except: :show   # сторінок show в адмінці немає — редагування через edit
    resources :orders, only: %i[index show update]
    resources :reviews, only: %i[index update destroy]
    resources :contact_messages, only: %i[index update]
  end

  get "up" => "rails/health#show", as: :rails_health_check # [RAILS]
end
