Rails.application.routes.draw do
  # Liveness probe for Docker/Kubernetes (200 when the app boots)
  get "up" => "rails/health#show", as: :rails_health_check

  get "configuration/index"

  devise_for :users

  patch "/users/approve/:id", to: "users#toggle_approve", as: :toggle_approve_user
  patch "/users/removable/:id", to: "users#toggle_removable", as: :toggle_removable_user

  resources :users

  namespace :test_server do
    get "file_downloads/by-label/:label", to: "file_downloads#by_label", as: "file_downloads_by_label",
                                          constraints: { label: %r{[^/]+} }

    resources :file_downloads

    resources :meta_information, only: %i[index]

    namespace :active_content do
      get :javascript, to: "javascript#show"
    end
    get :active_content, to: "active_content#index"

    namespace :dns_requests do
      resources :host_name, only: %i[new create]
      resources :ip_address, only: %i[new create]
    end

    namespace :reflectors do
      get :request_headers, to: "request_headers#show"
      post :request_body, to: "request_body#create"
      get :request_body, to: "request_body#show"
      get :client_ip_address, to: "client_ip_address#show"
      get :params, to: "params#show"
    end
    get :reflectors, to: "reflectors#index"

    namespace :streaming do
      get :plain, to: "plain#show"
      get :eicar, to: "eicar#show"
      get :random, to: "random#show"
    end
    get :streaming, to: "streaming#index"

    namespace :string do
      get :plain, to: "plain#show"
      get :eicar, to: "eicar#show"
      get :random, to: "random#show"
      get :sleep, to: "sleep#show"
    end
    get :string, to: "string#index"

    namespace :file_uploader do
      get :upload, to: "upload#new"
      post :upload, to: "upload#create"
    end
    get :file_uploader, to: "file_uploader#index"

    namespace :generator do
      get :xhr, to: "xhr#show", format: false
    end
    get :generator, to: "generator#index"

    resources :whois_requests, only: %i[new create]
  end

  scope module: "test_server" do
    root "dashboard#show"

    get "/dashboard", to: "dashboard#show"
    get "/static", to: "static#index"
  end
end
