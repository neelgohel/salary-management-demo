require "securerandom"

namespace :payment_structure do
  desc "Creating Pay components and deductions"
  task generate: :environment do
    india = Country.find_or_create_by(name: 'India', currency: '₹')
    usa = Country.find_or_create_by(name: 'United States', currency: '$')

    puts "=========Creating PayComponents========="
    fixed_pay_component_type = PayComponent::CALCULATION_TYPES[:fixed]
    percentage_pay_component_type = PayComponent::CALCULATION_TYPES[:percentage]
    basic_component = PayComponent.find_or_create_by(
      name: "Basic Salary",
      calculation_type: percentage_pay_component_type,
      value: 50,
      country: india
    )
    hra = PayComponent.find_or_create_by(
      name: "House Rent Allownance",
      calculation_type: percentage_pay_component_type,
      value: 40,
      country: india
    )
    spa = PayComponent.find_or_create_by(
      name: "Special Allownance",
      calculation_type: percentage_pay_component_type,
      value: 10,
      country: india
    )
    basic_component = PayComponent.find_or_create_by(
      name: "Basic Salary",
      calculation_type: percentage_pay_component_type,
      value: 50,
      country: usa
    )
    spa = PayComponent.find_or_create_by(
      name: "Special Allownance",
      calculation_type: percentage_pay_component_type,
      value: 50,
      country: usa
    )
    puts "=========Created Paycomponents========="

    puts "=========Creating PayDeductions========="
    fixed_pay_component_type = PayDeduction::CALCULATION_TYPES[:fixed]
    percentage_pay_component_type = PayDeduction::CALCULATION_TYPES[:percentage]
    epf = PayDeduction.find_or_create_by(
      name: "Provident fund",
      calculation_type: percentage_pay_component_type,
      value: 10,
      country: india
    )
    tds = PayDeduction.find_or_create_by(
      name: "Income Tax",
      calculation_type: percentage_pay_component_type,
      value: 15,
      country: india
    )
    profession_tax = PayDeduction.find_or_create_by(
      name: "Professional Tax",
      calculation_type: fixed_pay_component_type,
      value: 200,
      country: india
    )

    fit = PayDeduction.find_or_create_by(
      name: "Federal Income Tax",
      calculation_type: percentage_pay_component_type,
      value: 25,
      country: usa
    )

    sst = PayDeduction.find_or_create_by(
      name: "Social Security Tax",
      calculation_type: percentage_pay_component_type,
      value: 25,
      country: usa
    )

    mt = PayDeduction.find_or_create_by(
      name: "Medicare Tax",
      calculation_type: percentage_pay_component_type,
      value: 1.45,
      country: usa
    )
    puts "=========Created PayDeductions========="
  end
end
