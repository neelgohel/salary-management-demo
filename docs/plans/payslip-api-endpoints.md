# Payslip API Endpoints

## Requirements

- Add an index endpoint at `GET /api/v1/employees/:employee_id/payslips`.
- Add an index endpoint at `GET /api/v1/employees/:employee_id/payslips/:payslip_id/payslip_line_items`.
- Paginate payslips at 10 records per page and return the standard API pagination metadata.
- Do not paginate payslip line items.
- Add serializers and ensure 100% SimpleCov line coverage across `app/**/*.rb`.

## Implementation

1. Add nested index-only routes in [routes.rb](../../config/routes.rb).
2. Add authenticated payslip and payslip-line-item controllers scoped to the requested employee and payslip.
3. Add serializers for the payslip and line-item attributes.
4. Add request, routing, and serializer specs; cover the payslip amount calculation branches so all existing application lines are covered.
5. Configure SimpleCov to fail unless application line coverage reaches 100%.

## Validation

- `bundle exec rspec` — 127 examples, 0 failures; 350/350 application lines covered (100%).
- `bundle exec rubocop` on the changed Ruby files — 11 files inspected, no offenses detected.
- `git diff --check` — clean.
