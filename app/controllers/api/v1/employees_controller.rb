class Api::V1::EmployeesController < Api::V1::BaseController
  def index
    employees = employee_scope.order(:id).page(params[:page]).per(10)
    render_success(employees, meta: pagination_meta(employees))
  end

  def show
    render_success(employee)
  end

  private

  def employee_scope
    scope = Employee.includes(:country, current_designation: :department)

    if params[:search].present?
      search = "%#{Employee.sanitize_sql_like(params[:search].to_s)}%"
      scope = scope.where(
        "first_name ILIKE :search OR last_name ILIKE :search OR email ILIKE :search",
        search: search
      )
    end

    scope = scope.where(country_id: params[:country_id]) if params[:country_id].present?
    scope = scope.joins(:employee_designations).where(
      employee_designations: {
        is_current: true, designation_id: params[:designation_id]
      }
    ) if params[:designation_id].present?
    scope
  end

  def pagination_meta(employees)
    {
      current_page: employees.current_page,
      total_pages: employees.total_pages,
      total_count: employees.total_count,
      per_page: employees.limit_value
    }
  end

  def employee
    @employee ||= Employee.find(params[:id])
  end
end
