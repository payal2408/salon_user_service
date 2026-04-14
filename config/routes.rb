Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      # Auth
      post   'auth/register',             to: 'auth#register'
      post   'auth/login',                to: 'auth#login'
      get    'auth/me',                   to: 'auth#me'
      delete 'auth/logout',               to: 'auth#logout'

      # Internal token validation (called by other microservices)
      get    'users/validate_token',      to: 'users#validate_token'

      # User management
      resources :users, only: [:index, :show, :update] do
        member do
          patch :deactivate
        end
      end
    end
  end

  # Health check
  get '/health', to: proc { [200, {}, [{ status: 'ok', service: 'user_service' }.to_json]] }
end
