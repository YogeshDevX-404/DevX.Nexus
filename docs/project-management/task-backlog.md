# DevX.Nexus Implementation Task Backlog

**Status:** Planned
**Source:** Approved requirements and architecture documents
**Backlog rule:** This file is the source of truth for task status and evidence.

## Task Summary

| Task | Title | Milestone | Priority | Status | Branch | QA Decision |
|---|---|---|---|---|---|---|
| TASK-001 | Project foundation and database setup | M1 | P0 | In Progress | feature/TASK-001-project-foundation | Not tested |
| TASK-002 | Authentication and role authorization | M1 | P0 | Pending | feature/TASK-002-auth-rbac | Not tested |
| TASK-003 | API validation and error envelope | M1 | P0 | Pending | feature/TASK-003-api-validation-errors | Not tested |
| TASK-004 | Company settings and uploads | M2 | P0 | Pending | feature/TASK-004-company-settings | Not tested |
| TASK-005 | Product and service catalog | M2 | P1 | Pending | feature/TASK-005-products | Not tested |
| TASK-006 | Customer management | M3 | P1 | Pending | feature/TASK-006-customers | Not tested |
| TASK-007 | Stock movements and low stock | M3 | P0 | Pending | feature/TASK-007-stock-movements | Not tested |
| TASK-008 | Money, tax, and words engine | M4 | P0 | Pending | feature/TASK-008-calculation-engine | Not tested |
| TASK-009 | Draft invoice API | M4 | P0 | Pending | feature/TASK-009-invoice-draft-api | Not tested |
| TASK-010 | Invoice issue and numbering | M4 | P0 | Pending | feature/TASK-010-invoice-issue | Not tested |
| TASK-011 | Invoice cancellation | M4 | P0 | Pending | feature/TASK-011-invoice-cancel | Not tested |
| TASK-012 | Snapshot A4 invoice PDF | M5 | P0 | Pending | feature/TASK-012-invoice-pdf | Not tested |
| TASK-013 | Dashboard summary | M5 | P1 | Pending | feature/TASK-013-dashboard | Not tested |
| TASK-014 | Frontend foundation and navigation | M5 | P1 | Pending | feature/TASK-014-frontend-foundation | Not tested |
| TASK-015 | Search, filters, and responsive polish | M5 | P1 | Pending | feature/TASK-015-search-filter-polish | Not tested |
| TASK-016 | Reference seed and acceptance invoice | M6 | P0 | Pending | feature/TASK-016-seed-and-reference-invoice | Not tested |
| TASK-017 | Verification, backup, and delivery documentation | M6 | P0 | Pending | feature/TASK-017-verification-and-docs | Not tested |

---

### TASK-001: Project foundation and database setup

| Field | Value |
|---|---|
| Milestone | M1 |
| Requirements | REQ-021, NFR-007, NFR-008, NFR-009 |
| Related | MOD-001, MOD-011, ADR-001, ADR-002 |
| Priority | P0 |
| Effort | L |
| Dependencies | None |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-001-project-foundation |
| Status | In Review |
| QA Decision | Not tested |

**Description:** Create the runnable MERN-compatible application foundation, PostgreSQL migrations, environment structure, base module folders, and core database constraints approved in the architecture.

**Implementation Checklist**
- [x] Initialize frontend and backend package structure with pinned dependencies.
- [x] Configure PostgreSQL connection and migration tooling.
- [x] Create initial schema migrations for users, company settings, customers, products, stock, invoices, items, tax lines, and sequences.
- [x] Add `.env.example` with no secrets and documented required variables.
- [x] Add migration and startup scripts.

**Testing Checklist**
- [x] Migration test: fresh database applies all migrations.
- [x] Migration test: migration rollback or reset works from the documented command.
- [x] Integrity test: duplicate active unique constraints and foreign keys reject invalid writes.
- [x] Startup test: API and database start with documented setup.
- [x] Security test: `.env.example` contains no credential values.

