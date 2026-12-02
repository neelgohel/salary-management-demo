class EmployeeCtc < ApplicationRecord
  belongs_to :employee
  belongs_to :designation

  validates :ctc, presence:true
end
