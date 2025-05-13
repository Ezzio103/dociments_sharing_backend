Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      # Users routes
      post '/users', to: 'users#create'
      post '/users/login', to: 'users#login'
      get '/users/me', to: 'users#me'
      
      # Documents routes
      resources :documents do
        member do
          get :download
        end
      end
      
      # Categories routes
      resources :categories
      
      # Tags routes
      resources :tags
      
      # Questions routes
      resources :questions do
        resources :answers, shallow: true do
          member do
            post :mark_as_best
          end
        end
      end
      
      # Comments routes
      get '/comments/:commentable_type/:commentable_id', to: 'comments#index'
      post '/comments', to: 'comments#create'
      post '/comments/:id/reply', to: 'comments#reply'
      resources :comments, only: [:show, :update, :destroy]
    end
  end
end