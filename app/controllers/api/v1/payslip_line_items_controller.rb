class Api::V1::PayslipLineItemsController < Api::V1::BaseController
  def index
    payslip_line_items = Employee.find(params[:employee_id])
                               .payslips
                               .find(params[:payslip_id])
                               .payslip_line_items
                               .order(:id)

    render_success(payslip_line_items)
  end
end
