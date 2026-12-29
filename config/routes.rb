# frozen_string_literal: true

Rails.application.routes.draw do
  root "calculator#show"

  resources :workouts do
    resource :results, only: [:edit, :update]
  end
  resources :exercises, only: [:index, :show, :edit, :update], param: :slug
  resources :marks, only: [:new, :create, :destroy]

  get "up" => "rails/health#show", :as => :rails_health_check
  get "manifest" => "rails/pwa#manifest", :as => :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", :as => :pwa_service_worker
end
