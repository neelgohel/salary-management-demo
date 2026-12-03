FactoryBot.define do
  factory :employee_designation do
    association :employee
    association :designation
    from_date { Date.new(2024, 1, 15) }
    to_date { Date.new(2024, 12, 31) }
    is_current { true }
    ctc { 12_00_000 }
  end
end
