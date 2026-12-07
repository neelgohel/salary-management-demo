# Employee Create API

## Requirements

- Add authenticated `POST /api/v1/employees`.
- Accept `employee_code`, `first_name`, `last_name`, `personal_email`, `country_id`, `date_of_joining`, `date_of_exit`, `status`, and `mobile`.
- Accept an optional array of `employee_designations` objects containing `designation_id`, `ctc`, `from_date`, `to_date`, and `is_current`.
- Also accept and require `email` for the Employee model's unique Devise login address.
- Return the created employee with `201 Created`, and validation errors with the API's standard unprocessable response.

## Implementation

1. Add the create action and strong parameters to `Api::V1::EmployeesController`; the existing employee resource already provides the create route and authentication.
2. Enable nested designation attributes on Employee so the parent and nested records validate and persist atomically.
3. Generate an unexposed random Devise password because the endpoint does not accept a password.
4. Add the employee-created I18n message and request specs for successful creation, all accepted values, optional/multiple designations, validation rollback, and authentication.

## Coverage and validation

- `bundle exec rspec` — 140 examples, 0 failures.
- SimpleCov — 387/387 lines covered (100%). The repository's existing SimpleCov configuration measures `app/**/*.rb`.
- `git diff --check` — clean.
