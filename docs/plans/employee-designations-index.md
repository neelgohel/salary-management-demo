# Employee Designations Index and DELETE Route Removal

## Requirements

- Add `GET /api/v1/employees/:employee_id/employee_designations` with an index action only.
- Return the selected employee's full designation history, ordered by ID and paginated 10 records per page with standard pagination metadata.
- Remove REST `destroy` routes for employees, designations, countries, and departments.
- Preserve Devise's `DELETE /api/v1/employees/sign_out` route.

## Implementation and coverage

1. Nest `employee_designations` under employees with only the index action and exclude `destroy` from the existing REST resources.
2. Add an authenticated `Api::V1::EmployeeDesignationsController#index`, scoped to the requested employee.
3. Add request specs for scoped results, pagination metadata, and unknown employees.
4. Add routing specs for the nested index, absence of the REST destroy routes, and continued availability of Devise sign-out.

## Validation

- `bundle exec rspec spec/requests/api/v1/employee_designations_spec.rb spec/routing/api_routes_spec.rb` — 6 examples, 0 failures.
- `bundle exec rspec` — 96 examples, 0 failures.
- `git diff --check` — clean.
