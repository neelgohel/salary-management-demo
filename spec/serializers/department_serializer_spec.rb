require "rails_helper"

RSpec.describe DepartmentSerializer do
  it "serializes the public department attributes" do
    department = create(:department)
    serialized = ActiveModelSerializers::SerializableResource.new(department, serializer: described_class).as_json

    expect(serialized).to include(
      id: department.id,
      name: department.name,
      created_at: department.created_at,
      updated_at: department.updated_at
    )
  end
end
