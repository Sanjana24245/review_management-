Rails.application.routes.draw do
  devise_for :users
  root "businesses#index"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  get "/review", to: "public_reviews#index", as: :public_reviews
  get "/feedback", to: "feedbacks#all", as: :all_feedbacks
  post "/feedback/:id/mailchimp/retry", to: "feedbacks#retry_mailchimp", as: :retry_feedback_mailchimp
  delete "/businesses/:business_id/gallery_photos/:id", to: "businesses#remove_gallery_photo", as: :remove_business_gallery_photo

  resources :businesses do
    resources :feedbacks, only: [:index]
  end

  get "/public/feedback/:business_id", to: "feedbacks#new", as: :public_feedback
  post "/public/feedback/:business_id", to: "feedbacks#create"
end
