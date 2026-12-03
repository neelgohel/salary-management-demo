Rails.application.routes.draw do
  devise_for :employees,
             path: "api/v1/employees",
             only: [ :sessions, :passwords, :invitations ],
             controllers: { sessions: "api/v1/sessions", passwords: "api/v1/passwords", invitations: "api/v1/invitations" }

  namespace :api do
    namespace :v1 do
      resources :employees, except: :destroy do
        resources :employee_designations, only: :index
        resources :payslips, only: :index do
          resources :payslip_line_items, only: :index
        end
      end

      resources :designations, :countries, :departments, except: :destroy
    end
  end
end
