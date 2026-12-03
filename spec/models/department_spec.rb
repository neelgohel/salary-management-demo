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

  describe "associations" do
    it "returns employees through its designations" do
      department = create(:department)
      designation = create(:designation, department: department)
      employee = create(:employee)
      create(:employee_designation, employee: employee, designation: designation)

      expect(department.designations).to contain_exactly(designation)
      expect(department.employees).to contain_exactly(employee)
    end
  end
end
