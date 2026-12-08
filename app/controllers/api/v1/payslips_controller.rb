class Api::V1::PayslipsController < Api::V1::BaseController
  skip_before_action :employee_has_access!, only: %i[index]

  def create
    employee = Employee.find(params[:employee_id])
    payslip = employee.payslips.new(payslip_params)

    return render_error(payslip.errors.full_messages) unless payslip.valid?

    payslip = EmployeePayslip::PayslipGeneratorService.new(
      employee_id: employee.id,
      from_date: payslip.from_date,
      to_date: payslip.to_date,
      lop_days: payslip.lop_days
    ).generate

    render_success(payslip, I18n.t("api.v1.payslips.created"), :created)
  rescue EmployeePayslip::PayslipError => error
    render_error(error.message)
  rescue ActiveRecord::RecordInvalid => error
    render_error(error.record.errors.full_messages)
  end

  def index
    check_employee_authorization!(employee)

    payslips = Employee.find(params[:employee_id])
                       .payslips
                       .order(from_date: :desc)
                       .page(params[:page])
                       .per(10)

    render_success(payslips, meta: pagination_meta(payslips))
  end

  private

  def payslip_params
    params.require(:payslip).permit(:from_date, :to_date, :lop_days)
  end

  def pagination_meta(payslips)
    {
      current_page: payslips.current_page,
      total_pages: payslips.total_pages,
      total_count: payslips.total_count,
      per_page: payslips.limit_value
    }
  end
end
