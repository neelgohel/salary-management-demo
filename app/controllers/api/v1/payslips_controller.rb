class Api::V1::PayslipsController < Api::V1::BaseController
  def index
    payslips = Employee.find(params[:employee_id])
                       .payslips
                       .order(from_date: :desc)
                       .page(params[:page])
                       .per(10)

    render_success(payslips, meta: pagination_meta(payslips))
  end

  private

  def pagination_meta(payslips)
    {
      current_page: payslips.current_page,
      total_pages: payslips.total_pages,
      total_count: payslips.total_count,
      per_page: payslips.limit_value
    }
  end
end
