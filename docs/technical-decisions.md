# DevX.Nexus Technical Decisions

## Document Status

Status: `Approved`
Approved on: 2026-12-16

All decisions in this document are `Accepted`.

## ADR-001: Primary Database

- **Status:** Accepted
- **Date:** 2026-12-16
- **Context:** The specification allows PostgreSQL for production and SQLite for MVP/local use. PostgreSQL is recommended for transactions, constraints, and concurrency.
- **Decision:** Use PostgreSQL in production and development if the MVP infrastructure supports it. Use SQLite only for explicitly isolated local or test runs, not as the final production store.
- **Alternatives Considered:** SQLite for both local and production MVP; MongoDB with application-level integrity.
- **Consequences:** PostgreSQL provides stronger transaction and uniqueness guarantees but requires database installation or hosted infrastructure. SQLite behavior must not be assumed equivalent for concurrency-sensitive issue operations.

## ADR-002: Monetary Representation

- **Status:** Accepted
- **Date:** 2026-12-16
- **Context:** Currency calculations require exact values and Indian two-decimal formatting.
- **Decision:** Store all INR amounts and line totals as integer paise. Convert quantities and allowed tax rates using decimal-safe libraries or database decimal types.
- **Alternatives Considered:** JavaScript floating-point numbers; Mongo-style Decimal128; PostgreSQL NUMERIC for every money field.
- **Consequences:** API and database mapping require consistent conversion. Integer paise eliminates common floating-point rounding errors.

## ADR-003: Tax Pricing Mode

- **Status:** Accepted
- **Date:** 2026-12-16
- **Context:** The specification leaves tax-inclusive versus tax-exclusive pricing unresolved.
- **Decision:** Implement tax-exclusive pricing. Each line may have a 0, 5, 12, 18, or 28 percent tax rate. A 0/no-tax line contributes 0 tax; positive tax is calculated and added to the grand total.
- **Alternatives Considered:** Tax-inclusive item pricing where tax is extracted from the line amount.
- **Consequences:** The displayed reference invoice remains unchanged with zero tax. Positive GST is shown only when the invoice has a positive tax rate.

## ADR-004: Negative Stock Policy

- **Status:** Accepted
- **Date:** 2026-12-16
- **Context:** The specification says negative stock must not occur and suggests a setting may allow it.
- **Decision:** Disable negative stock for MVP and reject invoice issue or manual stock out when stock is insufficient.
- **Alternatives Considered:** Permit negative stock under an explicit setting; allow invoicing while stock goes negative.
- **Consequences:** Some valid sales require stock purchases first. A setting may be added later only through a separate approved decision.

## ADR-005: Authentication Mechanism

- **Status:** Accepted
- **Date:** 2026-12-16
- **Context:** The specification permits JWT or session cookies.
- **Decision:** Use JWT access credentials with short-lived tokens and a secure refresh mechanism unless browser-only session deployment is selected.
- **Alternatives Considered:** Opaque session cookies; HTTP Basic auth.
- **Consequences:** Cookie auth would require CSRF protection, while JWT requires secure storage and refresh/rotation decisions.

## ADR-006: Architecture Style

- **Status:** Accepted
- **Date:** 2026-12-16
- **Context:** The requested application needs clear module boundaries and testable business rules.
- **Decision:** Use Express routes, middleware, thin controllers, domain services, and repository/ORM persistence. Keep calculation functions pure.
- **Alternatives Considered:** NestJS; controllers with direct ORM access; repository-per-service abstraction.
- **Consequences:** This matches the framework-native MERN style and keeps invoice/stock logic centralized without adding unnecessary abstractions.

## ADR-007: Invoice Number Concurrency

- **Status:** Accepted
- **Date:** 2026-12-16
- **Context:** Invoice numbering must be sequential, unique, and safe for concurrent issue requests.
- **Decision:** Use a dedicated sequence row updated with database row locking or an atomic update inside the issue transaction, with a unique partial index on invoice_no.
- **Alternatives Considered:** Application-level in-memory counter; calculate max(invoice_no)+1; database-native sequence only without storing a last-value row.
- **Consequences:** A transaction must either serialize issue operations or use a database mechanism that guarantees no duplicate allocation. Rollback behavior must be verified against the selected database.

## ADR-008: PDF Rendering

- **Status:** Accepted
- **Date:** 2026-12-16
- **Context:** The invoice layout requires exact A4 formatting and a rupee-capable font.
- **Decision:** Render an HTML/CSS invoice template through a server-side Chromium renderer such as Puppeteer or Playwright, using an embedded rupee-capable font.
- **Alternatives Considered:** WeasyPrint; direct PDF library; client-side browser print only.
- **Consequences:** Chromium provides browser fidelity but has a runtime dependency and page-overflow setup. WeasyPrint is another viable option that is not yet selected.

## ADR-009: Media Storage

- **Status:** Accepted
- **Date:** 2026-12-16
- **Context:** Logo and signature files must be uploaded and displayed in PDFs.
- **Decision:** Use local disk for a single-host MVP. Keep storage behind a service interface to allow migration to S3-compatible object storage.
- **Alternatives Considered:** GridFS/database blobs; S3 from MVP; direct data URLs.
- **Consequences:** Local disk requires backup and persistent-volume handling. A storage abstraction reduces later migration risk.

## ADR-010: Invoice Snapshot Strategy

- **Status:** Accepted
- **Date:** 2026-12-16
- **Context:** Issued invoices must remain unchanged after live company, customer, or product edits.
- **Decision:** Copy seller and customer details into JSON snapshots and copy item fields into invoice_items at issue time. PDF reads snapshot fields only.
- **Alternatives Considered:** Live joins for every PDF; database record versioning; immutable product/customer copies.
- **Consequences:** Invoice records contain redundant data but guarantee historical fidelity. Product references remain only for audit and stock traceability.

## ADR-011: Soft Deletion

- **Status:** Accepted
- **Date:** 2026-12-16
- **Context:** Products and customers must remain queryable in old invoices and can be deleted from active workflows.
- **Decision:** Soft-delete products and customers with `is_deleted` and exclude deleted records from normal list/create selectors.
- **Alternatives Considered:** Hard-delete with referential cascade; archive tables; remove history on delete.
- **Consequences:** Historical records and references remain intact, and product references can support audit reporting.

## ADR-012: Tenant Preparation

- **Status:** Accepted
- **Date:** 2026-12-16
- **Context:** MVP is single-company but later multi-tenant support is desirable.
- **Decision:** Include an optional nullable `company_id` on tenant-owned tables and keep the runtime in single-company mode.
- **Alternatives Considered:** Add tenant IDs everywhere immediately; redesign tenant support only later.
- **Consequences:** Schema migration is slightly larger, while all tenant boundaries must still be designed carefully before enabling multi-tenancy.
