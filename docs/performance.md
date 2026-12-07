# Performance Considerations

## Current baseline

- Employee, designation-history, and payslip list endpoints paginate at 10 records per page.
- Employee list queries eager-load country and current designation/department; search uses a sanitized `ILIKE` substring query.
- Payslip generation loads an employee, applicable designation, country pay components, and deductions, then creates line items.
- Designation overlap validation queries existing records. Nested designation writes can repeat this check.
- Production config uses PostgreSQL plus separate Solid Cache, Solid Queue, and Solid Cable databases. The Kamal example runs queue workers in Puma for a single-server setup.
- No workload model, latency SLO, load-test report, or production metrics are defined. Do not size infrastructure based on assumptions.

## Risks to address

### Query count and indexes

- Profile employee search, country/designation filters, nested serializers, and payslip list/line-item responses with production-like data. Check for N+1 queries and repeated association loads.
- The employee search uses `%term%` matching. A normal B-tree index will not generally optimize this shape; consider PostgreSQL trigram indexes only after measuring actual query plans and search requirements.
- Confirm indexes support tenant-scoped filters and chronological paging once tenancy is introduced. Add indexes based on `EXPLAIN (ANALYZE, BUFFERS)` on representative data, not guesswork.
- Add efficient database-level duplicate-period protection for payslips; application validation alone is vulnerable to concurrent requests.
- Ensure all externally supplied page numbers, filters, and search strings have sensible limits. Keep page size capped and define behavior for deep pagination.

### Payslip generation

- Generation cost grows with the number of applicable components/deductions and resulting line items. Measure single-record and batch throughput, database round trips, and transaction duration.
- Load only the effective-dated compensation and pay-rule versions needed for the pay period. Avoid repeated queries for each line item or each employee in a batch.
- Keep calculation deterministic and decimal-safe before optimizing. Correct rounding and reproducibility take precedence over micro-optimizations.
- Use an idempotency key and concurrency-safe period constraint. For bulk payroll, define batch size, retry behavior, resumability, and how partial failures are reported.
- Decide whether calculation can run asynchronously. If so, expose job status, retries, terminal failure handling, and a way to safely resume without duplicate payslips.

### Serialization and API response size

- Avoid serializing full employee data inside designation-history responses unless required by the caller. Return only necessary fields and enforce authorization before serialization.
- Keep list payloads bounded. Add explicit page-size limits and consider cursor/keyset pagination if offset pagination becomes expensive at high row counts.
- Do not cache personalized salary responses in shared caches without a strict tenant/user key and invalidation design.

### Connection pools and process sizing

- Align Puma worker/thread counts with Active Record pool sizes for each configured database. Account for all web and Solid Queue processes when setting the PostgreSQL connection limit.
- Separate queue workers from web processes when throughput, isolation, or reliability requires it; the current single-process queue setup couples job capacity to web capacity.
- Set CPU, memory, and request timeouts from measured load. Include database, cache, queue, and mail-provider capacity in load tests.

## Measurement plan

1. Agree on expected employee counts, concurrent users, peak payroll batch size, request mix, and target latency/throughput.
2. Seed a synthetic dataset with representative tenant, employee, designation, pay-rule, and payslip distributions. Never use live PII for performance tests.
3. Capture baseline p50/p95/p99 latency, throughput, error rate, query count, slow SQL, CPU/memory, queue depth/age, and database connection utilization.
4. Test cold and warm caches, peak concurrency, large employee searches, month-end payroll generation, duplicate concurrent requests, and a degraded database/mail provider.
5. Profile the slowest paths, make one measured change at a time, and compare the same test workload.
6. Repeat load and recovery tests after schema/index changes and before scaling deployment capacity.

## Acceptance criteria to define

Set numeric values with product and operations owners for:

- Availability target and service-level measurement window.
- API p95/p99 latency and error-rate targets by endpoint class.
- Maximum employee count, concurrent users, and payroll batch size.
- Maximum acceptable payroll run duration and queue wait time.
- Database connection ceiling, storage growth, and backup/restore duration.
- RPO/RTO and performance behavior during failover or worker restart.

There are no approved numeric targets or benchmark results in this repository yet.
