Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :complexity_scores, only: %i[create show], param: :id
    end
  end
end
