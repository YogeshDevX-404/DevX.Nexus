# DevX.Nexus Requirements

## Document Status

Status: `Approved`
Approved on: 2026-12-16

## Purpose and Scope

DevX.Nexus is a single-company inventory management and invoicing web application. The MVP provides product/service catalog management, customer management, stock tracking, invoice workflows, PDF generation, dashboard reporting, and company settings.

### In Scope

- Admin and Staff role-based access
- Goods and services catalog
- Buyers/customers with search and pagination
- Manual stock movements and invoice-driven stock changes
- Draft, issued, and cancelled invoice lifecycle
- GST calculation for same-state and inter-state sales
- Sequential invoice numbering and immutable issued-invoice snapshots
- A4 portrait PDF invoice generation
- Company branding and bank detail configuration
- Dashboard totals and recent/low-stock lists

### Out of Scope

- Multi-warehouse and barcode scanning
- Purchase orders
- Payment gateway integration
- Multi-currency support
- Accounting, ledger, or GST return filing
- Multi-tenant production deployment

## User Roles

| Role | Description |
|---|---|
| Admin | Full access to settings, users, products, customers, invoices, stock, and reports |
| Staff | Product, customer, stock, and invoice create/view access; no settings or user management |

## Functional Requirements

| ID | Title | Description | Roles | Priority | Module | Source | Status |
|---|---|---|---|---|---|---|---|
| REQ-001 | Dashboard summary | Show product count, low-stock count, invoice count, current-month revenue, all-time revenue, 10 recent invoices, and low-stock items | Admin, Staff | Must | Dashboard | Section 4.1 | Proposed |
| REQ-002 | Product CRUD | Create, read, update, and soft-delete products/services | Admin, Staff | Must | Products | Section 4.2 | Proposed |
| REQ-003 | Product fields | Capture name, description, HSN/SAC, unit, default rate, default tax, stock tracking, stock quantity, and reorder level | Admin, Staff | Must | Products | Section 4.2 | Proposed |
| REQ-004 | Customer CRUD | Create, read, update, and soft-delete customers with search and pagination | Admin, Staff | Must | Customers | Section 4.3 | Proposed |
| REQ-005 | Stock in and out | Record purchase, adjustment, and manual stock-out movements | Admin, Staff | Must | Stock | Section 4.4 | Proposed |
| REQ-006 | Invoice stock deduction | Deduct stock for goods when a draft becomes issued | Admin, Staff | Must | Stock, Invoices | Section 4.4 | Proposed |
| REQ-007 | Cancellation stock return | Restore stock when an issued invoice is cancelled | Admin, Staff | Must | Stock, Invoices | Section 4.4 | Proposed |
| REQ-008 | Stock audit trail | Record every stock change with product, quantity, reason, invoice reference, note, creator, and timestamp | Admin, Staff | Must | Stock | Section 4.4 | Proposed |
| REQ-009 | Invoice lifecycle | Support DRAFT -> ISSUED -> CANCELLED; issued drafts must not be editable | Admin, Staff | Must | Invoices | Section 4.5 | Proposed |
| REQ-010 | Invoice search | Search invoices by number/customer/date and filter by status | Admin, Staff | Must | Invoices | Section 4.5 | Proposed |
| REQ-011 | Invoice PDF | Download or print the invoice as an A4 PDF with a supported rupee font | Admin, Staff | Must | PDF | Section 4.5, 7 | Proposed |
| REQ-012 | Company settings | Allow an authorized user to maintain company identity, tax, bank, signatory, prefix, padding, and declaration | Admin | Must | Settings | Section 4.6 | Proposed |
| REQ-013 | Logo upload | Accept PNG, JPG, or SVG, enforce a 2 MB limit, and fall back to the text logo DevXNexus | Admin | Must | Settings, PDF | Section 4.6 | Proposed |
| REQ-014 | Line calculation | Calculate each line amount as quantity multiplied by rate plus additional cost | Admin, Staff | Must | Invoice Calculation | Section 5.1 | Proposed |
| REQ-015 | Invoice totals | Calculate item total, additional cost, discount, tax, and grand total using integer paise | Admin, Staff | Must | Invoice Calculation | Section 5.2-5.4 | Proposed |
| REQ-016 | GST calculation | Apply CGST/SGST for same-state transactions and IGST for different-state transactions | Admin, Staff | Must | Invoice Calculation | Section 5.3 | Proposed |
| REQ-017 | Money formatting | Display Indian currency grouping and amount in words using paise when present | Admin, Staff | Must | Shared Utils | Section 5.4 | Proposed |
| REQ-018 | Sequential numbering | Assign a unique, gap-free invoice number only at issue time using an atomic counter | Admin, Staff | Must | Invoices | Section 5.5 | Proposed |
| REQ-019 | Issued snapshots | Snapshot seller, buyer, and invoice items at issue time so later edits do not change issued PDFs | Admin, Staff | Must | Invoices, PDF | Section 6 | Proposed |
| REQ-020 | PDF overflow | Repeat item-table headers on subsequent pages and place totals only on the final page | Admin, Staff | Must | PDF | Section 7 | Proposed |
| REQ-021 | Consistent API errors | Return structured JSON errors for validation and operational failures | Admin, Staff | Must | API Shared | Section 8 | Proposed |
| REQ-022 | Seed invoice | Provide seed data that reproduces the stated reference invoice | Admin | Must | Seed, MVP | Section 13 | Proposed |

