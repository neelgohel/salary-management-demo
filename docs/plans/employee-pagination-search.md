# Employee Pagination, Search, and Filters

## Requirements

- Add Kaminari and paginate `GET /api/v1/employees`.
- Search `first_name`, `last_name`, and `email` with a case-insensitive partial match.
- Filter by exact `department_id`, `country_id`, and `current_designation_id`.
- Accept `page` and `per_page`, defaulting to 20 records per page.
- Keep the existing `{ message, data }` response and add `meta` with `current_page`, `total_pages`, `total_count`, and `per_page`.

## Implementation and coverage

1. Add Kaminari to the Gemfile and lockfile.
2. Apply filters, escaped `ILIKE` search, and deterministic ID ordering before paginating the employee relation.
3. Extend the success response helper to include optional metadata while preserving existing responses for other endpoints.
4. Add request specs for case-insensitive search across each supported field, combining search and filters, filtering by all three association IDs, and pagination metadata.
5. Correct the existing `full_name` serializer block to read attributes from its serialized employee object; this was required for employee responses to serialize successfully.

## Validation

- `bundle exec rspec`
