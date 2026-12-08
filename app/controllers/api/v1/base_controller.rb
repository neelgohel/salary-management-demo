class Api::V1::BaseController < ApplicationController
  before_action :authenticate_employee!
  before_action :employee_has_access!

  def employee_has_access!
    return if current_employee.is_full_admin?

    render_error("You do not have access", :forbidden)
  end

  def check_employee_authorization!(employee)
    return true if current_employee.is_full_admin? || employee.id == current_employee.id

    render_error("You do not have access", :forbidden)
    false
  end

  def employee
    @employee ||= Employee.find(params[:employee_id])
  end
end
