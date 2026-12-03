class Api::V1::EmployeeDesignationsController < Api::V1::BaseController
  def index
    employee_designations = Employee.find(params[:employee_id])
                                 .employee_designations
                                 .order(:id)
                                 .page(params[:page])
                                 .per(10)

    render_success(employee_designations, meta: pagination_meta(employee_designations))
  end

  private

  def pagination_meta(employee_designations)
    {
      current_page: employee_designations.current_page,
      total_pages: employee_designations.total_pages,
      total_count: employee_designations.total_count,
      per_page: employee_designations.limit_value
    }
  end
end
