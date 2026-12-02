FactoryBot.define do
  factory :country do
    sequence(:name) { |n| "Country #{n}" }
    currency { "USD" }
  end
end