**Acceptance Criteria**
- [ ] AC-1: Given a clean environment, when setup instructions are followed, then API and database start successfully.
- [ ] AC-2: Given no migration, when migrations run, then all approved tables and constraints are present.
- [ ] AC-3: Given a duplicate invoice number or missing foreign key, when written, then the database rejects it.
- [ ] AC-4: Given a missing required environment variable, when the app starts, then it fails clearly without exposing secrets.

**Evidence and Notes**
- Completion report, migration command output, startup output, and database verification evidence required.

### TASK-002: Authentication and role authorization

| Field | Value |
|---|---|
| Milestone | M1 |
| Requirements | REQ-021, NFR-003, NFR-004, NFR-005 |
| Related | MOD-001, MOD-011, BR-036, ADR-005 |
| Priority | P0 |
| Effort | M |
| Dependencies | TASK-001 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-002-auth-rbac |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Implement login, password hashing, active-user checks, JWT credentials, logout/refresh behavior, and Admin/Staff abilities.

**Implementation Checklist**
- [ ] Implement password hashing and login verification.
- [ ] Implement access credential issuance and secure refresh behavior.
- [ ] Implement ability middleware for settings/users versus Staff capabilities.
- [ ] Add login throttling or an equivalent brute-force control.
- [ ] Reject inactive accounts consistently.

**Testing Checklist**
- [ ] Auth test: valid active user can log in.
- [ ] Auth test: invalid password and inactive user are rejected.
- [ ] Authorization test: Admin can access settings/user capabilities.
- [ ] Authorization test: Staff receives 403 for settings/user capabilities.
- [ ] Security test: passwords are stored only as hashes and not logged.

**Acceptance Criteria**
- [ ] AC-1: Given valid credentials for an active user, when login succeeds, then the approved credential response is returned.
- [ ] AC-2: Given invalid credentials, when login is attempted, then authentication fails without revealing account validity details.
- [ ] AC-3: Given Staff, when settings or users are accessed, then 403 is returned.
- [ ] AC-4: Given Admin, when settings or users are accessed, then the operation is authorized.
- [ ] AC-5: Given an inactive account, when login is attempted, then access is denied.

**Evidence and Notes**
- Completion report and auth/RBAC test output required.

### TASK-003: API validation and error envelope

| Field | Value |
|---|---|
| Milestone | M1 |
| Requirements | REQ-021, NFR-004, NFR-005 |
| Related | MOD-011, API Design error format |
| Priority | P0 |
| Effort | S |
| Dependencies | TASK-001 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-003-api-validation-errors |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Add shared request validation, pagination/sorting allowlists, parameterized data access, and the consistent `{ error: { code, message, fields } }` response.

**Implementation Checklist**
- [ ] Implement global error mapping for 400, 401, 403, 404, 409, 422, and 500.
- [ ] Implement field-level validation error aggregation.
- [ ] Implement pagination and sort allowlists.
- [ ] Prevent untrusted values from becoming raw sort or query fragments.

**Testing Checklist**
- [ ] Feature/API test: malformed payload returns 400 or 422 with fields.
- [ ] Feature/API test: unauthorized request returns 401.
- [ ] Feature/API test: forbidden request returns 403.
- [ ] Feature/API test: invalid sort or page size is rejected.
- [ ] Security test: injection-like strings are safely handled.

**Acceptance Criteria**
- [ ] AC-1: Given invalid JSON or payload fields, when a request fails validation, then the approved error shape is returned.
- [ ] AC-2: Given page_size 101 or an unknown sort field, when a list is requested, then it is rejected.
- [ ] AC-3: Given an unexpected server fault, when it occurs, then a safe 500 response is returned without secrets.

**Evidence and Notes**
- Completion report and API validation test output required.

### TASK-004: Company settings and uploads

| Field | Value |
|---|---|
| Milestone | M2 |
| Requirements | REQ-012, REQ-013, NFR-006 |
| Related | MOD-002, BR-034-BR-036, BR-041, BR-042, ADR-009 |
| Priority | P0 |
| Effort | M |
| Dependencies | TASK-002, TASK-003 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-004-company-settings |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Implement the Admin-only company settings contract and logo/signature upload workflow using dynamic company and fallback brand values.

