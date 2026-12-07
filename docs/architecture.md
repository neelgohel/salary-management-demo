# Architecture

These diagrams describe the current logical application. Deployment addresses, email delivery, access control, and production security are not fully configured. The diagrams do not imply that missing authorization policies are present.

## Request and runtime flow

```mermaid
flowchart LR
  Client["Web or API client"]
  Cors["Rack CORS middleware"]
  Edge["TLS ingress / proxy<br/>(deployment-specific)"]
  Puma["Puma + Rails API"]
  Auth["Devise JWT authentication<br/>JWT denylist on sign-out"]
  Controllers["API v1 controllers"]
  Serializers["Active Model Serializers"]
  Primary[("PostgreSQL primary")]
  Payslip["Payslip generation service"]
  Queue["Solid Queue"]
  QueueDB[("Queue database")]
  Cache["Solid Cache"]
  CacheDB[("Cache database")]
  Cable["Solid Cable"]
  CableDB[("Cable database")]
  Mailer["Action Mailer"]
  Mail["Email provider<br/>(not configured for production)"]

  Client --> Edge --> Cors --> Puma --> Auth --> Controllers
  Controllers --> Serializers --> Client
  Controllers --> Primary
  Controllers --> Payslip --> Primary
  Controllers --> Mailer --> Mail
  Puma --> Queue --> QueueDB
  Puma --> Cache --> CacheDB
  Puma --> Cable --> CableDB
```

The current Kamal template runs Solid Queue inside the web process for a single-server deployment. The public edge/TLS, actual host, registry, and production mail provider must be selected and configured before deployment.

## Payroll generation sequence

```mermaid
sequenceDiagram
  actor Caller
  participant API as PayslipsController
  participant Auth as Devise JWT
  participant Generator as PayslipGeneratorService
  participant Breakup as PayslipBreakupService
  participant DB as PostgreSQL
  participant Serializer as PayslipSerializer

  Caller->>API: POST employee payslips (dates, LOP days)
  API->>Auth: Authenticate bearer token
  Auth-->>API: Authenticated employee
  API->>DB: Find target employee and validate period
  API->>Generator: Generate for employee and period
  Generator->>Breakup: Calculate components and deductions
  Breakup->>DB: Load employee, designation, country pay rules
  DB-->>Breakup: Compensation and pay rules
  Breakup-->>Generator: Calculated line item inputs
  Generator->>DB: Persist payslip and line items
  DB-->>Generator: Saved records
  Generator-->>API: Payslip
  API->>Serializer: Serialize result
  Serializer-->>Caller: 201 JSON response
```

This sequence describes the implementation path, not the production target. Current payroll calculations use floating-point values, and the API's authenticated caller is not yet authorized against the target employee.

## Core data relationships

```mermaid
erDiagram
  COUNTRY ||--o{ EMPLOYEE : employs
  COUNTRY ||--o{ PAY_COMPONENT : defines
  COUNTRY ||--o{ PAY_DEDUCTION : defines
  DEPARTMENT ||--o{ DESIGNATION : groups
  EMPLOYEE ||--o{ EMPLOYEE_DESIGNATION : has_history
  DESIGNATION ||--o{ EMPLOYEE_DESIGNATION : assigned_as
  EMPLOYEE ||--o{ PAYSLIP : receives
  PAYSLIP ||--o{ PAYSLIP_LINE_ITEM : contains
  PAY_COMPONENT ||--o{ PAYSLIP_LINE_ITEM : referenced_by_type_id
  PAY_DEDUCTION ||--o{ PAYSLIP_LINE_ITEM : referenced_by_type_id
```

`PAYSLIP_LINE_ITEM` uses a polymorphic `line_item_type`/`line_item_id` reference to either a pay component or deduction; conventional foreign keys do not enforce both possible targets. Database constraints and application validation must protect this relationship.

## Main code boundaries

| Responsibility | Location |
|---|---|
| Routes and endpoint surface | `config/routes.rb` |
| Shared authentication callback | `app/controllers/api/v1/base_controller.rb` |
| JSON response envelope and serializer selection | `app/controllers/application_controller.rb` |
| Employee/designation/payslip HTTP actions | `app/controllers/api/v1/` |
| Persistent domain records and validations | `app/models/` |
| Payslip calculation and persistence | `app/services/employee_payslip/` |
| JSON representations | `app/serializers/` |
| Environment/deployment settings | `config/environments/`, `config/database.yml`, `config/deploy.yml` |