## Non-Functional Requirements

| ID | Title | Description | Roles | Priority | Type | Module | Source | Status |
|---|---|---|---|---|---|---|---|---|
| NFR-001 | List performance | Typical paginated list endpoints complete within 500 ms | All | Must | Performance | API, Database | Section 10 | Proposed |
| NFR-002 | PDF performance | Typical invoice PDF generation completes within 3 seconds | All | Should | Performance | PDF | Section 10 | Proposed |
| NFR-003 | Password security | Store Argon2id or bcrypt password hashes, never plaintext passwords | All | Must | Security | Auth | Section 10 | Proposed |
| NFR-004 | Server validation | Validate authentication, authorization, payload shape, and domain rules server-side | All | Must | Security | Middleware, Services | Section 10 | Proposed |
| NFR-005 | Injection protection | Prevent SQL/NoSQL injection and XSS in API and rendered content | All | Must | Security | API, Frontend, PDF | Section 10 | Proposed |
| NFR-006 | File upload protection | Validate logo/signature MIME type and extension and enforce size limits | Admin | Must | Security | Settings | Section 10 | Proposed |
| NFR-007 | Transaction integrity | Roll back all issue/cancel side effects if any operation in the transaction fails | All | Must | Integrity | Invoices, Stock | Section 9.4 | Proposed |
| NFR-008 | Integer money | Store and calculate all INR amounts in integer minor units | All | Must | Integrity | Shared Utils, Database | Section 5.4 | Proposed |
| NFR-009 | Referential integrity | Enforce foreign keys and unique invoice numbering in the database | All | Must | Integrity | Database | Section 10 | Proposed |
| NFR-010 | Backup and recovery | Support daily database backups and PDF regeneration from snapshots | Admin | Must | Reliability | Operations | Section 10 | Proposed |
| NFR-011 | Audit timestamps | Record created_by and created_at where specified and updated_at for mutable records | All | Must | Auditability | Database | Section 10 | Proposed |
| NFR-012 | Stock audit | Persist every stock mutation as an append-only movement record | All | Must | Auditability | Stock | Section 4.4 | Proposed |
| NFR-013 | Localization | Use English labels, DD-MM-YYYY dates, INR, and Asia/Kolkata as the application timezone | All | Must | Localization | Shared Utils | Section 10 | Proposed |
| NFR-014 | Responsive UI | Support administrative workflows on desktop and mobile viewports | All | Should | Accessibility/Responsiveness | Frontend | MVP expectation | Proposed |
| NFR-015 | Retention | Preserve issued/cancelled invoice snapshots and audit movements after cancellation | Admin | Must | Data Retention | Invoices, Stock | Section 4.5 | Proposed |
| NFR-016 | Future-date policy | Reject future invoice dates unless an explicit setting enables them | Admin, Staff | Must | Integrity | Invoices | Section 11 | Proposed |

## Role-Permission Matrix

| Capability | Admin | Staff |
|---|---|---|
| View dashboard | Yes | Yes |
| Manage products/services | Yes | Yes |
| Manage customers | Yes | Yes |
| Manage stock movements | Yes | Yes |
| Create/edit draft invoices | Yes | Yes |
| Issue/cancel invoices | Yes | Yes |
| Download/print PDF | Yes | Yes |
| Manage company settings | Yes | No |
| Manage users | Yes | No |

## Edge Cases

