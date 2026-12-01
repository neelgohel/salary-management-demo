Rails.application.routes.draw do
  devise_for :employees,
             path: "api/v1/employees",
             only: [ :sessions ],
             controllers: { sessions: "api/v1/sessions" }

  namespace :api do
    namespace :v1 do
      resources :employees, :designations, :countries, :departments
    end
  end
end
