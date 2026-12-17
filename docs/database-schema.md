# DevX.Nexus Database Schema

## Document Status

Status: `Approved`
Approved on: 2026-12-16

## Conventions

- Collection/table names use plural snake_case for SQL and singular logical entity names in the API.
- `_id` may be replaced by `id` in PostgreSQL; ObjectId rules apply only if MongoDB is selected.
- Foreign keys use `<entity>_id` or `<entity>_id` for nullable references.
- Monetary values are integer paise; `qty` and stock quantities use decimal-safe types with two decimal places.
- Tax rates are stored as basis values matching 0, 5, 12, 18, or 28; avoid double percentage floats.
- Timestamps are UTC database values; invoice display dates use Asia/Kolkata.
- Soft deletion uses `is_deleted` for customers and products and `deleted_at` may be used only consistently in a selected ORM.
- A single-company MVP uses the optional `company_id` concept as a future compatibility column, but no tenant filtering is required while one company exists.
- PostgreSQL is the proposed production data store. Schema validation is provided by constraints and application validation.

## users

| Field | Type | Required | Default | Constraints | Notes |
|---|---|---|---|---|---|
| id | UUID/BIGINT | Yes | Generated | Primary key | User identifier |
| company_id | UUID/BIGINT | No | null | Future tenant reference | Optional in MVP |
| name | VARCHAR(150) | Yes | - | 1-150 characters | Display name |
| email | VARCHAR(254) | Yes | - | Unique, email format | Login identifier |
| password_hash | VARCHAR(255) | Yes | - | - | Never store plaintext |
| role | VARCHAR(10) | Yes | - | ADMIN or STAFF | Authorization role |
| is_active | BOOLEAN | Yes | true | - | Login eligibility |
| created_at | TIMESTAMPTZ | Yes | now() | - | Audit timestamp |
| updated_at | TIMESTAMPTZ | Yes | now() | - | Audit timestamp |

Indexes:

- Unique `(email)`.
- `(is_active, role)` for active role queries.

## company_settings

| Field | Type | Required | Default | Constraints | Notes |
|---|---|---|---|---|---|
| id | UUID/BIGINT | Yes | Generated | Primary key | Single settings row |
| company_id | UUID/BIGINT | No | null | Future tenant reference | Optional in MVP |
| company_name | VARCHAR(200) | Yes | - | - | Dynamic seller name |
| address | TEXT | Yes | - | - | Seller address |
| state | VARCHAR(100) | Yes | - | - | State of supply |
| state_code | VARCHAR(2) | Yes | - | 2-digit code | Seller state code |
| email | VARCHAR(254) | No | null | Email format | Seller email |
| phone | VARCHAR(10) | No | null | 10-digit pattern | Seller phone |
| iec | VARCHAR(20) | No | null | - | Export/import code |
| gstin | VARCHAR(15) | No | null | 15-character pattern | Optional |
| bank_account_holder | VARCHAR(150) | No | null | - | PDF bank block |
| bank_account_no | VARCHAR(34) | No | null | - | PDF bank block |
| bank_ifsc | VARCHAR(11) | No | null | IFSC pattern | PDF bank block |
| bank_name_branch | VARCHAR(250) | No | null | - | Bank name and branch |
| logo_path | VARCHAR(500) | No | null | - | Logo storage path or key |
| signature_path | VARCHAR(500) | No | null | - | Signature storage path or key |
| signatory_name | VARCHAR(150) | No | null | - | Authorised signatory |
| invoice_prefix | VARCHAR(20) | Yes | 'INV-' | - | Number prefix |
| invoice_padding | SMALLINT | Yes | 6 | 1-20 | Minimum number digits |
| declaration_text | TEXT | Yes | Default declaration text | - | Editable PDF declaration |
| negative_stock_allowed | BOOLEAN | No | false | Approved MVP setting | Rejected for MVP |
| allow_future_invoice_date | BOOLEAN | No | false | Approved MVP setting | Future dates rejected |
| updated_at | TIMESTAMPTZ | Yes | now() | - | Last settings update |

