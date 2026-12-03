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

    it "allows a non-overlapping period for the same employee and designation" do
      existing_employee_designation = create(:employee_designation, employee: employee, designation: designation)
      employee_designation = build(
        :employee_designation,
        employee: employee,
        designation: designation,
        from_date: existing_employee_designation.to_date + 1.day,
        to_date: existing_employee_designation.to_date + 1.year,
        is_current: false
      )

      expect(employee_designation).to be_valid
    end

    it "rejects overlapping periods for the same employee even with different designations" do
      create(
        :employee_designation,
        employee: employee,
        designation: designation,
        from_date: Date.new(2026, 1, 1),
        to_date: Date.new(2026, 3, 1)
      )
      overlapping_period = build(
        :employee_designation,
        employee: employee,
        designation: create(:designation),
        from_date: Date.new(2026, 2, 1),
        to_date: Date.new(2026, 8, 1),
        is_current: false
      )

      expect(overlapping_period).not_to be_valid
      expect(overlapping_period.errors[:from_date]).to be_present
    end

    it "treats a nil to_date on an existing period as open-ended" do
      create(
        :employee_designation,
        employee: employee,
        designation: designation,
        from_date: Date.new(2026, 1, 1),
        to_date: nil
      )
      later_period = build(
        :employee_designation,
        employee: employee,
        designation: create(:designation),
        from_date: Date.new(2027, 1, 1),
        to_date: Date.new(2027, 12, 31),
        is_current: false
      )

      expect(later_period).not_to be_valid
      expect(later_period.errors[:from_date]).to be_present
    end

    it "treats a nil to_date on a new period as open-ended" do
      create(
        :employee_designation,
        employee: employee,
        designation: designation,
        from_date: Date.new(2026, 1, 1),
        to_date: Date.new(2026, 3, 1)
      )
      open_ended_period = build(
        :employee_designation,
        employee: employee,
        designation: create(:designation),
        from_date: Date.new(2026, 2, 1),
        to_date: nil,
        is_current: false
      )

      expect(open_ended_period).not_to be_valid
      expect(open_ended_period.errors[:from_date]).to be_present
    end

    it "rejects a second current designation for the same employee" do
      create(
        :employee_designation,
        employee: employee,
        designation: designation,
        from_date: Date.new(2026, 1, 1),
        to_date: Date.new(2026, 3, 1)
      )
      second_current_designation = build(
        :employee_designation,
        employee: employee,
        designation: create(:designation),
        from_date: Date.new(2026, 3, 2),
        to_date: Date.new(2026, 8, 1)
      )

      expect(second_current_designation).not_to be_valid
      expect(second_current_designation.errors[:is_current]).to be_present
    end

    it "allows multiple non-current designations for an employee" do
      create(
        :employee_designation,
        employee: employee,
        designation: designation,
        from_date: Date.new(2026, 1, 1),
        to_date: Date.new(2026, 3, 1),
        is_current: false
      )
      next_non_current_designation = build(
        :employee_designation,
        employee: employee,
        designation: create(:designation),
        from_date: Date.new(2026, 3, 2),
        to_date: Date.new(2026, 8, 1),
        is_current: false
      )

      expect(next_non_current_designation).to be_valid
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

  end
end
