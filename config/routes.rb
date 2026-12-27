Rails.application.routes.draw do
  # Answers 200 when the app is up. Hosts use it as a health check.
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      post "/signup", to: "users#create"
      post "/login", to: "auth#create"
      get "/current_user", to: "auth#show"

      # Game data. Only db/seeds.rb writes it.
      resources :bugs, only: :index
      resources :fish, only: :index
      resources :fossils, only: :index
      resources :villagers, only: :index
      resources :collectables, only: %i[index show]

      # The signed-in user's own data.
      resources :dailychecklists, only: %i[show update]
      resources :tasks, only: %i[show create destroy]
    end
  end
end
