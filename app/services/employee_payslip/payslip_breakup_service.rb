module EmployeePayslip
  class PayslipBreakupService < BaseService
    def generate_breakup
      if pay_components.blank? || pay_deductions.blank?
        raise PayslipError, "Cannot generate payslip without pay components or deductions"
      end
      result = { monthly_ctc_pay: monthly_ctc_pay }
      result[:payable_total_amount] = monthly_ctc_pay * payable_multiplier
      result[:net_amount] = monthly_ctc_pay * payable_multiplier
      calculate_pay_components(result)
      calculate_pay_deductions(result)

      if result[:net_amount] < 0
        raise PayslipError, "Cannot generate payslip with negative net amount"
      end
      result
    end

    private

    def payable_multiplier
      return @payable_multiplier if @payable_multiplier.present?

      first_date = Date.new(year, month, 1)
      last_date = first_date.end_of_month
      start_date = Date.new(year, month, start_day)
      end_date = end_day ? Date.new(year, month, end_day) : last_date
      if end_date < start_date
        raise PayslipError, "End date must be before start date"
      end
      workdays = (end_date - start_date).to_i + 1
      total_days = (last_date - first_date).to_i + 1
      payable_days = workdays - lop_days
      if payable_days <= 0
        raise PayslipError, "Cannot generate payslip breakup for 0 or less days"
      end
      @payable_multiplier = (payable_days.to_f / total_days)
    end

    def calculate_pay_components(result)
      result[:pay_components] = {}
      pay_components.each do |pay_component|
        result[:pay_components][pay_component.name] = {
          amount: pay_component.calculate_amount(monthly_ctc_pay) * payable_multiplier,
          line_item_id: pay_component.id,
          line_item_type: pay_component.class.name
        }
      end
    end

    def calculate_pay_deductions(result)
      result[:pay_deductions] = {}
      pay_deductions.each do |pay_deduction|
        deductible_amount =
          if pay_deduction.calculation_type == PayDeduction::CALCULATION_TYPES[:percentage]
            pay_deduction.calculate_amount(monthly_ctc_pay) * payable_multiplier
          else
            pay_deduction.calculate_amount(monthly_ctc_pay)
          end
        result[:pay_deductions][pay_deduction.name] = {
          amount: deductible_amount,
          line_item_id: pay_deduction.id,
          line_item_type: pay_deduction.class.name
        }
        result[:net_amount] -= deductible_amount
      end
    end

    def monthly_ctc_pay
      employee_designation.ctc / 12
    end
  end
end