**Implementation Checklist**
- [ ] Implement get/update company settings endpoints.
- [ ] Implement GSTIN, phone, IFSC, prefix, padding, and declaration validation.
- [ ] Implement logo/signature upload storage and MIME/size checks.
- [ ] Implement fallback text logo when logo is missing or invalid.
- [ ] Prevent legacy seller name values in settings or seed code.

**Testing Checklist**
- [ ] Feature/API test: Admin reads and updates settings.
- [ ] Authorization test: Staff receives 403 for settings updates.
- [ ] Validation test: phone, IFSC, GSTIN, and HSN-style fields reject invalid values.
- [ ] Upload test: allowed logo types and 2 MB limit are enforced.
- [ ] Upload test: oversized, wrong-type, or unsafe files are rejected without replacing existing media.

**Acceptance Criteria**
- [ ] AC-1: Given Admin, when settings are updated with valid values, then they are persisted and returned.
- [ ] AC-2: Given invalid GSTIN/IFSC/phone, when settings are submitted, then field errors are returned.
- [ ] AC-3: Given Staff, when settings are accessed or uploaded, then 403 is returned.
- [ ] AC-4: Given no valid logo, when a PDF or preview is created, then DevXNexus text branding is used.
- [ ] AC-5: Given an oversized or wrong-type logo, when upload is attempted, then it is rejected and prior media remains unchanged.

**Evidence and Notes**
- Completion report, settings/API tests, and upload tests required.

### TASK-005: Product and service catalog

| Field | Value |
|---|---|
| Milestone | M2 |
| Requirements | REQ-002, REQ-003 |
| Related | MOD-004, BR-028, BR-029, BR-034 |
| Priority | P1 |
| Effort | M |
| Dependencies | TASK-002, TASK-003 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-005-products |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Implement goods/services catalog CRUD, search, pagination, stock fields, reorder level, and soft deletion.

**Implementation Checklist**
- [ ] Implement product list/detail/create/update/delete endpoints.
- [ ] Add HSN/SAC, unit, tax, stock, and reorder fields.
- [ ] Force services to not track stock by default.
- [ ] Implement soft delete for invoice-referenced products.

**Testing Checklist**
- [ ] Feature/API test: goods and service creation success.
- [ ] Validation test: negative rate, invalid HSN/SAC, or invalid tax rate is rejected.
- [ ] Authorization test: Admin and Staff can manage catalog; other users cannot.
- [ ] Feature/API test: referenced product is soft-deleted and retained for history.
- [ ] Feature/API test: unreferenced product delete behavior matches approved implementation.

**Acceptance Criteria**
- [ ] AC-1: Given a valid GOODS product, when created, then stock tracking fields are stored.
- [ ] AC-2: Given a valid SERVICE product, when created, then stock tracking is false.
- [ ] AC-3: Given invalid HSN/SAC or negative rate, when submitted, then field errors are returned.
- [ ] AC-4: Given a product referenced by an invoice, when deleted, then it is soft-deleted and remains in invoice history.

**Evidence and Notes**
- Completion report and product/API test output required.

### TASK-006: Customer management

| Field | Value |
|---|---|
| Milestone | M3 |
| Requirements | REQ-004 |
| Related | MOD-005, BR-035, BR-036 |
| Priority | P1 |
| Effort | M |
| Dependencies | TASK-002, TASK-003 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-006-customers |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Implement customer CRUD, soft deletion, state/state-code fields, GSTIN, search, pagination, and invoice-safe historical behavior.

**Implementation Checklist**
- [ ] Implement customer list/detail/create/update/delete endpoints.
- [ ] Implement search and pagination.
- [ ] Implement email, phone, GSTIN, state, and state-code validation.
- [ ] Exclude deleted customers from normal selectors.

**Testing Checklist**
- [ ] Feature/API test: valid customer creation/update success.
- [ ] Validation test: invalid email, phone, and GSTIN are rejected.
- [ ] Feature/API test: search and pagination return expected results.
- [ ] Feature/API test: soft-deleted customer does not appear as a future selector.
- [ ] Regression test: existing invoice snapshot remains unchanged after customer edit/delete.

