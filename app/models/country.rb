class Country < ApplicationRecord
  validates :name, presence: true, uniqueness: true
  validates :currency, presence: true

  has_many :employees
  has_many :pay_components
  has_many :pay_deductions
end
