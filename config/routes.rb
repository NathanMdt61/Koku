Rails.application.routes.draw do
  devise_for :users

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that la app est en vie.
  get "up" => "rails/health#show", as: :rails_health_check

  # "/" : landing page si déconnecté, dashboard (agenda + tendances) si connecté
  root "home#index"

  resources :animes, only: [:index, :show]

  resources :reviews, only: [:create, :update]

  resources :notifications, only: [:index] do
    member { patch :mark_as_read }
  end

  resource :profile, only: [:show], controller: "profiles"

  resources :watchlist_entries, only: [:index, :create, :update, :destroy] do
    member { patch :advance_episode }
  end
end