**Acceptance Criteria**
- [ ] AC-1: Given valid buyer details, when created, then the customer is available for draft invoice selection.
- [ ] AC-2: Given invalid email/phone/GSTIN, when submitted, then field errors are returned.
- [ ] AC-3: Given soft deletion, when normal list/select is queried, then the customer is excluded.
- [ ] AC-4: Given an issued invoice, when buyer details are edited, then the issued snapshot remains unchanged.

**Evidence and Notes**
- Completion report and customer/API/snapshot test output required.

### TASK-007: Stock movements and low stock

| Field | Value |
|---|---|
| Milestone | M3 |
| Requirements | REQ-001, REQ-005, REQ-008, NFR-012 |
| Related | MOD-006, BR-027, BR-037, BR-038 |
| Priority | P0 |
| Effort | M |
| Dependencies | TASK-005, TASK-006 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-007-stock-movements |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Implement stock in/out/adjustment movements, low-stock queries, decimal-safe quantities, audit fields, and negative-stock prevention.

**Implementation Checklist**
- [ ] Implement manual stock movement endpoint and history endpoint.
- [ ] Implement low-stock endpoint.
- [ ] Store quantities with up to two decimal places.
- [ ] Persist product, signed quantity, reason, invoice reference, note, creator, and timestamp.
- [ ] Reject manual or invoice stock out beyond available stock.

**Testing Checklist**
- [ ] Feature/API test: purchase/adjustment increases stock.
- [ ] Feature/API test: manual stock out decreases stock.
- [ ] Validation test: insufficient stock is rejected.
- [ ] Feature/API test: movement history retains audit fields.
- [ ] Feature/API test: low-stock items include stock <= reorder level.

**Acceptance Criteria**
- [ ] AC-1: Given stock 10 and stock out 3, when movement is saved, then stock becomes 7 and an audit row exists.
- [ ] AC-2: Given stock 2 and stock out 3, when submitted, then operation is rejected and stock remains 2.
- [ ] AC-3: Given stock equal to reorder level, when low stock is queried, then the product is listed.
- [ ] AC-4: Given a successful movement, when history is queried, then actor, reason, quantity, and timestamp are present.

**Evidence and Notes**
- Completion report and stock/movement test output required.

### TASK-008: Money, tax, and words engine

| Field | Value |
|---|---|
| Milestone | M4 |
| Requirements | REQ-014, REQ-015, REQ-016, REQ-017, NFR-008 |
| Related | MOD-008, MOD-011, BR-001-BR-015, ADR-002, ADR-003 |
| Priority | P0 |
| Effort | M |
| Dependencies | TASK-001 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-008-calculation-engine |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Build pure integer-paise line, tax, grand-total, discount, Indian-format, and number-to-words functions.

**Implementation Checklist**
- [ ] Implement line amount as quantity * (rate + add cost), half-up to two decimals.
- [ ] Implement item/discount/additional-cost totals.
- [ ] Implement optional 0/5/12/18/28 tax and same/different-state GST split.
- [ ] Implement Indian currency format and lakh/crore words.
- [ ] Return tax words Zero Only for 0 tax.

**Testing Checklist**
- [ ] Calculation test: VPS Hosting reference line returns 13,155.00.
- [ ] Calculation test: 0 tax adds nothing to grand total.
- [ ] Calculation test: positive tax is added and split as CGST/SGST or IGST correctly.
- [ ] Calculation test: discount greater than item total plus additional cost is rejected.
- [ ] Words test: reference total and paise case return exact approved words.

**Acceptance Criteria**
- [ ] AC-1: Given 12 * (929.00 + 167.25), when calculated, then amount is 1315500 paise.
- [ ] AC-2: Given no/0% tax, when totals are calculated, then grand total equals item total + additional cost - discount and tax words are Zero Only.
- [ ] AC-3: Given 18% tax and same state, when calculated, then CGST and SGST equal 9% halves.
- [ ] AC-4: Given 18% tax and different state, when calculated, then IGST is 18%.
- [ ] AC-5: Given 21155.50, when words are generated, then Indian lakh/crore Rupees-and-Paise wording is exact.

**Evidence and Notes**
- Completion report and calculation engine test output required.

### TASK-009: Draft invoice API

