require 'rails_helper'

RSpec.describe Designation, type: :model do
  describe "validations" do
    it "requires a title" do
      expect(build(:designation, title: nil)).not_to be_valid
    end

    it "requires a unique title" do
      existing_designation = create(:designation)

      expect(build(:designation, title: existing_designation.title)).not_to be_valid
    end

    it "is valid with a unique title" do
      expect(build(:designation)).to be_valid
    end
  end

  describe "associations" do
    it "returns employees assigned to the designation" do
      designation = create(:designation)
      employee = create(:employee)
      create(:employee_designation, employee: employee, designation: designation)

      expect(designation.employee_designations.map(&:employee)).to contain_exactly(employee)
      expect(designation.employees).to contain_exactly(employee)
    end
  end
end
