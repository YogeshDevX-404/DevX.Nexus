# DevX.Nexus Milestones

## M1: Foundation and Secure Access

**Goal:** Establish the runnable application, database migrations, authentication, role authorization, shared validation, and error format.

**Requirements:** REQ-009, REQ-012, REQ-021, NFR-003, NFR-004, NFR-005, NFR-007, NFR-008, NFR-009

**Modules:** MOD-001, MOD-011

**Exit criteria:**
- The application starts locally with documented setup.
- PostgreSQL schema migration runs successfully.
- Login, JWT refresh/logout behavior, password hashing, and role abilities are tested.
- API errors consistently use the approved error envelope.
- No unreviewed security or migration blocker remains.

**Dependencies:** Approved architecture and concrete framework selection.

**Target order:** 1

## M2: Company Settings and Product Catalog

**Goal:** Enable company configuration, logo/signature uploads, and goods/services catalog CRUD.

**Requirements:** REQ-002, REQ-003, REQ-012, REQ-013

**Modules:** MOD-002, MOD-003, MOD-004

**Exit criteria:**
- Admin can maintain company settings and media.
- Staff can manage products/services.
- Invalid GSTIN, HSN/SAC, phone, IFSC, and file uploads are rejected.
- Repeated or referenced delete behavior follows soft-delete rules.

**Dependencies:** M1.

**Target order:** 2

## M3: Customers and Stock

**Goal:** Provide buyer management and auditable stock movements without negative stock.

**Requirements:** REQ-001, REQ-004, REQ-005, REQ-008

**Modules:** MOD-005, MOD-006

**Exit criteria:**
- Customer CRUD/search/pagination passes validation and authorization checks.
- Stock in/out and adjustments update stock consistently.
- Every movement creates audit data.
- Low-stock queries return stock at or below reorder level.
- Insufficient manual stock out is rejected.

**Dependencies:** M1, M2.

**Target order:** 3

## M4: Invoice Core

**Goal:** Build draft invoices, pure calculations, issue/cancel transactions, snapshots, and sequential numbers.

**Requirements:** REQ-006, REQ-007, REQ-009, REQ-010, REQ-014-REQ-019

**Modules:** MOD-007, MOD-008

**Exit criteria:**
- Reference invoice calculation passes unit tests with no-tax behavior.
- Positive tax adds only when selected and uses CGST/SGST or IGST.
- Concurrent issue requests produce unique numbers.
- Issue atomically snapshots and deducts stock.
- Cancel atomically restores tracked goods stock once.
- Issued drafts cannot be edited.

**Dependencies:** M1-M3.

**Target order:** 4

## M5: PDF and Dashboard

**Goal:** Deliver snapshot PDF generation and operational dashboard/list UI.

**Requirements:** REQ-001, REQ-011, REQ-020

**Modules:** MOD-009, MOD-010

**Exit criteria:**
- A4 PDF matches the approved layout and reference totals.
- PDF works inline and as download.
- Overflow repeats item headers and totals on the final page.
- Dashboard and search/filter views pass access and performance checks.
- PDF can be regenerated from issued snapshots.

**Dependencies:** M2-M4.

**Target order:** 5

## M6: Reference Acceptance and Delivery Readiness

**Goal:** Complete seed data, automated verification, documentation, backup, and deployment setup.

**Requirements:** REQ-022, NFR-002, NFR-010, NFR-012, NFR-013, NFR-014

**Modules:** MOD-001-MOD-011

**Exit criteria:**
- The acceptance reference invoice is reproducible.
- Unit, integration, concurrency, stock, PDF visual, and snapshot tests pass.
- README, `.env.example`, migrations, and backup instructions exist.
- QA PASS or PASS WITH OBSERVATIONS is current for every task.
- No open Critical, High, or Medium bugs remain.

**Dependencies:** M1-M5.

**Target order:** 6

## Milestone Gate Rule

A milestone is `Completed` only when all tasks in the milestone meet the backlog completion gate. Visual or test evidence must be linked to the task row; implementation claims without command output are not completion evidence.
