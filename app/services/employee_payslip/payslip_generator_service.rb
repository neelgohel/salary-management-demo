module EmployeePayslip
  class PayslipGeneratorService < BaseService
    def generate
      payslip
      break_up_data = PayslipBreakupService.new(employee_id:, from_date:, to_date:, lop_days:).generate_breakup
      %i[pay_components pay_deductions].each do |key|
        break_up_data[key].values.each do |line_item|
          payslip.payslip_line_items.new(line_item)
        end
      end
      payslip.save!
      payslip
    end

    private

    def payslip
      @payslip ||= employee.payslips.new(
        from_date: from_date,
        to_date: to_date,
        lop_days: lop_days
      )
    end
  end
end
