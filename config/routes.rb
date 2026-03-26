Rails.application.routes.draw do
  namespace :operator do
    root "top#index"
    resources :runs do
    end
  end
end
