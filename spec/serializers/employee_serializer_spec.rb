require "rails_helper"

RSpec.describe EmployeeSerializer do
  it "serializes public employee attributes and associations without authentication secrets" do
    employee = create(:employee)
    serialized = ActiveModelSerializers::SerializableResource.new(employee, serializer: described_class).as_json

    expect(serialized).to include(
      id: employee.id,
      email: employee.email,
      employee_code: employee.employee_code,
      first_name: employee.first_name,
      last_name: employee.last_name,
      personal_email: employee.personal_email,
      country_id: employee.country_id,
      full_name: "#{employee.first_name} #{employee.last_name}"
    )
    expect(serialized[:country]).to include(id: employee.country.id, name: employee.country.name)
    expect(serialized.keys).not_to include(:encrypted_password, :reset_password_token, :unlock_token)
  end
end