| Field | Value |
|---|---|
| Milestone | M4 |
| Requirements | REQ-009, REQ-010, REQ-014, REQ-015, REQ-016 |
| Related | MOD-007, BR-006-BR-017, BR-023, ADR-003 |
| Priority | P0 |
| Effort | L |
| Dependencies | TASK-006, TASK-007, TASK-008 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-009-invoice-draft-api |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Implement draft create/list/detail/update/search/filter with line items and future-date, item, discount, tax, and lifecycle validation.

**Implementation Checklist**
- [ ] Implement invoice list/detail/create/update endpoints.
- [ ] Support invoice number search/customer/date/status filters.
- [ ] Replace draft line items transactionally.
- [ ] Apply customer, item, tax, discount, and future-date validation.
- [ ] Reject all edits after status is ISSUED or CANCELLED.

**Testing Checklist**
- [ ] Feature/API test: valid draft creates with no invoice number assigned.
- [ ] Validation test: zero items, zero quantity, negative rate/cost, and excessive discount are rejected.
- [ ] Feature/API test: draft edit replaces items and recalculates totals.
- [ ] Feature/API test: issued/cancelled edit attempts return conflict.
- [ ] Filter test: status/customer/date/number filters and pagination work.

**Acceptance Criteria**
- [ ] AC-1: Given a valid customer and one or more items, when draft is created, then status is DRAFT and invoice_no is null.
- [ ] AC-2: Given a future date, when the setting rejects future dates, then validation fails.
- [ ] AC-3: Given discount above item total plus additional cost, when submitted, then it is rejected.
- [ ] AC-4: Given an ISSUED invoice, when an edit is attempted, then 409 is returned and data is unchanged.

**Evidence and Notes**
- Completion report and draft invoice API tests required.

### TASK-010: Invoice issue and numbering

| Field | Value |
|---|---|
| Milestone | M4 |
| Requirements | REQ-006, REQ-018, REQ-019, NFR-007, NFR-009 |
| Related | MOD-007, MOD-008, BR-019-BR-022, BR-030-BR-031, ADR-007, ADR-010 |
| Priority | P0 |
| Effort | L |
| Dependencies | TASK-009 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-010-invoice-issue |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Implement atomic invoice issue: validate, lock sequence, allocate number, snapshot seller/buyer/items, calculate totals/tax, deduct goods stock, and commit.

**Implementation Checklist**
- [ ] Implement issue transaction and row locking/atomic sequence update.
- [ ] Assign configured prefix/padding only at issue.
- [ ] Snapshot seller and buyer details and copy item fields.
- [ ] Deduct tracked goods stock and create SALE movements.
- [ ] Roll back every side effect on validation or database failure.

**Testing Checklist**
- [ ] Concurrency test: simultaneous issues produce unique sequential numbers.
- [ ] Transaction test: failed stock deduction rolls back number and invoice status.
- [ ] Snapshot test: customer/settings/product edits do not alter issued snapshot fields.
- [ ] Validation test: empty item list or insufficient stock rejects issue.
- [ ] Feature/API test: 0-tax and positive-tax totals are correct.

**Acceptance Criteria**
- [ ] AC-1: Given one first draft, when issue succeeds, then invoice_no is INV-000001 and status becomes ISSUED.
- [ ] AC-2: Given two simultaneous valid drafts, when both issue, then each receives a unique sequential number.
- [ ] AC-3: Given tracked goods insufficient for issue, when attempted, then 409/422 is returned and no number or stock movement remains.
- [ ] AC-4: Given settings/customer/product edits after issue, when PDF or detail is reopened, then snapshot values remain unchanged.
- [ ] AC-5: Given any issue transaction failure, when rollback occurs, then invoice/status/stock/sequence remain unchanged.

**Evidence and Notes**
- Completion report and concurrency, transaction, snapshot, and stock test output required.

### TASK-011: Invoice cancellation

| Field | Value |
|---|---|
| Milestone | M4 |
| Requirements | REQ-007, REQ-009 |
| Related | MOD-007, MOD-006, BR-024-BR-026, BR-038 |
| Priority | P0 |
| Effort | M |
| Dependencies | TASK-010 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-011-invoice-cancel |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Implement terminal invoice cancellation with one-time tracked-goods stock restoration and preserved snapshots.

