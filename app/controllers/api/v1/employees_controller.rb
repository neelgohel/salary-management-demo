class Api::V1::EmployeesController < Api::V1::BaseController
  def index
    render_success(Employee.all)
  end
end
