require 'rails_helper'

RSpec.describe PayslipBreakupService do
  subject(:service) do
    described_class.new(employee_id: employee_id, start_day: start_day, month: month, year: year, lop_days: lop_days)
  end

  let(:employee_id) { 1 }
  let(:start_day) { 16 }
  let(:month) { 4 }
  let(:year) { 2024 }
  let(:lop_days) { 2 }
  let(:employee) { instance_double(Employee, country: country, employee_designations: employee_designations) }
  let(:country) { instance_double(Country, pay_components: [ pay_component ], pay_deductions: [ pay_deduction ]) }
  let(:employee_designations) { double(find_by: employee_designation) }
  let(:employee_designation) { instance_double(EmployeeDesignation, ctc: 120_000) }
  let(:pay_component) { instance_double(PayComponent, name: 'Base Pay', calculate_amount: 4_000) }
  let(:pay_deduction) { instance_double(PayDeduction, name: 'Tax', calculate_amount: 1_000) }

  before do
    allow(Employee).to receive(:find).with(employee_id).and_return(employee)
    expect(employee_designations).to receive(:find_by).with(is_current: true).and_return(employee_designation)
  end

  describe '#run' do
    it 'calculates pro-rated pay components, deductions, and net pay' do
      result = service.run
      payable_multiplier = 13.0 / 30

      expect(result[:monthly_ctc_pay]).to eq(10_000)
      expect(result[:payable_total_amount]).to be_within(0.001).of(10_000 * payable_multiplier)
      expect(result[:net_amount]).to be_within(0.001).of(9_000 * payable_multiplier)
      expect(result[:pay_components]).to eq(
        'Base Pay' => 4_000 * payable_multiplier,
        'Total Amount' => 4_000 * payable_multiplier
      )
      expect(result[:pay_deductions]).to eq(
        'Tax' => 1_000 * payable_multiplier,
        'Total Deductions' => 1_000 * payable_multiplier
      )
    end

    it 'raises an error when there are no payable days' do
      service = described_class.new(employee_id: employee_id, month: 3, year: 2024, lop_days: 31)

      expect { service.run }.to raise_error(RuntimeError, 'Cannot generate payslip breakup for 0 or less days')
    end
  end
end