Indexes:

- Optional unique `(company_id)` if tenant-ready and rows are per company.

## customers

| Field | Type | Required | Default | Constraints | Notes |
|---|---|---|---|---|---|
| id | UUID/BIGINT | Yes | Generated | Primary key | Buyer |
| company_id | UUID/BIGINT | No | null | Future tenant reference | Optional in MVP |
| name | VARCHAR(200) | Yes | - | - | Buyer name |
| address | TEXT | Yes | - | - | Buyer address |
| state | VARCHAR(100) | Yes | - | - | Same/different-state determination |
| state_code | VARCHAR(2) | Yes | - | - | Buyer state code |
| email | VARCHAR(254) | No | null | Email format | Buyer email |
| phone | VARCHAR(10) | No | null | 10-digit pattern | Buyer phone |
| gstin | VARCHAR(15) | No | null | 15-character pattern | Optional |
| is_deleted | BOOLEAN | Yes | false | - | Soft delete |
| created_at | TIMESTAMPTZ | Yes | now() | - | Audit |
| updated_at | TIMESTAMPTZ | Yes | now() | - | Audit |

Indexes:

- `(is_deleted, name)`.
- `(email)` with no uniqueness requirement unless confirmed.
- `(state, is_deleted)` for reporting/filtering.

## products

| Field | Type | Required | Default | Constraints | Notes |
|---|---|---|---|---|---|
| id | UUID/BIGINT | Yes | Generated | Primary key | Catalog item |
| company_id | UUID/BIGINT | No | null | Future tenant reference | Optional in MVP |
| name | VARCHAR(200) | Yes | - | - | Item name |
| description | TEXT | No | null | - | Item description |
| type | VARCHAR(7) | Yes | - | GOODS or SERVICE | Determines stock behavior |
| hsn_sac | VARCHAR(8) | No | null | Digits 4-8 or confirmed service rule | Optional, not defaulted |
| unit | VARCHAR(20) | Yes | - | - | MTH, PC, KG, HR, and others |
| default_rate_paise | BIGINT | Yes | 0 | >= 0 | Minor units |
| default_tax_rate | SMALLINT | Yes | 0 | 0,5,12,18,28 | Basis points could represent exact allowed rates |
| track_stock | BOOLEAN | Yes | false | - | Services should be false |
| stock_qty | DECIMAL(12,2) | Yes | 0 | >= 0 unless negative setting | Goods stock quantity |
| reorder_level | DECIMAL(12,2) | Yes | 0 | >= 0 | Low-stock threshold |
| is_deleted | BOOLEAN | Yes | false | - | Soft deletion |
| created_at | TIMESTAMPTZ | Yes | now() | - | Audit |
| updated_at | TIMESTAMPTZ | Yes | now() | - | Audit |

Indexes:

- `(is_deleted, name)` for search.
- `(is_deleted, type)` for filtering.
- `(track_stock, stock_qty, reorder_level)` for low-stock reads.

## stock_movements

| Field | Type | Required | Default | Constraints | Notes |
|---|---|---|---|---|---|
| id | UUID/BIGINT | Yes | Generated | Primary key | Append-only movement |
| company_id | UUID/BIGINT | No | null | Future tenant reference | Optional in MVP |
| product_id | UUID/BIGINT | Yes | - | Foreign key to products | Moved product |
| change_qty | DECIMAL(12,2) | Yes | - | Nonzero | Positive in; negative out |
| reason | VARCHAR(20) | Yes | - | PURCHASE, SALE, ADJUSTMENT, CANCEL_RETURN | Movement reason |
| ref_invoice_id | UUID/BIGINT | No | null | Foreign key to invoices | Invoice relationship |
| note | TEXT | No | null | - | Optional explanation |
| created_by | UUID/BIGINT | Yes | - | Foreign key to users | Actor |
| created_at | TIMESTAMPTZ | Yes | now() | - | Audit timestamp |

Indexes:

- `(product_id, created_at DESC)`.
- `(ref_invoice_id)`.
- `(reason, created_at DESC)`.

## sequences

