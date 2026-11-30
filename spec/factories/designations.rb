FactoryBot.define do
  factory :designation do
    sequence(:title) { |n| "Designation #{n}" }
  end
end
