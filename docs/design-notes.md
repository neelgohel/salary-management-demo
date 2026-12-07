# Planning and Design Notes

**Status:** Proposed implementation direction for the current Rails API. This is a design/engineering plan, not an approved payroll policy.

## Current shape

- Rails API-only application with versioned `/api/v1` routes.
- Devise authenticates employee accounts; `devise-jwt` issues/revokes bearer tokens and `JwtDenylist` stores revoked token IDs.
- Controllers use Active Record models and serializers to return JSON.
- Employee designation history is nested under employees; payslip generation is also employee-scoped.
- Payslip calculation is delegated to `EmployeePayslip::PayslipGeneratorService` and `PayslipBreakupService`.
- PostgreSQL stores primary records. Solid Cache, Solid Queue, and Solid Cable use separate configured production databases.
- The current deployment template runs Solid Queue inside Puma for a single-server setup.

See the [architecture diagrams](architecture.md) for request/data flows.

## Proposed implementation plan

### Phase 0 — Product and security decisions

1. Approve actor roles, tenant boundaries, endpoint permissions, payroll jurisdictions, currencies, rounding, leave/proration, approval, audit, and retention rules.
2. Define capacity, latency, availability, RPO/RTO, data residency, and production support requirements.
3. Name product/payroll/security/operations owners who can approve acceptance criteria.

**Exit:** signed-off [requirements](requirements.md), permission matrix, and representative payroll calculations.

### Phase 1 — Correctness and access boundaries

1. Add policy-based authorization and organization scoping across every controller/query; test both permitted and denied cross-employee/tenant access.
2. Review nested serializers and return only fields needed by each actor.
3. Migrate compensation, pay component/deduction, and line-item amounts from floating point to fixed-precision decimal columns. Define conversion/backfill and rounding behavior before migration.
4. Add database constraints/indexes for uniqueness and invariants; guard payroll creation against concurrent duplicate requests and add idempotency support.
5. Implement payroll calculation snapshots, approved rule versions, audit history, and finalization/correction behavior.
6. Remove demo credentials from operational paths; create a secure one-time first-admin provisioning flow.
7. Upgrade dependencies with known critical advisories and reconcile generated routes with implemented controller actions.

**Exit:** finance-approved calculations, migration/rollback rehearsal, authorization tests, concurrency tests, and no unaccepted critical dependency advisories.

### Phase 2 — Production operations

1. Configure target hosting, public DNS/host allowlist, HTTPS, CORS, PostgreSQL, auxiliary databases, deployment secrets, and real email delivery.
2. Separate or explicitly capacity-plan web and worker processes; define retries, failed-job handling, and safe deploy/shutdown behavior.
3. Add encrypted backups, restore drills, monitoring, alerting, error tracking, audit-log retention, and on-call/runbooks.
4. Establish representative staging, migration and rollback workflow, load testing, and required CI gates.

**Exit:** production-like staging passes end-to-end flows and recovery/security drills.

### Phase 3 — Launch readiness

1. Reconcile sample payroll calculations for every supported jurisdiction and edge case.
2. Review data-handling notices, legal requirements, access reviews, and retention/deletion policies.
3. Run security, dependency, performance, and operational acceptance checks.
4. Obtain documented launch approval from product, payroll, security, and operations.

**Exit:** every item in the [production readiness release checklist](production-readiness.md#release-acceptance-checklist) is complete or has an explicitly approved, time-limited exception.

## Design principles

- **Authorize at the query boundary:** scope records to the caller's organization and policy before loading or mutating them.
- **Treat payroll as a ledger:** use decimal amounts, immutable calculation snapshots, explicit rule versions, audit trails, and reversible corrections.
- **Make generation retry-safe:** a repeated request with the same idempotency key and payroll period must not create duplicate financial records.
- **Validate twice:** keep helpful model errors, but use database constraints for concurrency-sensitive invariants.
- **Keep API contracts explicit:** permit only intended attributes; version response schemas and avoid returning full nested employee records by default.
- **Fail closed in production:** required credentials and external service configuration should be validated during boot/deploy, not silently replaced with insecure defaults.
- **Keep sensitive data out of telemetry:** audit access separately from request logs and redact PII/payroll data.

## Key design decisions still open

- Tenant representation and whether this instance serves one or multiple legal employers.
- Whether a designation is the authority for compensation or compensation should be a separate effective-dated record.
- Currency precision and conversion rules; storage should use decimal and record the currency per amount.
- Whether payroll periods must be complete calendar months or can be partial.
- Calendar-day versus workday proration, treatment of holidays, leave, partial days, exits/joins, and negative net amounts.
- How pay components/deductions are versioned so historical recalculation reproduces the original payslip.
- Whether to process invitations synchronously or through a durable email job/outbox.
- Whether Solid Queue should run in Puma or on separate workers in the chosen hosting topology.

## Current implementation notes

- `Employee` currently declares nested designation attributes twice; remove the duplicate while working on that model.
- `Payslip` prevents a duplicate month with a model validation only; add a concurrency-safe database invariant.
- `EmployeeDesignation` overlap checks query existing rows during validation; batch nested writes may issue multiple checks.
- `EmployeesController#create` persists an employee, then sends an invitation; define retry/compensation behavior if email delivery fails.
- `resources :employee_designations` and lookup resources generate routes beyond the actions currently implemented. Restrict routes or implement/document the missing actions.
- Development seeds include a predictable administrator account. Do not run them outside isolated local development.