**Implementation Checklist**
- [ ] Implement cancel endpoint and ISSUED lifecycle guard.
- [ ] Set CANCELLED and cancelled_at transactionally.
- [ ] Restore tracked goods stock and create CANCEL_RETURN movements.
- [ ] Reject repeated cancellation and draft/cancelled cancellation attempts.

**Testing Checklist**
- [ ] Feature/API test: ISSUED invoice cancels once.
- [ ] Feature/API test: stock returns for goods and services remain unaffected.
- [ ] Feature/API test: repeated cancel returns conflict and creates no second movement.
- [ ] Snapshot test: cancelled PDF retains snapshot values.
- [ ] Transaction test: cancel failure rolls back status and stock.

**Acceptance Criteria**
- [ ] AC-1: Given an ISSUED goods invoice, when cancelled, then status is CANCELLED and stock is restored once.
- [ ] AC-2: Given a SERVICE line, when cancelled, then no stock movement is created for that service.
- [ ] AC-3: Given an already CANCELLED invoice, when cancel is repeated, then 409 is returned.
- [ ] AC-4: Given cancellation, when any transaction step fails, then status and stock remain unchanged.

**Evidence and Notes**
- Completion report and cancellation/stock transaction test output required.

### TASK-012: Snapshot A4 invoice PDF

| Field | Value |
|---|---|
| Milestone | M5 |
| Requirements | REQ-011, REQ-019, REQ-020, NFR-002, NFR-005 |
| Related | MOD-009, BR-039-BR-042, ADR-008, ADR-010 |
| Priority | P0 |
| Effort | L |
| Dependencies | TASK-010, TASK-011 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-012-invoice-pdf |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Implement server-side A4 PDF layout using issued snapshots, dynamic company details, rupee font, inline/attachment response, overflow handling, and print behavior.

**Implementation Checklist**
- [ ] Implement approved A4 HTML template and thin borders.
- [ ] Embed a rupee-capable font and sanitize all displayed values.
- [ ] Render seller/buyer, item, tax, words, bank, declaration, signatory, and footer blocks.
- [ ] Repeat item headers and keep totals on the final page.
- [ ] Implement inline and attachment PDF responses.

**Testing Checklist**
- [ ] Visual/snapshot test: reference invoice visual layout matches approved structure.
- [ ] Data test: reference values, date format, and INV-000001 format render exactly.
- [ ] Snapshot test: PDF is unchanged after live settings/customer/product edits.
- [ ] Overflow test: multi-page invoice repeats headers and moves totals to final page.
- [ ] Security test: HTML/PDF input containing scripts or HTML cannot execute.

**Acceptance Criteria**
- [ ] AC-1: Given the reference invoice, when rendered, then item and grand totals equal ₹21,155.00 and words match exactly.
- [ ] AC-2: Given no/0 tax, when rendered, then tax total is ₹0.00 and tax words are Zero Only.
- [ ] AC-3: Given no logo, when rendered, then DevXNexus text is shown.
- [ ] AC-4: Given overflow items, when rendered, then headers repeat and totals appear only on the final page.
- [ ] AC-5: Given inline=1, when downloaded, then PDF response is inline; otherwise it is attachment.

**Evidence and Notes**
- Completion report, PDF visual snapshots, render command output, and reference data evidence required.

### TASK-013: Dashboard summary

| Field | Value |
|---|---|
| Milestone | M5 |
| Requirements | REQ-001 |
| Related | MOD-010, stock and invoice aggregate indexes |
| Priority | P1 |
| Effort | M |
| Dependencies | TASK-007, TASK-010 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-013-dashboard |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Implement dashboard totals for products, low stock, invoices, current-month/all-time revenue, recent 10 invoices, and low-stock list.

**Implementation Checklist**
- [ ] Implement dashboard summary endpoint.
- [ ] Count active/non-deleted products and low-stock goods.
- [ ] Calculate current-month and all-time issued revenue, excluding cancelled invoices unless approved.
- [ ] Return the 10 latest invoices and low-stock items.

