module EmployeePayslip
  class BaseService
    attr_reader :employee_id, :lop_days, :from_date, :to_date

    def initialize(employee_id: ,from_date: ,to_date: ,lop_days: 0)
      @employee_id = employee_id
      @from_date = from_date
      @to_date = to_date
      @lop_days = lop_days
    end

    private

    def employee
      @employee ||= Employee.includes(
        :current_employee_designation,
        country: [:pay_components, :pay_deductions]
        ).find(employee_id)
    end

    def country
      @country ||= employee.country
    end

    def employee_designation
      @employee_designation ||=
        employee.employee_designations.order(from_date: :desc).find_by(
          'from_date <= ?', from_date
        )
    end

    def pay_components
      @pay_components ||= country.pay_components
    end

    def pay_deductions
      @pay_deductions ||= country.pay_deductions
    end

    def year
      @year ||= (from_date || to_date)&.year
    end

    def month
      @month ||= (from_date || to_date)&.month
    end

    def start_day
      @start_day ||= from_date.day
    end  
    
    def end_day
      @end_day ||= to_date.day
    end
  end
end