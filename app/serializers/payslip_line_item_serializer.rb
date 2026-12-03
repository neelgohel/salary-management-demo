class PayslipLineItemSerializer < ApplicationSerializer
  attributes :id, :payslip_id, :line_item_type, :line_item_id,
             :amount, :calculatabe_amount,:created_at, :updated_at

  belongs_to :line_item, polymorphic: true
end
