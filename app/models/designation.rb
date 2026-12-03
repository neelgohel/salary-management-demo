class Designation < ApplicationRecord
  belongs_to :department

  has_many :employee_designations
  has_many :employees, through: :employee_designations

  validates :title, presence: true, uniqueness: true
end
