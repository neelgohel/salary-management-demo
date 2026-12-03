require 'rails_helper'

RSpec.describe PayslipLineItem, type: :model do
  let(:payslip) { create(:payslip) }
  let(:country) { create(:country) }
  let(:pay_component) do
    PayComponent.create!(
      name: "Base Pay",
      calculation_type: "fixed",
      value: 1_000,
      country: country
    )
  end
  let(:pay_deduction) do
    PayDeduction.create!(
      name: "Tax",
      calculation_type: "fixed",
      value: 100,
      country: country
    )
  end

  describe "validations" do
    it "requires an amount" do
      line_item = described_class.new(payslip: payslip, line_item: pay_component)

      expect(line_item).not_to be_valid
      expect(line_item.errors[:amount]).to be_present
    end

    it "accepts PayComponent and PayDeduction line items" do
      component_item = described_class.new(payslip: payslip, line_item: pay_component, amount: 1_000)
      deduction_item = described_class.new(payslip: payslip, line_item: pay_deduction, amount: 100)

      expect(component_item).to be_valid
      expect(deduction_item).to be_valid
    end

    it "rejects line item types outside PayComponent and PayDeduction" do
      line_item = described_class.new(
        payslip: payslip,
        amount: 100,
        line_item_type: "Employee",
        line_item_id: create(:employee).id
      )

      expect(line_item).not_to be_valid
      expect(line_item.errors[:line_item_type]).to be_present
    end

    it "rejects duplicate payslip, type, and line item combinations" do
      described_class.create!(payslip: payslip, line_item: pay_component, amount: 1_000)
      duplicate = described_class.new(payslip: payslip, line_item: pay_component, amount: 1_000)

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:line_item_id]).to be_present
    end

    it "allows the same line item for a different payslip or line item type" do
      described_class.create!(payslip: payslip, line_item: pay_component, amount: 1_000)
      different_payslip = described_class.new(
        payslip: create(:payslip),
        line_item: pay_component,
        amount: 1_000
      )
      different_type = described_class.new(payslip: payslip, line_item: pay_deduction, amount: 100)

      expect(different_payslip).to be_valid
      expect(different_type).to be_valid
    end
  end

  describe "associations" do
    it "associates with its payslip and a polymorphic pay component or deduction" do
      component_item = described_class.create!(payslip: payslip, line_item: pay_component, amount: 1_000)
      deduction_item = described_class.create!(payslip: payslip, line_item: pay_deduction, amount: 100)

      expect(component_item.payslip).to eq(payslip)
      expect(component_item.line_item).to eq(pay_component)
      expect(deduction_item.line_item).to eq(pay_deduction)
      expect(pay_component.payslip_line_items).to include(component_item)
      expect(pay_deduction.payslip_line_items).to include(deduction_item)
    end
  end

  describe "#calculatabe_amount" do
    it "rounds component amounts to two decimal places" do
      line_item = described_class.new(payslip: payslip, line_item: pay_component, amount: 100.456)

      expect(line_item.calculatabe_amount).to eq(100.46)
    end

    it "returns deductions as negative amounts rounded to two decimal places" do
      line_item = described_class.new(payslip: payslip, line_item: pay_deduction, amount: 100.456)

      expect(line_item.calculatabe_amount).to eq(-100.46)
    end
  end
end
