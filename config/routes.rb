Rails.application.routes.draw do
  resources :customers, only: [:show]

  # El candidato va a agregar aquí:
  namespace :api do
    namespace :v1 do
      resources :orders, only: [:index, :create]
    end
  end
end