- Issuing the final available stock: reject if insufficient goods stock when negative stock is disabled.
- Concurrent issue requests: serialize the invoice sequence transaction and prevent duplicate invoice numbers.
- Concurrent draft edits: reject stale updates or use optimistic concurrency as part of the draft update contract.
- Cancelling an already cancelled invoice: return a conflict and perform no second stock return.
- Cancelling and reissuing: a new invoice number must be assigned; the cancelled number is not reused.
- Customer or company detail changes: old issued invoices retain snapshots.
- Product deletion: soft-delete if referenced by an invoice; otherwise permanent delete may be an implementation choice.
- Deleted or inactive customer: no change to existing invoice snapshots; future selection is restricted.
- 0% tax: produce one taxable/tax row or no tax rows while consistently showing a total of 0 and “Zero Only.”
- Empty items: reject invoice issue.
- Discount greater than item total plus additional cost: reject.
- Additional cost and discount: apply by paise integer values.
- Date and timezone: display DD-MM-YYYY and determine invoice date in Asia/Kolkata.
- PDF overflow: repeat headers and keep bottom totals on the final page.
- Upload failure or invalid file: reject atomically and retain existing media.

## Dependencies

- Identity and password-hashing package
- PostgreSQL or SQLite database provider
- Express or equivalent REST framework
- React or Next.js frontend
- HTML template/Puppeteer or Playwright PDF capability
- Local disk or S3-compatible object storage
- Rupee-capable font
- Daily backup mechanism

## Assumptions

| ID | Assumption | Impact | Confirmed |
|---|---|---|---|
| ASM-001 | Tax-exclusive pricing is used. When a line tax rate is 0 or tax is not added, tax and grand-total tax are 0. When a positive tax rate is selected, that tax is calculated and added after item/additional-cost/discount totals | Determines grand total and tax table implementation | Yes |
| ASM-002 | Negative stock is disabled | Invoice issue and manual stock out must reject insufficient quantity | Yes |
| ASM-003 | PostgreSQL is the production and MVP database, with SQLite not required unless explicitly selected | Determines migrations, counter implementation, and local setup | Yes |
| ASM-004 | One user can have one of the two specified roles, and is_active controls login | Determines auth and authorization model | Yes |
| ASM-005 | The application is one-company, single-tenant MVP | All company settings are represented as a single active row | Yes |
| ASM-006 | Session cookies are not required and JWT bearer auth is acceptable for MVP | Determines CSRF and refresh-token design | Yes |
| ASM-007 | Invoice date is set by the user and defaults to today in Asia/Kolkata | Future dates follow the policy in ASM-008 | Yes |
| ASM-008 | Future invoice dates are rejected | Affects date validation and API responses | Yes |
| ASM-009 | The seller and buyer state names decide CGST/SGST versus IGST | Requires normalized state values and consistent codes | Yes |
| ASM-010 | Stock quantities support decimal precision up to two places | Database, validation, and movement values must use decimal-safe storage | Yes |

## Open Questions

| # | Question | Blocking | Answer | Date |
|---|---|---|---|---|
| 1 | Should tax-exclusive pricing be confirmed as the default, and should 0% tax add no tax to the grand total? | Yes | Approved: tax is optional per line; 0/no tax adds 0, positive tax adds the calculated GST | 2026-12-16 |
| 2 | Should negative stock be rejected or may a setting allow it? | Yes | Rejected for MVP | 2026-12-16 |
| 3 | Is PostgreSQL required for MVP, or is SQLite acceptable for local/MVP deployment? | Yes | PostgreSQL for production/development | 2026-12-16 |
| 4 | Is JWT bearer auth or session-cookie auth preferred? | Yes | JWT with secure refresh mechanism | 2026-12-16 |
| 5 | May issued invoices be edited, or must the draft/issue/cancel workflow remain strict? | No | Approved: issued invoices remain immutable and can only be cancelled | 2026-12-16 |
| 6 | Which PDF engine is required: Chromium/Puppeteer/Playwright or another renderer? | No | Approved: server-side Chromium HTML-to-PDF | 2026-12-16 |
| 7 | Is local disk storage acceptable for MVP, or is S3-compatible storage required? | No | Approved: local disk for MVP | 2026-12-16 |
| 8 | Are VAT-style place-of-supply rules beyond same/different state required? | No | Not required for MVP | 2026-12-16 |
| 9 | What should happen to an invoice's stock if a goods product is later soft-deleted? | No | Product soft deletion leaves historical invoices and stock unchanged | 2026-12-16 |
| 10 | Is optimistic concurrent editing of drafts required, or is last-write-wins acceptable? | No | Last-write-wins may be used unless stale-write protection is implemented | 2026-12-16 |
