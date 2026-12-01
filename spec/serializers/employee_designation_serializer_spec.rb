require "rails_helper"

RSpec.describe EmployeeDesignationSerializer do
  it "serializes employee designation dates and associations" do
    employee_designation = create(:employee_designation)
    serialized = ActiveModelSerializers::SerializableResource.new(
      employee_designation,
      serializer: described_class
    ).as_json

    expect(serialized).to include(
      id: employee_designation.id,
      employee_id: employee_designation.employee_id,
      designation_id: employee_designation.designation_id,
      from_date: employee_designation.from_date,
      to_date: employee_designation.to_date
    )
    expect(serialized[:employee]).to include(
      id: employee_designation.employee.id,
      email: employee_designation.employee.email
    )
    expect(serialized[:designation]).to include(
      id: employee_designation.designation.id,
      title: employee_designation.designation.title
    )
  end
end
