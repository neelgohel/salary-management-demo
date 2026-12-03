FactoryBot.define do
  factory :payslip do
    association :employee
    from_date { Date.new(2024, 1, 1) }
    to_date { Date.new(2024, 1, 31) }
    lop_days { 0 }
  end
end
