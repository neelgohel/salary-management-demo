class PayslipBreakupService
  attr_reader :employee_id, :lop_days, :start_day, :month, :year
  def initialize(employee_id: , start_day: 1, month: , year: ,lop_days: 0)
    @employee_id = employee_id
    @lop_days = lop_days
    @month = month
    @year = year
    @start_day = start_day
  end

  def run
    result = { monthly_ctc_pay: monthly_ctc_pay }
    result[:payable_total_amount] = monthly_ctc_pay * payable_multiplier
    result[:net_amount] = monthly_ctc_pay * payable_multiplier
    calculate_pay_components(result)
    calculate_pay_deductions(result)

    result
  end

  private

  def payable_multiplier
    start_date = Date.new(year, month, start_day)
    end_date = start_date.end_of_month
    workdays = (end_date - start_date).to_i + 1
    total_days = (end_date - (end_date.beginning_of_month)).to_i + 1 
    payable_days = workdays - lop_days
    if payable_days <= 0
      raise "Cannot generate payslip breakup for 0 or less days"
    end
    (payable_days.to_f / total_days)
  end

  def calculate_pay_components(result)
    result[:pay_components] = {}
    pay_components.each do |pay_component|
      result[:pay_components][pay_component.name] = pay_component.calculate_amount(monthly_ctc_pay) * payable_multiplier
    end
    result[:pay_components]['Total Amount'] = result[:pay_components].values.sum
  end

  def calculate_pay_deductions(result)
    result[:pay_deductions] = {}
    pay_deductions.each do |pay_deduction|
      deductible_amount = pay_deduction.calculate_amount(monthly_ctc_pay) * payable_multiplier
      result[:pay_deductions][pay_deduction.name] = deductible_amount
      result[:net_amount] -= deductible_amount
    end
    result[:pay_deductions]['Total Deductions'] = result[:pay_deductions].values.sum
  end

  def monthly_ctc_pay
    employee_designation.ctc / 12
  end

  def employee
    @employee ||= Employee.find(employee_id)
  end

  def country
    @country ||= employee.country
  end

  def employee_designation
    @employee_designation ||= employee.employee_designations.find_by(is_current: true)
  end

  def pay_components
    @pay_components ||= country.pay_components
  end

  def pay_deductions
    @pay_deductions ||= country.pay_deductions
  end
end