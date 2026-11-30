# Model Validation and RSpec Plan

## Problem and approach

The four model spec files were pending, and the models lacked the requested validations (apart from Devise's built-in employee email behavior). Add validations for the stated rules and cover them with focused RSpec model examples. Preserve existing Devise behavior and avoid unrelated schema, association, or API changes.

## Scope and test coverage

- Department: require `name`; reject duplicate `name`.
- Country: require `name`; reject duplicate `name`.
- Designation: require `title`; reject duplicate `title`.
- Employee: require `email`, `first_name`, `last_name`, `personal_email`, `employee_code`, `date_of_joining`, `status`, and `mobile`.
- Employee email and personal email: reject duplicates and malformed addresses; accept valid addresses.
- Employee mobile: reject duplicate values.
- Check each employee required field independently.
- Use the existing RSpec setup without adding dependencies or unrelated model behavior.

## Implementation and verification

1. Add the requested validations to the four models.
2. Replace the pending model specs with focused validation examples.
3. Run the four targeted model specs and review the diff.
