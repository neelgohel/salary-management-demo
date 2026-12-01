FactoryBot.define do
  factory :designation do
    department
    sequence(:title) { |n| "Designation #{n}" }
  end
end
