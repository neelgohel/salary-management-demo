require 'rails_helper'

RSpec.describe EmployeeCtc, type: :model do
  describe "validations" do
    it "requires a CTC amount" do
      employee_ctc = described_class.new(
        employee: build(:employee),
        designation: build(:designation),
        ctc: nil
      )

      expect(employee_ctc).not_to be_valid
      expect(employee_ctc.errors[:ctc]).to be_present
    end

    it "requires an employee and designation" do
      employee_ctc = described_class.new(ctc: 120_000)

      expect(employee_ctc).not_to be_valid
      expect(employee_ctc.errors[:employee]).to be_present
      expect(employee_ctc.errors[:designation]).to be_present
    end

    it "is valid with an employee, designation, and CTC amount" do
      employee_ctc = described_class.new(
        employee: build(:employee),
        designation: build(:designation),
        ctc: 120_000
      )

      expect(employee_ctc).to be_valid
    end
  end
end
