# DevX.Nexus System Architecture

## Document Status

Status: `Approved`
Approved on: 2026-12-16

## Detected Stack and Versions

No application files or manifests exist in the workspace. No framework or dependency versions can be detected yet.

The implementation must select a concrete MERN or MERN-compatible stack before development starts. The present design proposes a Node.js/Express REST backend, React frontend, PostgreSQL primary database, and server-side HTML-to-PDF rendering.

## Architecture Overview

```mermaid
flowchart LR
  UI[React UI] --> APIClient[API Client]
  APIClient --> Router[Express Routers]
  Router --> Middleware[Auth, Authorization, Validation]
  Middleware --> Controller[Thin Controllers]
  Controller --> Service[Domain Services]
  Service --> Repo[Repository/ORM]
  Repo --> DB[(PostgreSQL)]
  Service --> PDF[PDF Service]
  PDF --> Renderer[HTML + Chromium]
  PDF --> Storage[Local Disk or Object Storage]
  Service --> Utils[Money, Tax, Words, Date]
```

## Request Flow

1. React sends a JSON request through the API client.
2. An Express route dispatches only after auth, role authorization, and request validation middleware.
3. A thin controller parses the request and calls one domain service operation.
4. The service owns business rules and opens database transactions when multiple records or stock movements change.
5. Repository/ORM code performs database operations and enforces data constraints.
6. PDF requests use issued snapshots, a server-side HTML template, and a rupee-capable font.

## Module Breakdown

| ID | Module | Responsibility | Key Entities | Requirements | Depends On |
|---|---|---|---|---|---|
| MOD-001 | Auth | Login, password verification, token/session handling, active-user checks | User | REQ-009, NFR-003, NFR-004 | Users, Shared |
| MOD-002 | Settings | Maintain the single company configuration and media | CompanySettings | REQ-012, REQ-013 | Storage, Shared |
| MOD-003 | Users | Admin user CRUD and role assignment | User | Role requirements | Auth, Settings |
| MOD-004 | Products | Goods/service catalog CRUD and soft deletion | Product | REQ-002, REQ-003 | Database, Stock |
| MOD-005 | Customers | Buyer CRUD, search, pagination, and soft deletion | Customer | REQ-004 | Database |
| MOD-006 | Stock | Manual movements, low-stock queries, invoice stock mutations | StockMovement, Product | REQ-005-REQ-008 | Products, Invoices, Database |
| MOD-007 | Invoices | Draft CRUD, issue/cancel workflow, numbering, snapshots | Invoice, InvoiceItem, InvoiceTaxLine, Sequence | REQ-009, REQ-010, REQ-014-REQ-019 | Customers, Products, Stock, Calculation |
| MOD-008 | Calculation | Integer money, tax, totals, discount, rounding, number formatting | Pure value types/functions | REQ-014-REQ-017 | Shared |
| MOD-009 | PDF | Render snapshot-based A4 invoice and download/print response | InvoiceSnapshot | REQ-011, REQ-013, REQ-020 | Invoices, Settings, Renderer |
| MOD-010 | Dashboard | Aggregate counts, revenue, recent invoices, and low stock | Read models | REQ-001 | Invoices, Products |
| MOD-011 | Shared/Utils | Dates, paise, Indian grouping, words, validation | Shared types/helpers | REQ-017 | None |

## Application Layering

- **Routes:** define HTTP method, URI, middleware chain, and controller delegation only.
- **Middleware:** authentication, ability checks, validation, upload checks, pagination normalization, and error conversion.
- **Controllers:** parse validated input and invoke services. They contain no calculation or stock mutation logic.
- **Services:** own each business operation. Examples include issueInvoice, cancelInvoice, createStockMovement, and softDeleteProduct.
- **Repositories/ORM:** persist entities and execute focused read/write operations.
- **Pure utilities:** calculate line/tax/totals and format Indian money and words.

A controller must not implement sequence increment, stock movement, snapshot creation, or PDF data transformation directly.

## Authentication and Authorization

An ADR for token versus cookie auth is pending user approval. The selected mechanism must still provide:

- Password hashes with Argon2id or bcrypt
- Server-side role checks for Admin-only settings and user operations
- Staff authorization for products, customers, stock, and invoices
- Active-user checks
- Login throttling or equivalent brute-force protection
- Short-lived credentials and secure logout/rotation behavior

The ability matrix is:

| Ability | Admin | Staff |
|---|---|---|
| `settings.manage` | Yes | No |
| `users.manage` | Yes | No |
| `products.manage` | Yes | Yes |
| `customers.manage` | Yes | Yes |
| `stock.manage` | Yes | Yes |
| `invoices.manage` | Yes | Yes |
| `reports.view` | Yes | Yes |

