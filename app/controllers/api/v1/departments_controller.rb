class Api::V1::DepartmentsController < Api::V1::BaseController
  def index
    departments = department_scope.order(:id).page(params[:page]).per(10)
    render_success(departments, meta: pagination_meta(departments))
  end

  def create
    department = Department.new(department_params)

    if department.save
      render_success(department, I18n.t("api.v1.departments.created"), :created)
    else
      render_error(department.errors.full_messages)
    end
  end

  def update
    department = Department.find(params[:id])

    if department.update(department_params)
      render_success(department, I18n.t("api.v1.departments.updated"))
    else
      render_error(department.errors.full_messages)
    end
  end

  private

  def department_scope
    scope = Department.all

    if params[:search].present?
      search = "%#{Department.sanitize_sql_like(params[:search].to_s)}%"
      scope = scope.where("name ILIKE :search", search: search)
    end

    scope
  end

  def pagination_meta(departments)
    {
      current_page: departments.current_page,
      total_pages: departments.total_pages,
      total_count: departments.total_count,
      per_page: departments.limit_value
    }
  end

  def department_params
    params.require(:department).permit(:name)
  end
end
