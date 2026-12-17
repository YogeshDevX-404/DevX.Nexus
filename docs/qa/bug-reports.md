# TASK-001 Bug Reports

No runtime defect was confirmed. The database suite was blocked by environment availability, so no database defect is claimed.

### BUG-001: PostgreSQL acceptance coverage cannot execute in the local QA environment

| Field | Value |
|---|---|
| Related Task | TASK-001 |
| Requirement / AC | AC-1, AC-2, AC-3, AC-4 |
| Severity | Medium |
| Priority | P2 |
| Status | Open |
| Branch / Commit | feature/TASK-001-project-foundation @ no-commit |
| Found | 2026-12-17 |

**Description:** Docker Desktop and PostgreSQL are unavailable in the QA environment, preventing migration, rollback, startup, and database-integrity verification.
**Steps to Reproduce:** 1. Run `docker compose ps`. 2. Run `npm run db:status`. 3. Run `npm test`.
**Expected Result:** Docker/PostgreSQL start and database tests execute against the test database.
**Actual Result:** Docker reports the Docker Desktop engine unavailable; migration status cannot connect; 2 database tests are skipped and 1 suite fails with ECONNREFUSED on localhost:5432.
**Evidence:** `docker compose ps`; `npm run db:status`; `npm test` database-integrity suite.
**Impact:** AC-1, AC-2, AC-3, and database startup portions of AC-4 cannot be verified independently.
**Suggested Resolution:** Start Docker Desktop/PostgreSQL and create or restore the devxnexus_test database; rerun the task suite, migration commands, and startup probe.
**Retest History:** 2026-12-17 @ no-commit: not retested; environment remains unavailable.
