# Requirements

**Status:** Draft baseline inferred from the current API and models. Product, HR/payroll, security, and compliance owners must approve the open decisions before this becomes a production specification.

## Purpose and scope

The system manages employee identity/profile data, employment designation history, and payroll-period payslips. It exposes these capabilities through a versioned JSON API. It is not yet a jurisdiction-specific payroll/compliance product.

## Actors

- **Employee:** signs in and may access only their own permitted data.
- **HR administrator:** manages employee records and designation history.
- **Payroll administrator:** configures pay rules and generates/reviews/approves payroll.
- **Operations administrator:** provisions access and operates the service without unnecessary access to salary data.

These are target roles. The current application authenticates employees but does not implement role-based or tenant-level authorization.

## Functional requirements

### Identity and access

- The system shall authenticate users and support sign-out with token revocation.
- The system shall support employee invitation and password recovery through verified email channels.
- The system shall authorize every operation based on role and organization, not merely whether a JWT is valid.
- Employees shall not be able to enumerate, read, or modify other employees' personal or payroll data.
- Administrative access shall be provisioned, reviewed, and revoked through a documented process.
- Authentication, invitation, and password recovery shall have documented token lifetime and abuse-protection policies.

### Employee management

- Authorized HR users shall create an employee with login email, employee code, name, personal email, country, joining date, optional exit date, status, and mobile number.
- Employee code, login email, personal email, and mobile number shall meet agreed uniqueness and normalization rules.
- An exit date shall not be earlier than the joining date.
- Employee creation may include zero or more initial designations and shall not leave partial employee/designation records if validation fails.
- Authorized users shall list, search, filter, and view employees with bounded pagination.
- Employee data shall be returned only to authorized callers and only at the minimum necessary level.

### Designation and compensation history

- An employee may have dated designation/compensation records associated with a designation.
- Each record shall contain a designation, CTC, start date, optional end date, and current-status flag.
- The system shall reject invalid date ordering, dates outside the employee's employment period, and overlapping employment/designation periods according to approved rules.
- Authorized HR users shall create, update, list, and delete designation history subject to payroll-record retention and audit policies.
- The system shall preserve a history of changes to compensation and the actor/time/reason for each change.

### Payroll and payslips

- Authorized payroll users shall generate a payslip for an employee and approved pay period, including dates and leave-without-pay days.
- The system shall reject invalid periods, future periods where prohibited, negative leave days, and duplicate payroll periods.
- Generation shall use the employee's applicable compensation history and the pay components/deductions applicable to the employee's jurisdiction and period.
- Each payslip shall preserve an auditable snapshot of the calculation inputs, rule versions, component/deduction amounts, and final totals used when it was issued.
- Payslips shall be reviewed and approved before becoming final. Final payslips shall not be silently overwritten; corrections shall create an auditable reversal or replacement.
- Payroll calculations shall use decimal-safe arithmetic and an explicitly approved rounding policy.
- Employees and administrators shall see only payslips their role and organization are authorized to access.

Current code implements simplified generation from country-level components and deductions. Tax, statutory compliance, approval, finalization, and immutable snapshots are not yet specified or implemented.

### Lookup and API behavior

- Authorized users shall maintain country, department, designation, pay-component, and deduction data through controlled administration workflows.
- The API shall use `/api/v1`, return consistent JSON success/error structures, and use appropriate HTTP status codes.
- List endpoints shall return a documented page size and pagination metadata.
- The published API contract shall include request/response schemas, authentication, authorization, error cases, and deprecation/versioning policy.
- Generated routes without controller actions shall be removed or implemented so the public API surface is intentional.

## Non-functional requirements

- **Confidentiality:** protect PII and payroll data in transit, at rest, in logs, backups, and monitoring systems.
- **Integrity:** enforce payroll and employment invariants in both application logic and the database, including concurrent requests.
- **Availability and recovery:** define availability target, RPO/RTO, backup schedule, restore procedures, and incident ownership.
- **Performance:** define workload assumptions and measurable latency/throughput targets before selecting capacity. See [performance considerations](performance.md).
- **Auditability:** record security-sensitive access and all payroll/compensation changes in tamper-resistant, access-controlled audit records.
- **Maintainability:** run tests, static analysis, dependency checks, and lint in required CI status checks.
- **Privacy and retention:** define lawful purpose, notices, data residency, retention, deletion/anonymization, and access-review policies for each jurisdiction.

## Decisions required before production

1. Which legal entities, countries/states, currencies, and payroll calendars are supported?
2. Which tax, statutory deduction, benefit, leave, proration, and rounding rules apply? Who signs off and maintains them?
3. What is the approved role/permission matrix and tenant boundary?
4. What employee/payroll data may each role read, export, change, approve, or delete?
5. What are the payroll approval, lock, correction, and retention policies?
6. What are the data residency, privacy notice, retention, and deletion requirements?
7. What are the expected peak employees, concurrent users, payroll batch size, latency targets, RPO, and RTO?
8. Which hosting, database, email, secret-management, monitoring, and support providers are approved?

## Current gaps

- Role-based and tenant-scoped authorization is not implemented.
- Monetary values use floating-point columns/calculation.
- Payroll rules and approval/audit lifecycle are incomplete.
- Production email, deployment, TLS, backups, monitoring, and real CORS/host settings are not configured.
- The production-readiness findings and release gates are tracked in [production-readiness.md](production-readiness.md).
