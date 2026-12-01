require "rails_helper"

RSpec.describe DesignationSerializer do
  it "serializes designation attributes and its department" do
    designation = create(:designation)
    serialized = ActiveModelSerializers::SerializableResource.new(designation, serializer: described_class).as_json

    expect(serialized).to include(
      id: designation.id,
      title: designation.title,
      department_id: designation.department_id
    )
    expect(serialized[:department]).to include(
      id: designation.department.id,
      name: designation.department.name
    )
  end
end