| Field | Type | Required | Default | Constraints | Notes |
|---|---|---|---|---|---|
| id | UUID/BIGINT | Yes | Generated | Primary key | Optional surrogate |
| name | VARCHAR(50) | Yes | - | Unique | e.g. invoice |
| last_value | BIGINT | Yes | 0 | >= 0 | Last allocated number |
| company_id | UUID/BIGINT | No | null | Future tenant reference | Optional |

Indexes:

- Unique `(name, company_id)` if tenant partitioning is used.
- Current MVP unique `(name)`.

## invoices

| Field | Type | Required | Default | Constraints | Notes |
|---|---|---|---|---|---|
| id | UUID/BIGINT | Yes | Generated | Primary key | Invoice |
| company_id | UUID/BIGINT | No | null | Future tenant reference | Optional in MVP |
| invoice_no | VARCHAR(40) | No | null | Unique where not null | Assigned only on issue |
| invoice_date | DATE | Yes | now in Asia/Kolkata | <= today unless setting allows | Display date |
| status | VARCHAR(10) | Yes | DRAFT | DRAFT, ISSUED, CANCELLED | Lifecycle state |
| customer_id | UUID/BIGINT | Yes | - | Foreign key to customers | Live selection only |
| customer_snapshot | JSONB | Yes on issue | {} | - | Immutable issued buyer snapshot |
| seller_snapshot | JSONB | Yes on issue | {} | - | Immutable issued seller snapshot |
| item_total_paise | BIGINT | Yes | 0 | >= 0 | Sum of line amounts |
| additional_cost_paise | BIGINT | Yes | 0 | >= 0 | Additional cost |
| discount_paise | BIGINT | Yes | 0 | >= 0 | <= item total + additional cost |
| total_tax_paise | BIGINT | Yes | 0 | >= 0 | Sum tax lines |
| grand_total_paise | BIGINT | Yes | 0 | >= 0 | Final payable amount |
| amount_in_words | TEXT | Yes on issue | null | - | Snapshot text |
| tax_in_words | TEXT | Yes on issue | 'Zero Only' | - | Snapshot text |
| created_by | UUID/BIGINT | Yes | - | Foreign key to users | Creator |
| updated_by | UUID/BIGINT | No | null | Foreign key to users | Last draft actor |
| created_at | TIMESTAMPTZ | Yes | now() | - | Audit |
| updated_at | TIMESTAMPTZ | Yes | now() | - | Audit |
| issued_at | TIMESTAMPTZ | No | null | - | Issue timestamp |
| cancelled_at | TIMESTAMPTZ | No | null | - | Cancel timestamp |

Indexes:

- Unique partial index `(invoice_no) WHERE invoice_no IS NOT NULL`.
- `(status, invoice_date DESC)`.
- `(customer_id, invoice_date DESC)`.
- `(created_at DESC)` for recent invoices.

## invoice_items

| Field | Type | Required | Default | Constraints | Notes |
|---|---|---|---|---|---|
| id | UUID/BIGINT | Yes | Generated | Primary key | Snapshot item line |
| invoice_id | UUID/BIGINT | Yes | - | Foreign key to invoices | Parent |
| sn | INTEGER | Yes | - | > 0, unique per invoice | Display sort order |
| product_id | UUID/BIGINT | No | null | Foreign key to products | Traceability only; never live PDF source |
| item_name | VARCHAR(200) | Yes | - | - | Snapshot |
| description | TEXT | No | null | - | Snapshot |
| hsn_sac | VARCHAR(8) | No | null | Digits 4-8 | Snapshot |
| qty | DECIMAL(12,2) | Yes | - | > 0 | Two decimal places |
| unit | VARCHAR(20) | Yes | - | - | Snapshot |
| rate_paise | BIGINT | Yes | - | >= 0 | Snapshot minor unit |
| add_cost_paise | BIGINT | Yes | - | >= 0 | Snapshot minor unit |
| tax_rate | SMALLINT | Yes | 0 | 0,5,12,18,28 | Snapshot |
| amount_paise | BIGINT | Yes | - | >= 0 | Quantity * (rate + add cost), rounded half-up |

