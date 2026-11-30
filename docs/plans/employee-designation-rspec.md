# EmployeeDesignation RSpec Plan

## Requirements

- Require `from_date`.
- Enforce uniqueness for the combination of `employee_id`, `designation_id`, `from_date`, and `to_date`.

## Implementation and coverage

1. Add model validations for the required date and the composite uniqueness rule.
2. Replace the pending model spec with examples covering missing and present `from_date`, duplicate combinations (including a nil `to_date`), and valid records that differ in each component of the combination.
3. Run the focused EmployeeDesignation model spec and inspect the resulting diff.

## Scope

Keep changes limited to `EmployeeDesignation` and its model spec. Preserve the existing migration and its unique index.
