require 'rails_helper'

RSpec.describe Country, type: :model do
  describe "validations" do
    it "requires a name" do
      expect(build(:country, name: nil)).not_to be_valid
    end

    it "requires a unique name" do
      existing_country = create(:country)

      expect(build(:country, name: existing_country.name)).not_to be_valid
    end

    it "is valid with a unique name" do
      expect(build(:country)).to be_valid
    end
  end
end
