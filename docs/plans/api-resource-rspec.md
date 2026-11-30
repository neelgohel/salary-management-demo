# API Resource RSpec Plan

## Requirements

Cover the `Api::V1::DepartmentsController`, `Api::V1::CountriesController`, and `Api::V1::DesignationsController` request behavior:

- Index returns all records.
- Create returns the new record for valid input.
- Create rejects blank and duplicate names/titles.
- Update returns the updated record for valid input.
- Update rejects blank and duplicate names/titles without changing the record.
- Assert appropriate HTTP statuses and error messages.

## Implementation and verification

1. Follow the existing JSON response helpers and model validations.
2. Store create/update success messages in `config/locales/en.yml` and use their I18n keys in the controllers.
3. Add request specs for each REST resource and all requested valid/invalid cases, including assertions for the localized response messages.
4. Implement the minimal `index`, `create`, and `update` actions needed for the request specs; use 200 for index/update, 201 for create, and 422 for validation errors.
5. Run all three focused request spec files and review the diff.
