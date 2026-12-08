require "rails_helper"

RSpec.describe EmployeePayslip::PayslipBreakupService do
  subject(:service) do
    described_class.new(
      employee_id: employee.id,
      from_date: from_date,
      to_date: to_date,
      lop_days: lop_days
    )
  end

  let(:country) { create(:country) }
  let(:employee) { create(:employee, country: country) }
  let!(:employee_designation) { create(:employee_designation, employee: employee, ctc: 1_200_000) }
  let(:from_date) { Date.new(2024, 4, 16) }
  let(:to_date) { Date.new(2024, 4, 30) }
  let(:lop_days) { 2 }
  let!(:pay_component) do
    PayComponent.create!(
      country: country,
      name: "Base Pay",
      calculation_type: "fixed",
      value: 4_000
    )
  end
  let!(:percentage_component) do
    PayComponent.create!(
      country: country,
      name: "Housing",
      calculation_type: "percentage",
      value: 10
    )
  end
  let!(:percentage_deduction) do
    PayDeduction.create!(
      country: country,
      name: "Tax",
      calculation_type: "percentage",
      value: 1
    )
  end
  let!(:fixed_deduction) do
    PayDeduction.create!(
      country: country,
      name: "Insurance",
      calculation_type: "fixed",
      value: 500
    )
  end

  describe "#generate_breakup" do
    it "prorates components and percentage deductions while leaving fixed deductions unchanged" do
      result = service.generate_breakup
      payable_multiplier = 13.0 / 30

      expect(result[:monthly_ctc_pay]).to eq(100_000)
      expect(result[:payable_total_amount]).to be_within(0.001).of(100_000 * payable_multiplier)
      expect(result[:net_amount]).to be_within(0.001).of(
        100_000 * payable_multiplier - 1_000 * payable_multiplier - 500
      )
      expect(result[:pay_components]).to eq(
        "Base Pay" => {
          amount: 4_000 * payable_multiplier,
          line_item_id: pay_component.id,
          line_item_type: "PayComponent"
        },
        "Housing" => {
          amount: 10_000 * payable_multiplier,
          line_item_id: percentage_component.id,
          line_item_type: "PayComponent"
        }
      )
      expect(result[:pay_deductions]).to eq(
        "Tax" => {
          amount: 1_000 * payable_multiplier,
          line_item_id: percentage_deduction.id,
          line_item_type: "PayDeduction"
        },
        "Insurance" => {
          amount: 500,
          line_item_id: fixed_deduction.id,
          line_item_type: "PayDeduction"
        }
      )
    end

    it "uses the requested interval when calculating payable days" do
      result = described_class.new(
        employee_id: employee.id,
        from_date: Date.new(2024, 4, 10),
        to_date: Date.new(2024, 4, 20),
        lop_days: 1
      ).generate_breakup

      expect(result[:payable_total_amount]).to be_within(0.001).of(100_000 * (10.0 / 30))
    end

    it "raises an error when the end date is before the start date" do
      invalid_period = described_class.new(
        employee_id: employee.id,
        from_date: Date.new(2024, 4, 20),
        to_date: Date.new(2024, 4, 10),
        lop_days: 0
      )

      expect { invalid_period.generate_breakup }.to raise_error(
        EmployeePayslip::PayslipError,
        "End date must be before start date"
      )
    end

    it "raises an error when there are no payable days" do
      no_payable_days = described_class.new(
        employee_id: employee.id,
        from_date: Date.new(2024, 4, 16),
        to_date: Date.new(2024, 4, 30),
        lop_days: 15
      )

      expect do
        no_payable_days.generate_breakup
      end.to raise_error(
        EmployeePayslip::PayslipError,
        "Cannot generate payslip breakup for 0 or less days"
      )
    end

    it "raises an error when deductions result in a negative net amount" do
      PayDeduction.create!(
        country: country,
        name: "Excessive",
        calculation_type: "fixed",
        value: 110_000
      )
      full_month = described_class.new(
        employee_id: employee.id,
        from_date: Date.new(2024, 4, 1),
        to_date: Date.new(2024, 4, 30),
        lop_days: 0
      )

      expect do
        full_month.generate_breakup
      end.to raise_error(
        EmployeePayslip::PayslipError,
        "Cannot generate payslip with negative net amount"
      )
    end

    it "raises a custom error when pay components or deductions are not configured" do
      allow(service).to receive(:pay_deductions).and_return([])

      expect { service.generate_breakup }.to raise_error(
        EmployeePayslip::PayslipError,
        "Cannot generate payslip without pay components or deductions"
      )
    end
  end
end
