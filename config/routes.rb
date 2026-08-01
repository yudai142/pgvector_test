Rails.application.routes.draw do
  get 'products/search', as: :products_search
  root "products#search"

  get "up" => "rails/health#show", as: :rails_health_check
end
