# Payslip Validations and Associations

## Requirements

- Require `employee_id`, `from_date`, `to_date`, and `lop_days` on Payslip; enforce matching month/year, nonnegative LOP days, an ordered date range, and one payslip per employee per `from_date` month.
- Require PayslipLineItem `amount`, restrict its polymorphic type to PayComponent or PayDeduction, and reject duplicate `payslip_id`/`line_item_type`/`line_item_id` combinations.
- Complete associations among Employee, Payslip, PayslipLineItem, PayComponent, and PayDeduction.
- Reach 100% SimpleCov line coverage for the whole app.

## Decisions

- Do not validate Payslip `id`: Rails assigns primary keys after insertion, and a literal presence validation would prevent normal creation of new payslips.
- Keep uniqueness behavior as Rails model validations, consistent with the requested model validations.
- Employee already has many payslips; retain that relation and add the payslip line-item relations.

## Implementation and coverage

1. Add Payslip date, LOP, and employee/month validations and add the PayslipLineItem amount, type, and composite uniqueness validations.
2. Add Payslip's `has_many :payslip_line_items` relation and polymorphic `has_many` relations on PayComponent and PayDeduction.
3. Replace pending model specs with validation and association examples; update the breakup-service specs to assert the line-item identifiers and types it now returns.
4. Update the employee-designation endpoint to use the established ascending ID order and 10-record pagination; replace specs for the renamed payslip services and cover the generator flow.
5. Run the focused specs and full RSpec suite.

## Validation results

- `bundle exec rspec spec/requests/api/v1/employee_designations_spec.rb spec/services/payslip_breakup_service_spec.rb spec/services/payslip_generator_service_spec.rb` — 9 examples, 0 failures.
- Full `bundle exec rspec` — 115 examples, 0 failures; SimpleCov reports 332/332 application lines (100%).
