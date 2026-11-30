FactoryBot.define do
  factory :employee do
    department
    country
    current_designation { association(:designation) }
    sequence(:email) { |n| "employee#{n}@example.com" }
    password { "password" }
    first_name { "Alex" }
    last_name { "Morgan" }
    sequence(:personal_email) { |n| "person#{n}@example.com" }
    sequence(:employee_code) { |n| "EMP-#{n.to_s.rjust(3, '0')}" }
    date_of_joining { Date.new(2024, 1, 15) }
    status { 0 }
    sequence(:mobile) { |n| 1_555_000_0000 + n }
  end
end
