Rails.application.routes.draw do
  get "home/index"
  # Auth
  devise_for :users

  # Página Inicial
  root 'home#index'

  # Acesso Rápido Passageiro
  post 'passenger/quick_access', to: 'passenger/sessions#quick_access'

  # Área Agência
  namespace :agencies do
    get "dashboard/index"
    root 'dashboard#index'
    resources :bookings do
      member do
        post 'generate_direct_link' # Novo: gerar link direto
        post 'schedule_alert' # Novo: agendar alerta
      end
    end
    # Passengers: permitir index, show, new e create
    resources :passengers, only: [:index, :show, :new, :create]
  end

  # Rotas públicas mínimas para criação/edição de agência (usadas pela página inicial)
  resources :agencies, only: [:new, :create, :show, :edit, :update]
    # Permitir convidar usuários para uma agência (apenas ação member)
    resources :agencies, only: [] do
      member do
        post 'invite_user'
      post 'remove_user'
        post 'transfer_owner'
      end
    end

  # Área Passageiro
  namespace :passenger do
    get "documents/new"
    get "documents/create"
    get "documents/show"
    get "documents/destroy"
    get 'access', to: 'sessions#access'
    post 'quick_access', to: 'sessions#quick_access'
    resources :bookings, only: [:index, :show]
    # Nested booking_pax documents for passenger uploads (access controlled in controller)
    resources :booking_paxes, only: [] do
      resources :documents, only: [:new, :create, :show, :destroy]
    end
    get 'bookings/pnr/:pnr', to: 'bookings#show_by_pnr', as: 'booking_by_pnr'
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Airport search API for autocomplete
  resources :airports, only: [] do
    collection do
      get :search
    end
  end

  # Route to serve a few local images reliably from app/public or app/assets
  # Example: GET /local_images/small.png
  get '/local_images/*name', to: 'local_assets#show', as: :local_image

  # Airlines management (basic CRUD + logo upload)
  resources :airlines

  # PWA (comentado)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Development-only helper to inspect theme values quickly
  if Rails.env.development?
    get '/dev/theme_info', to: 'dev_tools#theme_info'
  end
end
