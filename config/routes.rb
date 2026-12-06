Rails.application.routes.draw do # rubocop:disable Metrics/BlockLength -- arquivo unico de rotas do projeto
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # pagina inicial de reserva em app/salvaguarda e o sair do estudante, que nao tinha como sair
  root 'inicio#show'
  delete 'sair', to: 'inicio#sair', as: :sair
  get "cardapio", to: "cardapios#show", as: :cardapio_atual
  # cardapio completo do dia e da semana da reserva, a pagina da Natalia em /cardapio segue como esta
  get 'cardapio/hoje', to: 'cardapio_completo#hoje', as: :cardapio_hoje
  get 'cardapio/semana', to: 'cardapio_completo#semana', as: :cardapio_semana
  resources :users, only: %i[new create], path: "cadastro"
  get "login", to: "sessions#new", as: :login
  post "login", to: "sessions#create"

  # Recarga de Saldo (issue #2)
  get "recarga", to: "recargas#new", as: :nova_recarga
  resources :recargas, only: %i[create show] do
    patch :confirmar, on: :member
  end

  # extrato e historico da issue 3 e exportacao em pdf da issue 11
  get 'extrato', to: 'extratos#index', as: :extrato
  get 'extrato/exportar', to: 'extratos#exportar', as: :exportar_extrato

  # Configuração do Ponto de Acesso (issue #5)
  get "ponto-de-acesso", to: "pontos_acesso#new", as: :ponto_acesso
  post "ponto-de-acesso", to: "pontos_acesso#create"
  get "operacao", to: "operacoes#show", as: :operacao

  # Validação de Entrada (issue #6)
  get "catracas/:id", to: "catracas#show", as: :catraca
  post "catracas/:id/entrada", to: "catracas#entrada", as: :entrada_catraca

  # ----------------
  # Autenticação de Funcionário
  # ----------------
  namespace :operador do
    get    "entrar", to: "sessoes#new",     as: :entrar
    post   "entrar", to: "sessoes#create"
    delete "sair",   to: "sessoes#destroy", as: :sair

    # Outras rotas do operador previstas no Spike (Issues #5, #6, #7)
    resource  :ponto,      only: [:show, :update], controller: "pontos_acesso"
    resource  :terminal,   only: [:show],          controller: "terminal"
    resources :validacoes, only: [:create]
    resources :historico,  only: [:index]
  end

  namespace :admin do
    get "relatorio", to: "relatorios#show", as: :relatorio
    get "relatorio/exportar", to: "exportacoes#show", as: :exportar_relatorio
    resources :restaurantes, except: [:destroy]
    resources :catracas, only: [:create, :update]
    resources :restaurantes, only: [:destroy] do
      member do
        patch :ativar
        patch :inativar
      end
    end
    resources :catracas, only: [:new, :edit, :destroy]
  end
  # ----------------

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end