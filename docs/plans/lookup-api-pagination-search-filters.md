# Lookup API Pagination, Search, and Filters

## Requirements

- Add pagination and pagination metadata to `GET /api/v1/countries`, `GET /api/v1/departments`, and `GET /api/v1/designations`.
- Use a stable ascending ID order and a fixed page size of 10, matching the existing employee index behavior.
- Search Country and Department by `name`, and Designation by `title`, using case-insensitive partial matching.
- Filter Designation by exact `department_id`.
- Preserve the existing create/update actions and response shape.

## Implementation and coverage

1. Add a scoped index relation in each controller with escaped `ILIKE` search.
2. Apply `order(:id).page(params[:page]).per(10)` and return `current_page`, `total_pages`, `total_count`, and `per_page` metadata.
3. Add request specs for search, the designation department filter, pagination, and response metadata while retaining existing CRUD coverage.
4. Save the original prompt, requirement clarification, and implementation summary in `docs/dev-prompts/lookup-api-pagination-search-filters.md`.

## Decisions

- Countries and Departments have no meaningful independent filters in the current schema, so their index endpoints support search only.
- Designation `department_id` is an exact filter.
- Although a `per_page` query parameter may be present, the endpoint page size remains fixed at 10 to match the employee controller.

## Validation

```sh
bundle exec rspec spec/requests/api/v1/countries_spec.rb spec/requests/api/v1/departments_spec.rb spec/requests/api/v1/designations_spec.rb
```

Result: 27 examples, 0 failures.
