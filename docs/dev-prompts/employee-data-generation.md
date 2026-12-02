# Employee Data Generation Conversation

## User prompt

> Act as a senior rails developer, Add following:
>
> Create a rake task to generate 10000 employee records with following:
> - Atleast 5 different department
> - Atleast 5 different countries
> - Atleast 50 different designations
> - current_designation should be part of the department of employee
>
> Use find_or_create_by to avoid errors.
>
> Save the plan to docs/plans
> Also save this prompt and reply chat as an md file to docs/dev-prompts

## Clarification

> The user chose to add 10,000 employees per task invocation.

## Assistant reply

> Added the `employees:generate_sample` rake task. Each invocation generates 10,000 employees, five departments, five countries, and 50 department-specific designations, using `find_or_create_by` and unique per-run employee identifiers. Employees are assigned only designations from their own department.
>
> Added an integration spec for the generated counts and department/designation association. The focused spec passed with 0 failures, and RuboCop reported no offenses for the changed Ruby files.
>
> Saved the plan at `docs/plans/employee-data-generation.md` and this prompt/reply record at `docs/dev-prompts/employee-data-generation.md`.
