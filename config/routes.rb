Rails.application.routes.draw do
  root "top#index"

  resources :runs do
    resources :cars do
      resources :seats do
      end
    end
    
    resources :reservations do
      get :confirm, on: :collection
      get :complete, on: :collection
    end
  end
  
  resources :users do
    resources :reservations do
    end
  end

  resources :reservations do
    get "confirm", on: :collection
    get "complete", on: :collection
    resources :reservation_seats, only: [:index]
  end

  resource :login, only: [:new, :create, :destroy]

  namespace :staff do
    root "top#index"

    resources :runs do
      resources :cars do
        resources :seats do
        end
      end
    end

    resources :users do
      resources :reservations do
      end
    end

    resources :reservations do
      get :confirm, on: :collection
      get :complete, on: :collection
    end
  end

  namespace :operator do
    root "top#index"
    resources :runs do
    end
  end
end
