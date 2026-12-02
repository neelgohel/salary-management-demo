require 'rails_helper'

RSpec.describe PayDeduction, type: :model do
  describe "validations" do
    it "requires a name, calculation type, value, and country" do
      pay_deduction = described_class.new

      expect(pay_deduction).not_to be_valid
      expect(pay_deduction.errors[:name]).to be_present
      expect(pay_deduction.errors[:calculation_type]).to be_present
      expect(pay_deduction.errors[:value]).to be_present
      expect(pay_deduction.errors[:country]).to be_present
    end

    it "accepts fixed and percentage calculation types" do
      %w[fixed percentage].each do |calculation_type|
        pay_deduction = described_class.new(
          name: "Tax",
          calculation_type: calculation_type,
          value: 1_000,
          country: build(:country)
        )

        expect(pay_deduction).to be_valid
      end
    end

    it "rejects an unsupported calculation type" do
      pay_deduction = described_class.new(
        name: "Tax",
        calculation_type: "unsupported",
        value: 1_000,
        country: build(:country)
      )

      expect(pay_deduction).not_to be_valid
      expect(pay_deduction.errors[:calculation_type]).to be_present
    end
  end

  describe "#calculate_amount" do
    it "returns the configured value for a fixed deduction" do
      pay_deduction = described_class.new(calculation_type: "fixed", value: 1_000)

      expect(pay_deduction.calculate_amount(10_000)).to eq(1_000)
    end

    it "calculates a percentage of the supplied amount" do
      pay_deduction = described_class.new(calculation_type: "percentage", value: 12.5)

      expect(pay_deduction.calculate_amount(10_000)).to eq(1_250)
    end
  end
end
