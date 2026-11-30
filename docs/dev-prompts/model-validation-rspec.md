# Model Validation and RSpec Conversation

## User prompt

> Act as a senior qa developer, Write all RSpec possible testcases for following models
>
> Department:
> - name should be present and unique
>
> Country:
> - name should be present and unique
>
> Designation:
> - title should be present and unique
>
> Employee:
> - email, first_name, last_name, personal_email, employee_code, date_of_joining, status, mobile should be present
> - email should be unique and valid format
> - personal_email should be unique and valid format
> - mobile should be unique
>
> Save the plan to docs/plans

## Scope clarification

**Assistant:** The four models currently have no validations, so specs for the requested rules will fail until validations are added. Should the work cover specs only, or include the missing model validations as well?

**User:** Specs and required validations.

## Assistant reply

> Implemented the requested validations and replaced the pending specs. Added Department, Country, and Designation presence/uniqueness rules; Employee required fields, personal-email format/uniqueness, and mobile uniqueness. Devise continues to validate employee email presence, format, and uniqueness.
>
> Coverage is in `spec/models/department_spec.rb`, `spec/models/country_spec.rb`, `spec/models/designation_spec.rb`, and `spec/models/employee_spec.rb`. The plan is saved at `docs/plans/model-validation-specs.md`.
>
> **Verification:** 16 targeted examples passed; RuboCop and whitespace checks passed. Created the missing PostgreSQL test database to run the specs. Existing unrelated worktree changes were preserved.

## Follow-up prompt

> Also save this prompt and reply chat as an md file to docs/dev-prompts

## Follow-up reply

> Saved this conversation in `docs/dev-prompts/model-validation-rspec.md`.
