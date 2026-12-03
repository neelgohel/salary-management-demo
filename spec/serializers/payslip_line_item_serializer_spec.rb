require "rails_helper"

RSpec.describe PayslipLineItemSerializer do
  it "serializes payslip line-item attributes" do
    country = create(:country)
    component = PayComponent.create!(
      name: "Base Pay",
      calculation_type: "fixed",
      value: 1_000,
      country: country
    )
    line_item = PayslipLineItem.create!(
      payslip: create(:payslip),
      line_item: component,
      amount: 1_000
    )
    serialized = ActiveModelSerializers::SerializableResource.new(
      line_item,
      serializer: described_class
    ).as_json

    expect(serialized).to include(
      id: line_item.id,
      payslip_id: line_item.payslip_id,
      line_item_type: "PayComponent",
      line_item_id: component.id,
      amount: 1_000.0,
      created_at: line_item.created_at,
      updated_at: line_item.updated_at
    )
  end
end
