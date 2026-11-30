class EmployeeDesignation < ApplicationRecord
  belongs_to :employee
  belongs_to :designation

  validates :from_date, presence: true
  validates :employee_id, uniqueness: {
    scope: %i[designation_id from_date to_date]
  }
end
