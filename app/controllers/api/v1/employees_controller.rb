class Api::V1::EmployeesController < Api::V1::BaseController
  skip_before_action :employee_has_access!, only: %i[show current]
  def create
    attributes = employee_params
    employee = Employee.new(attributes.except(:employee_designations))
    employee.password = Devise.friendly_token(32)
    employee.employee_designations_attributes = attributes[:employee_designations] || []

    if employee.save
      employee.invite!
      DeviseInvitable::Invitation.where(invitable: employee).update_all(resource_created_at: employee.created_at)
      render_success(employee, I18n.t("api.v1.employees.created"), :created)
    else
      render_error(employee.errors.full_messages)
    end
  end

  def index
    employees = employee_scope.order(:id).page(params[:page]).per(10)
    render_success(employees, meta: pagination_meta(employees))
  end

  def show
    return unless check_employee_authorization!(employee)

    render_success(employee)
  end

  def current
    render_success(current_employee)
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

  def employee_params
    params.require(:employee).permit(
      :email, :employee_code, :first_name, :last_name, :personal_email,
      :country_id, :date_of_joining, :date_of_exit, :status, :mobile,
      employee_designations: %i[designation_id ctc from_date to_date is_current]
    )
  end
end
