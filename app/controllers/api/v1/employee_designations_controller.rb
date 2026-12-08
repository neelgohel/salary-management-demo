class Api::V1::EmployeeDesignationsController < Api::V1::BaseController
  skip_before_action :employee_has_access!, only: %i[index]

  def create
    employee_designation = Employee.find(params[:employee_id])
                                         .employee_designations
                                         .new(employee_designation_params)

    if employee_designation.save
      render_success(
        employee_designation,
        I18n.t("api.v1.employee_designations.created"),
        :created
      )
    else
      render_error(employee_designation.errors.full_messages)
    end
  end

  def destroy
    employee_designation = Employee.find(params[:employee_id])
                                   .employee_designations
                                   .find(params[:id])
    employee_designation.destroy!

    render_success(
      employee_designation,
      I18n.t("api.v1.employee_designations.deleted")
    )
  end

  def index
    return unless check_employee_authorization!(employee)

    employee_designations = Employee.find(params[:employee_id])
                                 .employee_designations
                                 .order(:id)
                                 .page(params[:page])
                                 .per(10)

    render_success(employee_designations, meta: pagination_meta(employee_designations))
  end

  def update
    employee_designation = Employee.find(params[:employee_id])
                                   .employee_designations
                                   .find(params[:id])

    if employee_designation.update(employee_designation_params)
      render_success(
        employee_designation,
        I18n.t("api.v1.employee_designations.updated")
      )
    else
      render_error(employee_designation.errors.full_messages)
    end
  end

  private

  def employee_designation_params
    params.require(:employee_designation).permit(
      :designation_id, :ctc, :from_date, :to_date, :is_current
    )
  end

  def pagination_meta(employee_designations)
    {
      current_page: employee_designations.current_page,
      total_pages: employee_designations.total_pages,
      total_count: employee_designations.total_count,
      per_page: employee_designations.limit_value
    }
  end
end