Indexes:

- Unique `(invoice_id, sn)`.
- `(product_id)` for reports and referenced-item checks.

## invoice_tax_lines

| Field | Type | Required | Default | Constraints | Notes |
|---|---|---|---|---|---|
| id | UUID/BIGINT | Yes | Generated | Primary key | Tax summary |
| invoice_id | UUID/BIGINT | Yes | - | Foreign key to invoices | Parent |
| tax_type | VARCHAR(4) | Yes | - | CGST, SGST, IGST | Calculated from seller/buyer state |
| rate | DECIMAL(5,2) | Yes | - | Allowed 0,5,12,18,28 plus split-half values | Example 9.00 for CGST from 18% GST |
| taxable_value_paise | BIGINT | Yes | - | >= 0 | Line amount, or proportionally discounted |
| tax_amount_paise | BIGINT | Yes | - | >= 0 | Calculated minor units |

Indexes:

- Unique `(invoice_id, tax_type, rate)`.
- `(invoice_id)`.

## Relationships

```mermaid
erDiagram
  USER ||--o{ INVOICE : creates
  CUSTOMER ||--o{ INVOICE : billed_by
  COMPANY_SETTINGS ||--o{ INVOICE : snapshots
  INVOICE ||--|{ INVOICE_ITEM : contains
  INVOICE ||--o{ INVOICE_TAX_LINE : summarizes
  PRODUCT ||--o{ INVOICE_ITEM : traced_by
  PRODUCT ||--o{ STOCK_MOVEMENT : has
  INVOICE o|--o{ STOCK_MOVEMENT : references
  USER ||--o{ STOCK_MOVEMENT : creates
```

- User to invoices: one-to-many reference.
- Customer to invoice: many-to-one reference plus JSON snapshot.
- Company settings to invoice: snapshot copy rather than invoice foreign key to mutable live settings.
- Invoice to invoice items: one-to-many, lines are child records and should be removed/replaced atomically for draft edits.
- Invoice to tax lines: one-to-many calculated summary records.
- Product to invoice item: an optional reference for traceability only. PDF and totals read snapshot fields.
- Product to stock movement: required many-to-one reference.
- Invoice to stock movement: optional reference for sale/cancel movements.

MongoDB foreign keys are not applicable; PostgreSQL foreign-key constraints are the proposed integrity mechanism.

## Referential and Application Integrity Rules

- Soft-delete a product if referenced by an invoice; only an unreferenced product may be hard-deleted, if hard deletion is offered.
- Soft-deleting a customer leaves invoice snapshots and the historical invoice intact.
- Deleting a user is not permitted if referenced as creator; deactivate instead.
- Issued invoices are immutable except status changing to CANCELLED and cancellation metadata.
- Draft invoice edits replace line items only within a transaction.
- Issue, cancel, and stock mutations run in one transaction.
- Sequence increment and invoice number assignment run in the same transaction or use database-level serialization that guarantees uniqueness.
- `invoice_no` is unique when present and drafts remain nullable.
- A product is not deducted if it is a SERVICE or `track_stock` is false.
- Invoice cancellation adds only goods stock and creates CANCEL_RETURN movements.
- There must be exactly one active CompanySettings row in MVP if the table remains singleton.

## Migration and Backfill Order

1. Create `users` and password migration data.
2. Create `company_settings` and seed the DevXNexus settings row; never seed or display a legacy seller name.
3. Create `customers`.
4. Create `products` and stock fields.
5. Create `stock_movements`.
6. Create `sequences` and seed `invoice.last_value = 0`.
7. Create `invoices` with partial unique invoice number index.
8. Create `invoice_items` and `invoice_tax_lines`.
9. Add foreign-key constraints and indexes.
10. Seed one customer and the two reference invoice items only in development/test data.
11. Add future `company_id` nullable columns only if the chosen ORM migration workflow supports a staged tenant-ready schema.

No migration script may copy live mutable customer or company fields into existing historical invoices after invoice issue.
