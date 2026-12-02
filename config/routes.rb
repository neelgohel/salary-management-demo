Rails.application.routes.draw do
  devise_for :employees,
             path: "api/v1/employees",
             only: [ :sessions, :passwords, :invitations ],
             controllers: { sessions: "api/v1/sessions", passwords: "api/v1/passwords", invitations: "api/v1/invitations" }

  namespace :api do
    namespace :v1 do
      resources :employees, :designations, :countries, :departments
    end
  end
end