**Testing Checklist**
- [ ] Feature/API test: product, low-stock, and invoice counts are accurate.
- [ ] Calculation test: current-month and all-time revenue are correct.
- [ ] Lifecycle test: cancelled invoice affects totals according to the approved implementation.
- [ ] Authorization test: Admin and Staff can view dashboard.
- [ ] Performance test: summary completes within the approved typical target.

**Acceptance Criteria**
- [ ] AC-1: Given issued, draft, and cancelled data, when summary is requested, then totals match status rules.
- [ ] AC-2: Given more than 10 invoices, when summary is requested, then only 10 recent invoices are returned.
- [ ] AC-3: Given low-stock items, when summary is requested, then stock <= reorder level are listed.
- [ ] AC-4: Given Staff, when dashboard is requested, then authorized summary data is returned.

**Evidence and Notes**
- Completion report and dashboard/API test output required.

### TASK-014: Frontend foundation and navigation

| Field | Value |
|---|---|
| Milestone | M5 |
| Requirements | REQ-001-REQ-013, NFR-014 |
| Related | MOD-001-MOD-010 |
| Priority | P1 |
| Effort | L |
| Dependencies | TASK-002, TASK-004, TASK-005, TASK-006, TASK-009 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-014-frontend-foundation |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Build the responsive React application shell, navigation, authentication state, API client, common forms/tables, and domain screens.

**Implementation Checklist**
- [ ] Implement login and protected route shell.
- [ ] Implement Admin/Staff navigation visibility.
- [ ] Implement company, product, customer, stock, invoice, and dashboard screens.
- [ ] Implement shared loading, empty, error, confirmation, and validation states.
- [ ] Preserve Indian INR display and DD-MM-YYYY dates.

**Testing Checklist**
- [ ] Browser test: Admin navigation exposes authorized screens.
- [ ] Browser test: Staff cannot navigate to settings/users.
- [ ] Browser test: validation errors are displayed at fields.
- [ ] Responsive test: desktop and mobile layouts do not overlap or overflow.
- [ ] Integration test: frontend list/detail mutations match API responses.

**Acceptance Criteria**
- [ ] AC-1: Given an authenticated Admin/Staff user, when the app loads, then role-appropriate navigation is shown.
- [ ] AC-2: Given a validation error, when the API rejects a form, then field or operation feedback is shown.
- [ ] AC-3: Given desktop and mobile viewports, when core pages render, then content remains readable and usable.
- [ ] AC-4: Given invoice values, when displayed, then INR and date formatting follow localization rules.

**Evidence and Notes**
- Completion report, browser test evidence, and screenshots required.

### TASK-015: Search, filters, and responsive polish

| Field | Value |
|---|---|
| Milestone | M5 |
| Requirements | REQ-004, REQ-010, NFR-001, NFR-014 |
| Related | MOD-004-MOD-010, API list parameters |
| Priority | P1 |
| Effort | M |
| Dependencies | TASK-013, TASK-014 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-015-search-filter-polish |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Complete list search/filter UX, pagination, invoice status/date filters, table empty states, and responsive operational polish.

**Implementation Checklist**
- [ ] Implement list search and allowlisted sorting controls.
- [ ] Implement invoice number/customer/date/status filters.
- [ ] Implement pagination with stable page state.
- [ ] Implement no-results and loading states.
- [ ] Verify list performance and UI behavior.

**Testing Checklist**
- [ ] Feature/API test: product/customer/invoice search is accurate.
- [ ] Feature/API test: invoice status/date/customer filters compose correctly.
- [ ] Browser test: pagination and sorting remain usable.
- [ ] Performance test: typical lists complete within 500 ms.
- [ ] Responsive test: tables/actions remain usable on mobile.

**Acceptance Criteria**
- [ ] AC-1: Given an invoice number/customer/date/status filter, when applied, then matching invoices are returned.
- [ ] AC-2: Given no matching list records, when loaded, then a clear empty state is shown.
- [ ] AC-3: Given a typical list dataset, when requested, then response completes within 500 ms.
- [ ] AC-4: Given a mobile viewport, when tables are viewed, then content has a usable horizontal or adapted layout.

