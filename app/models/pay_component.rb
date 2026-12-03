class PayComponent < ApplicationRecord
  CALCULATION_TYPES = {
    fixed: 'fixed',
    percentage: 'percentage'
  }.freeze

  belongs_to :country
  has_many :payslip_line_items, as: :line_item

  validates :name, :calculation_type, :value, presence: true
  validates :calculation_type, inclusion: { in: CALCULATION_TYPES.values }

  def calculate_amount(amount)
    if calculation_type == CALCULATION_TYPES[:percentage]
      amount = amount * value / 100
    else
      amount = value
    end
    amount
  end
end
