class PayslipLineItem < ApplicationRecord
  belongs_to :payslip
  belongs_to :line_item, polymorphic: true

  validates :amount, presence: true
  validates :line_item_type, inclusion: { in: %w[PayComponent PayDeduction] }
  validates :line_item_id, uniqueness: { scope: [ :payslip_id, :line_item_type ] }

  def calculatabe_amount
    amt = line_item_type == 'PayDeduction' ? -amount : amount
    amt.round(2)
  end
end
