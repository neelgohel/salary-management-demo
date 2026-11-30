require 'rails_helper'

RSpec.describe EmployeeDesignation, type: :model do
  let(:employee) { create(:employee) }
  let(:designation) { create(:designation) }

  describe "validations" do
    it "requires a from_date" do
      employee_designation = build(
        :employee_designation,
        employee: employee,
        designation: designation,
        from_date: nil
      )

      expect(employee_designation).not_to be_valid
      expect(employee_designation.errors[:from_date]).to be_present
    end

    it "is valid with a from_date" do
      employee_designation = build(:employee_designation, employee: employee, designation: designation)

      expect(employee_designation).to be_valid
    end

    it "rejects a duplicate employee, designation, from_date, and to_date" do
      existing_employee_designation = create(:employee_designation, employee: employee, designation: designation)
      duplicate = build(
        :employee_designation,
        employee: employee,
        designation: designation,
        from_date: existing_employee_designation.from_date,
        to_date: existing_employee_designation.to_date
      )

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:employee_id]).to be_present
    end

    it "rejects a duplicate combination when to_date is nil" do
      existing_employee_designation = create(
        :employee_designation,
        employee: employee,
        designation: designation,
        to_date: nil
      )
      duplicate = build(
        :employee_designation,
        employee: employee,
        designation: designation,
        from_date: existing_employee_designation.from_date,
        to_date: nil
      )

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:employee_id]).to be_present
    end

    it "allows the same employee, designation, and from_date with a different to_date" do
      existing_employee_designation = create(:employee_designation, employee: employee, designation: designation)
      employee_designation = build(
        :employee_designation,
        employee: employee,
        designation: designation,
        from_date: existing_employee_designation.from_date,
        to_date: existing_employee_designation.to_date + 1.year
      )

      expect(employee_designation).to be_valid
    end

    it "allows the same employee, designation, and to_date with a different from_date" do
      existing_employee_designation = create(:employee_designation, employee: employee, designation: designation)
      employee_designation = build(
        :employee_designation,
        employee: employee,
        designation: designation,
        from_date: existing_employee_designation.from_date + 1.month,
        to_date: existing_employee_designation.to_date
      )

      expect(employee_designation).to be_valid
    end

    it "allows the same designation and dates for a different employee" do
      existing_employee_designation = create(:employee_designation, employee: employee, designation: designation)
      employee_designation = build(
        :employee_designation,
        employee: create(:employee),
        designation: designation,
        from_date: existing_employee_designation.from_date,
        to_date: existing_employee_designation.to_date
      )

      expect(employee_designation).to be_valid
    end

    it "allows the same employee and dates for a different designation" do
      existing_employee_designation = create(:employee_designation, employee: employee, designation: designation)
      employee_designation = build(
        :employee_designation,
        employee: employee,
        designation: create(:designation),
        from_date: existing_employee_designation.from_date,
        to_date: existing_employee_designation.to_date
      )

      expect(employee_designation).to be_valid
    end
  end
end