**Evidence and Notes**
- Completion report and search/filter/performance evidence required.

### TASK-016: Reference seed and acceptance invoice

| Field | Value |
|---|---|
| Milestone | M6 |
| Requirements | REQ-022, REQ-018, REQ-019 |
| Related | BR-001-BR-015, BR-042, Acceptance Section |
| Priority | P0 |
| Effort | M |
| Dependencies | TASK-010, TASK-012 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-016-seed-and-reference-invoice |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Add test/development seed data for the sample customer, reference goods/service items, DevXNexus company settings, and INV-000001 acceptance invoice.

**Implementation Checklist**
- [ ] Seed an allowed sample customer and two reference items.
- [ ] Seed seller settings with DevXNexus dynamic branding.
- [ ] Provide an repeatable script for the reference invoice.
- [ ] Verify no legacy seller name can be seeded or rendered.

**Testing Checklist**
- [ ] Acceptance test: seed creates the exact line amounts.
- [ ] Acceptance test: item total, grand total, 0 tax, and words match.
- [ ] Acceptance test: number format and DD-MM-YYYY date format match.
- [ ] Security/content test: legacy seller name is absent across seeds and PDFs.
- [ ] Snapshot test: reference seller/customer values remain stable.

**Acceptance Criteria**
- [ ] AC-1: Given seed data, when the reference invoice is created, then VPS Hosting is 12.00 MTH at ₹929.00 plus ₹167.25.
- [ ] AC-2: Given seed data, when the reference invoice is created, then Service Charge is 1.00 PC at ₹8,000.00.
- [ ] AC-3: Given the reference invoice, when totals are calculated, then Item/Grand Total is ₹21,155.00.
- [ ] AC-4: Given the reference invoice, when words and tax are rendered, then the exact approved text is shown.
- [ ] AC-5: Given the reference invoice, when rendered, then no legacy seller name appears and DevXNexus appears dynamically.

**Evidence and Notes**
- Completion report, seed output, acceptance test output, and reference PDF required.

### TASK-017: Verification, backup, and delivery documentation

| Field | Value |
|---|---|
| Milestone | M6 |
| Requirements | NFR-002, NFR-010, NFR-012, NFR-013, NFR-014 |
| Related | MOD-001-MOD-011, all critical business rules |
| Priority | P0 |
| Effort | L |
| Dependencies | TASK-001-TASK-016 |
| Assigned Agent | MERN Developer |
| Git Branch | feature/TASK-017-verification-and-docs |
| Status | Pending |
| QA Decision | Not tested |

**Description:** Complete unit/integration/concurrency/PDF verification, backup instructions, README, environment template, and deployment readiness evidence.

**Implementation Checklist**
- [ ] Add calculation, words, numbering concurrency, stock, and lifecycle tests.
- [ ] Add PDF visual/snapshot tests and representative API integration tests.
- [ ] Document setup, migrations, seeds, test commands, and PDF print/download usage.
- [ ] Document backup and restore procedure and snapshot-based PDF recovery.
- [ ] Record deployment prerequisites and environment variables.

**Testing Checklist**
- [ ] Unit test: calculation, GST, date, and words suites pass.
- [ ] Integration test: issue/cancel stock and snapshot flows pass.
- [ ] Concurrency test: simultaneous issue flow passes.
- [ ] PDF test: reference and overflow PDFs pass visual checks.
- [ ] Operations test: backup and restore documentation has executable or documented verification evidence.

**Acceptance Criteria**
- [ ] AC-1: Given the complete test suite, when run with the documented commands, then it exits successfully and reports pass evidence.
- [ ] AC-2: Given README and `.env.example`, when setup is followed on a clean environment, then the app starts and migration/seeds complete.
- [ ] AC-3: Given issued invoice snapshots, when PDF is regenerated, then its historical values remain intact.
- [ ] AC-4: Given a database backup, when restore is tested, then the approved data and sequences remain usable.
- [ ] AC-5: Given any QA observation, when delivery is considered complete, then it is logged as a bug or follow-up task.

**Evidence and Notes**
- Completion report, full test command output, QA report, README, env template, backup evidence, and bug list required.
