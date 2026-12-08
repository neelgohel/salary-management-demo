class PayslipLineItemSerializer < ApplicationSerializer
  attributes :id, :payslip_id, :line_item_type, :line_item_id,
             :amount, :calculatabe_amount, :created_at, :updated_at

  # belongs_to :line_item, polymorphic: true

  attribute :line_item do |object|
    object.object.line_item
  end
end
