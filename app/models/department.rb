class Department < ApplicationRecord
  has_many :designations
  has_many :employee_designations, through: :designations
  has_many :employees, through: :employee_designations

  validates :name, presence: true, uniqueness: true
end
