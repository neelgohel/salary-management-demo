# Employee Data Generation Rake Task

## Requirements

- Generate 10,000 employees per task invocation.
- Include at least five departments, five countries, and 50 designations.
- Ensure each employee's current designation belongs to that employee's department.
- Use `find_or_create_by` for repeat-safe record creation.

## Implementation

Add `employees:generate_sample` in `lib/tasks/generate_sample_employees.rake`. Create five departments and five countries, then create ten unique, department-specific designations for each department. Generate 10,000 employees with unique employee codes, email addresses, personal email addresses, and mobile numbers. A random batch identifier keeps generated employee identifiers unique across invocations, and each employee is assigned a designation from their own department.

Run the task with:

```sh
bin/rails employees:generate_sample
```

## Verification

Add an RSpec task integration test that checks the generated record count, department and country coverage, designation coverage, and department/designation consistency.
