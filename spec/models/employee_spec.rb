require 'rails_helper'

RSpec.describe Employee, type: :model do
  describe "validations" do
    it "requires all specified attributes" do
      %i[email first_name last_name personal_email employee_code date_of_joining status mobile].each do |attribute|
        employee = build(:employee, attribute => nil)

        expect(employee).not_to be_valid
        expect(employee.errors[attribute]).to be_present
      end
    end

    it "is valid with valid employee details and email addresses" do
      expect(build(:employee)).to be_valid
    end

    it "rejects an exit date before the joining date" do
      employee = build(:employee, date_of_exit: Date.new(2024, 1, 14))

      expect(employee).not_to be_valid
      expect(employee.errors[:date_of_exit]).to be_present
    end

    it "rejects an invalid email format" do
      employee = build(:employee, email: "invalid-email")

      expect(employee).not_to be_valid
      expect(employee.errors[:email]).to be_present
    end

    it "requires a unique email" do
      existing_employee = create(:employee)
      employee = build(:employee, email: existing_employee.email)

      expect(employee).not_to be_valid
      expect(employee.errors[:email]).to be_present
    end

    it "rejects an invalid personal email format" do
      employee = build(:employee, personal_email: "invalid-email")

      expect(employee).not_to be_valid
      expect(employee.errors[:personal_email]).to be_present
    end

    it "requires a unique personal email" do
      existing_employee = create(:employee)
      employee = build(:employee, personal_email: existing_employee.personal_email)

      expect(employee).not_to be_valid
      expect(employee.errors[:personal_email]).to be_present
    end

    it "requires a unique mobile number" do
      existing_employee = create(:employee)
      employee = build(:employee, mobile: existing_employee.mobile)

      expect(employee).not_to be_valid
      expect(employee.errors[:mobile]).to be_present
    end
  end

  describe "associations" do
    it "returns its current designation through its current employee designation" do
      employee = create(:employee)
      designation = create(:designation)
      create(:employee_designation, employee: employee, designation: designation, is_current: true)

      expect(employee.designations).to contain_exactly(designation)
      expect(employee.current_designation).to eq(designation)
    end
  end
end
