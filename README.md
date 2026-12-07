# Salary Management Demo

A Rails API for employee records, designation history, and generated payslips. This repository is a proof of concept, not a production payroll system. See the [production readiness assessment](docs/production-readiness.md) before deploying or entering real employee or payroll data.

## Features

- JWT-authenticated API endpoints for employee sign-in and sign-out.
- Employee listing, search, details, and creation with optional nested designation history.
- Nested employee designation history management.
- Payslip generation and line-item listing.
- Country, department, and designation lookup resources.
- PostgreSQL persistence, with Solid Queue, Solid Cache, and Solid Cable configured for production.

## Requirements

- Ruby version in [`.ruby-version`](.ruby-version)
- PostgreSQL and a local database role that can create databases
- Bundler

## Local setup

```sh
bundle install
bin/rails db:prepare
bin/dev
```

Alternatively, `bin/setup` installs dependencies, prepares the database, and starts the development processes. Use `bin/setup --skip-server` to prepare without starting them.

To load the sample records:

```sh
bin/rails db:seed
```

**Development only:** the current seed file creates a predictable demo employee with a hard-coded password. Do not run these seeds in a shared or production environment. Replace this bootstrap flow with a secure, one-time administrator provisioning process before deployment.

The development mailer uses Letter Opener. Invitation and password-reset emails are not configured for production; configure a real mail provider and public HTTPS host before sending them outside development.

## API overview

API routes are under `/api/v1`. Sign-in returns a JWT in the `Authorization` response header; send that token as a `Bearer` token on authenticated requests.

| Resource | Current endpoint group |
|---|---|
| Authentication | `/api/v1/employees/sign_in`, `/api/v1/employees/sign_out` |
| Employees | `/api/v1/employees` and `/api/v1/employees/:id` |
| Employee designations | `/api/v1/employees/:employee_id/employee_designations` |
| Payslips | `/api/v1/employees/:employee_id/payslips` |
| Payslip line items | `/api/v1/employees/:employee_id/payslips/:payslip_id/payslip_line_items` |
| Lookups | `/api/v1/countries`, `/api/v1/departments`, `/api/v1/designations` |

Requests that create or update records use the resource name as the JSON root (for example, `{ "payslip": { "from_date": "2026-01-01", "to_date": "2026-01-31", "lop_days": 0 } }`). Responses use `message` and `data`; paginated lists also include `meta`.

The route file currently generates some resource routes without matching controller actions. Treat the [route configuration](config/routes.rb) and implemented controllers as the source of truth until that API surface is reconciled and documented. No OpenAPI schema is currently published.

## Development and validation

```sh
bundle exec rspec
bin/rubocop
bin/brakeman --no-pager
bin/bundler-audit check
```

The full RSpec suite currently reports 150 examples with no example failures, but exits nonzero because line coverage is 99.76% against a 100% threshold. RuboCop and the dependency audit also have findings; see the [production readiness assessment](docs/production-readiness.md). GitHub Actions currently does not run RSpec.

## Documentation

- [Requirements](docs/requirements.md)
- [Planning and design notes](docs/design-notes.md)
- [Architecture diagrams](docs/architecture.md)
- [Performance considerations](docs/performance.md)
- [Production readiness assessment and release checklist](docs/production-readiness.md)

## Deployment

The repository includes a Dockerfile and Kamal configuration, but the values in [`config/deploy.yml`](config/deploy.yml) are examples/placeholders. Do not deploy them as-is. Configure the target host, registry, database, HTTPS, CORS origins, secrets, email, backups, monitoring, and access controls first.
