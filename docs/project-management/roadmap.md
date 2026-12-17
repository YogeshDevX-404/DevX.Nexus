# DevX.Nexus Delivery Roadmap

**Status:** Approved architecture; implementation planning
**Report date:** 2026-12-16

## Delivery Principles

1. Build dependency foundations before domain workflows.
2. Keep money, tax, stock, and invoice numbering as separately testable behavior.
3. Complete each vertical task with API, validation, authorization, and evidence.
4. Do not mark completion until QA reports and command evidence meet the completion gate.
5. No architecture or scope change is active until approved in the source design documents.

## Delivery Sequence

| Order | Milestone | Goal | Key Dependencies | Target Order |
|---|---|---|---|---|
| 1 | M1 | Project foundation, database, auth, and role access | Approved architecture and toolchain selection | 1 |
| 2 | M2 | Company settings and catalog foundations | M1 | 2 |
| 3 | M3 | Customers and stock management | M1, M2 | 3 |
| 4 | M4 | Invoice draft, calculation, issue, and cancellation | M1-M3 | 4 |
| 5 | M5 | A4 PDF, dashboard, search, filters, and UI polish | M2-M4 | 5 |
| 6 | M6 | Seed/reference invoice, verification, backup, and deployment readiness | M1-M5 | 6 |

## Scope by Module

- M1: MOD-001, MOD-011, database setup, API error envelope, auth authorization.
- M2: MOD-002, MOD-003, MOD-004.
- M3: MOD-005, MOD-006.
- M7 (named M4 for task numbering continuity): MOD-007, MOD-008.
- M5: MOD-009, MOD-010, frontend list/detail workflows.
- M6: seed data, reference acceptance, backup, README, `.env.example`, deployment evidence.

## Cross-Milestone Dependencies

- Settings and auth must precede protected settings and user workflows.
- Product/customer models must exist before draft invoices.
- Stock models and movements must exist before invoice issue/cancel integration.
- Pure calculation utilities must exist before invoice totals and PDF rendering.
- Issued snapshots must exist before PDF regeneration.
- QA evidence must exist for M6 completion and release recommendation.

## Priority Order

- P0: Security, data integrity, numbering, stock, and invoice lifecycle.
- P1: Core CRUD, settings, PDF, and dashboard.
- P2: Search polish, reporting, and operational convenience.

## Change Log

| Date | Change ID | Request | Status | Impact | Approved By |
|---|---|---|---|---|---|
| 2026-12-16 | CR-001 | Optional tax behavior: 0/no tax adds 0; positive GST adds to grand total | Approved | Invoice calculation, tax table, PDF, tests | User |

## Delivery Risks

| Risk | Impact | Mitigation | Owner |
|---|---|---|---|
| No concrete framework selected | Setup tasks cannot select exact package versions | Select a proposed Express/React/PostgreSQL stack and record versions in M1 | System Architect/MERN Developer |
| PostgreSQL unavailable locally | Invoice concurrency and migration tests cannot run | Provide Docker Compose or explicit database setup evidence in M1 | MERN Developer |
| Invoice/stock transaction defects | Financial or stock inconsistency | Centralize transaction code and require concurrency/rollback tests | MERN Developer and QA |
| PDF visual mismatch | Failed acceptance | Use fixed A4 CSS, embedded rupee font, and visual snapshots | MERN Developer and QA |
| Legacy seller name introduced | Regulatory and acceptance failure | Add seed/template validation for forbidden legacy text | QA |
