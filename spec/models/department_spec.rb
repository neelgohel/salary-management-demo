require 'rails_helper'

RSpec.describe Department, type: :model do
  describe "validations" do
    it "requires a name" do
      expect(build(:department, name: nil)).not_to be_valid
    end

    it "requires a unique name" do
      existing_department = create(:department)

      expect(build(:department, name: existing_department.name)).not_to be_valid
    end

    it "is valid with a unique name" do
      expect(build(:department)).to be_valid
    end
  end
end
