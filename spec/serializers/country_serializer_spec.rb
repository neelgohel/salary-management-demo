require "rails_helper"

RSpec.describe CountrySerializer do
  it "serializes the public country attributes" do
    country = create(:country)
    serialized = ActiveModelSerializers::SerializableResource.new(country, serializer: described_class).as_json

    expect(serialized).to include(
      id: country.id,
      name: country.name,
      created_at: country.created_at,
      updated_at: country.updated_at
    )
  end
end
