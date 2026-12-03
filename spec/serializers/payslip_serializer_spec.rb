require "rails_helper"

RSpec.describe PayslipSerializer do
  it "serializes payslip attributes" do
    payslip = create(:payslip)
    serialized = ActiveModelSerializers::SerializableResource.new(
      payslip,
      serializer: described_class
    ).as_json

    expect(serialized).to include(
      id: payslip.id,
      employee_id: payslip.employee_id,
      from_date: payslip.from_date,
      to_date: payslip.to_date,
      lop_days: payslip.lop_days,
      created_at: payslip.created_at,
      updated_at: payslip.updated_at
    )
  end
end
