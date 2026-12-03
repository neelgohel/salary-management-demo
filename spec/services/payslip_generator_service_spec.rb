require "rails_helper"

RSpec.describe EmployeePayslip::PayslipGeneratorService do
  let(:country) { create(:country) }
  let(:employee) { create(:employee, country: country) }
  let!(:employee_designation) { create(:employee_designation, employee: employee, ctc: 1_200_000) }
  let!(:pay_component) do
    PayComponent.create!(
      country: country,
      name: "Base Pay",
      calculation_type: "fixed",
      value: 4_000
    )
  end
  let!(:pay_deduction) do
    PayDeduction.create!(
      country: country,
      name: "Insurance",
      calculation_type: "fixed",
      value: 500
    )
  end
  let(:service) do
    described_class.new(
      employee_id: employee.id,
      from_date: Date.new(2024, 4, 1),
      to_date: Date.new(2024, 4, 30),
      lop_days: 0
    )
  end

  describe "#generate" do
    it "persists a payslip with its pay component and deduction line items" do
      expect { service.generate }.to change(Payslip, :count).by(1)

      payslip = employee.payslips.last
      expect(payslip.from_date).to eq(Date.new(2024, 4, 1))
      expect(payslip.to_date).to eq(Date.new(2024, 4, 30))
      expect(payslip.payslip_line_items.pluck(:line_item_type)).to contain_exactly("PayComponent", "PayDeduction")
      expect(payslip.payslip_line_items.find_by!(line_item: pay_component).amount).to eq(4_000)
      expect(payslip.payslip_line_items.find_by!(line_item: pay_deduction).amount).to eq(500)
    end
  end
end
