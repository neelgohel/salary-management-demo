require 'rails_helper'

RSpec.describe Payslip, type: :model do
  let(:employee) { create(:employee) }
  let(:valid_attributes) do
    {
      employee: employee,
      from_date: Date.new(2024, 1, 1),
      to_date: Date.new(2024, 1, 31),
      lop_days: 0
    }
  end

  describe "validations" do
    it "requires employee, from date, to date, and LOP days" do
      payslip = described_class.new(lop_days: nil)

      expect(payslip).not_to be_valid
      expect(payslip.errors[:employee_id]).to be_present
      expect(payslip.errors[:from_date]).to be_present
      expect(payslip.errors[:to_date]).to be_present
      expect(payslip.errors[:lop_days]).to be_present
    end

    it "allows a new payslip with a database-generated ID" do
      expect(described_class.new(valid_attributes)).to be_valid
    end

    it "requires from and to dates to be in the same month and year" do
      payslip = described_class.new(valid_attributes.merge(to_date: Date.new(2024, 2, 1)))

      expect(payslip).not_to be_valid
      expect(payslip.errors[:to_date]).to be_present
    end

    it "rejects a period crossing years even when the month is the same" do
      payslip = described_class.new(valid_attributes.merge(to_date: Date.new(2025, 1, 1)))

      expect(payslip).not_to be_valid
      expect(payslip.errors[:to_date]).to be_present
    end

    it "rejects a from date after the to date" do
      payslip = described_class.new(
        valid_attributes.merge(from_date: Date.new(2024, 1, 31), to_date: Date.new(2024, 1, 1))
      )

      expect(payslip).not_to be_valid
      expect(payslip.errors[:from_date]).to be_present
    end

    it "rejects a from date in the future" do
      future_date = Date.current + 1.day
      payslip = described_class.new(
        valid_attributes.merge(from_date: future_date, to_date: future_date)
      )

      expect(payslip).not_to be_valid
      expect(payslip.errors[:from_date]).to include("cannot be in the future")
    end

    it "allows a from date of today" do
      today = Date.current
      payslip = described_class.new(
        valid_attributes.merge(from_date: today, to_date: today)
      )

      expect(payslip).to be_valid
    end

    it "requires LOP days to be nonnegative" do
      payslip = described_class.new(valid_attributes.merge(lop_days: -0.5))

      expect(payslip).not_to be_valid
      expect(payslip.errors[:lop_days]).to be_present
    end

    it "rejects another payslip for the same employee and from-date month" do
      existing = create(:payslip, employee: employee, from_date: Date.new(2024, 1, 1))
      duplicate = described_class.new(
        valid_attributes.merge(from_date: Date.new(2024, 1, 20), to_date: Date.new(2024, 1, 31))
      )

      expect(existing).to be_persisted
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:from_date]).to be_present
    end

    it "allows a payslip for another month or another employee" do
      create(:payslip, employee: employee, from_date: Date.new(2024, 1, 1))
      next_month = described_class.new(
        valid_attributes.merge(from_date: Date.new(2024, 2, 1), to_date: Date.new(2024, 2, 29))
      )
      next_year = described_class.new(
        valid_attributes.merge(from_date: Date.new(2025, 1, 1), to_date: Date.new(2025, 1, 31))
      )
      another_employee = described_class.new(valid_attributes.merge(employee: create(:employee)))

      expect(next_month).to be_valid
      expect(next_year).to be_valid
      expect(another_employee).to be_valid
    end
  end

  describe "associations" do
    it "belongs to an employee and has many payslip line items" do
      payslip = described_class.new(valid_attributes)

      expect(payslip.employee).to eq(employee)
      expect(payslip.payslip_line_items).to be_empty
    end
  end
end
