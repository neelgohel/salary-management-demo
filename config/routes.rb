Rails.application.routes.draw do
  devise_for :employees,
             path: "api/v1/employees",
             only: [ :sessions, :passwords, :invitations ],
             controllers: { sessions: "api/v1/sessions", passwords: "api/v1/passwords", invitations: "api/v1/invitations" }

  namespace :api do
    namespace :v1 do
      get "employees/current"
      resources :employees, except: :destroy do
        resources :employee_designations
        resources :payslips, only: %i[index create] do
          resources :payslip_line_items, only: :index
        end
      end

      resources :countries, except: :destroy do
        resources :pay_components, only: :index
        resources :pay_deductions, only: :index
      end
      resources :designations, :departments, except: :destroy
    end
  end
end