## Key Invoice Issue Flow

```mermaid
sequenceDiagram
  participant User
  participant API
  participant InvoiceService
  participant DB

  User->>API: POST /api/v1/invoices/{id}/issue
  API->>InvoiceService: issueInvoice(id, actor)
  InvoiceService->>DB: Begin transaction
  InvoiceService->>DB: Lock draft and validate customer/items
  InvoiceService->>DB: Lock atomic invoice sequence
  InvoiceService->>InvoiceService: Allocate next number
  InvoiceService->>InvoiceService: Build seller/customer snapshots
  InvoiceService->>InvoiceService: Calculate totals/tax lines
  InvoiceService->>DB: Save issued invoice and tax/item lines
  InvoiceService->>DB: Deduct goods stock and create movements
  InvoiceService->>DB: Commit
  API-->>User: Issued invoice
```

On stock insufficiency, invalid state, or any database failure, the transaction rolls back and no number remains consumed. If numbering has a strict “no gaps” operational interpretation, sequence allocation must be committed as part of the same transaction or implemented as a database sequence within the same transaction according to the database's semantics.

## Cancellation Flow

1. Validate the invoice is ISSUED and not already CANCELLED.
2. Begin a transaction.
3. Lock the invoice.
4. Mark CANCELLED and record cancellation timestamp.
5. Re-add only goods stock and create SALE-return movement entries.
6. Commit.

The cancelled invoice snapshot remains unchanged and is not deleted.

## Integrations and Storage

- **PDF:** server-side HTML template and Chromium-based renderer using the accepted Puppeteer or Playwright implementation choice.
- **Media:** logo/signature local disk for single-host MVP or S3-compatible storage for durable deployments.
- **Backup:** scheduled database dump and retained snapshots to support PDF regeneration.
- **Email:** not in MVP.
- **Queues:** not required for normal UI operations. PDF or external work may be queued later.
- **Scheduling:** optional daily backup and reporting refresh, not core request processing.

## Cross-Cutting Concerns

### Security

- Hash passwords and never log password fields.
- Validate every identifier and payload server-side.
- Apply ownership and role middleware before service execution.
- Use parameterized ORM queries and escape HTML/PDF fields.
- Restrict uploads by MIME, extension, size, and re-encoding where practical.
- Add rate limiting to login and mutation endpoints.
- Use CSRF protection if cookie auth is selected.

### Performance

- Paginate every list endpoint.
- Add indexes for invoice date/status/customer, product stock and reorder fields, movement product/date, and customer search fields.
- Use lean/projection reads where the ORM supports them.
- Calculate dashboard aggregates with indexes or later caching; do not calculate from unbounded full-table reads.
- Cache only stable generated PDFs if cache invalidation remains tied to snapshot identity.

### Consistency and Transactions

- PostgreSQL transactions with row locking are preferred for sequence allocation, issue, and cancellation.
- Multi-document writes must commit atomically.
- SQLite can support local development only if it preserves transaction and uniqueness behavior adequately.

### Logging and Auditing

- Record API actor, operation, entity ID, timestamp, and outcome without secrets or PII-heavy payloads.
- Maintain invoice status timestamps and append-only stock movements.
- Do not replace snapshot data with live customer or company records.

### Error Handling

Use the following shape:

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "The request could not be validated.",
    "fields": {
      "qty": "Must be greater than zero"
    }
  }
}
```

### Time and Localization

- Store timestamps in UTC.
- Treat Asia/Kolkata as the application timezone for user-visible dates and invoice date defaults.
- Format invoice dates as DD-MM-YYYY.
- Store all monetary values as integer paise.
- Render INR using a rupee-capable font.

## Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Duplicate or skipped invoice numbers under concurrency | Medium | High | Database atomic counter plus transaction and unique constraint |
| Stock and invoice state diverge | Low/Medium | High | Wrap issue/cancel mutations and stock movements in one transaction |
| Issued invoice changes after settings/customer edits | Low | High | Immutable seller/customer/item snapshots |
| PDF layout differs across engines or fonts | Medium | High | Fixed A4 CSS, embedded rupee font, visual snapshots |
| Integer/decimal mismatch | Medium | High | Central paise and quantity utilities with two-place rounding |
| Stock quantity precision loss | Medium | High | Use decimal-safe storage and validation |
| Uploaded media contains unsafe content | Medium | High | Extension/MIME validation, size limits, isolated storage |
| SQLite selected for production diverges from PostgreSQL | Medium | Medium | Restrict SQLite to local MVP; use PostgreSQL in production and migration tests |
