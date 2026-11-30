class Api::V1::DepartmentsController < Api::V1::BaseController
  def index
    render_success(Department.all)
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

  def department_params
    params.require(:department).permit(:name)
  end
end
