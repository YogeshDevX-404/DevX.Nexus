# DevX.Nexus API Design

## Document Status

Status: `Approved`
Approved on: 2026-12-16

## Routing and Versioning

- Base path: `/api/v1`
- JSON request and response media type: `application/json`
- Express routers are grouped by domain module.
- Authentication middleware runs before protected route validation.
- Authorization middleware checks the ability, not just the role string.
- Validation middleware runs before controllers and services.
- Mutating operations use thin controllers and domain services.

## Common List Parameters

| Parameter | Default | Rules |
|---|---|---|
| page | 1 | Integer >= 1 |
| page_size | 20 | Integer between 1 and 100 |
| q | absent | Trimmed text search |
| sort | endpoint-specific | Allowlisted field and direction, for example `created_at:desc` |

List response shape:

```json
{
  "items": [],
  "pagination": {
    "page": 1,
    "page_size": 20,
    "total": 0,
    "total_pages": 0
  }
}
```

## Common Error Format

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

Common HTTP statuses:

- `400` invalid payload or domain state
- `401` not authenticated
- `403` authenticated but not authorized
- `404` resource not found or not accessible
- `409` conflicting lifecycle, stock, or sequence state
- `422` well-formed payload that fails domain validation
- `500` unexpected server failure

## Endpoint Table

| Method | URI | Route name / Handler | Controller@action or Router | Middleware | Ability | Requirement |
|---|---|---|---|---|---|---|
| POST | `/auth/login` | login | authRouter@login | loginRateLimit, loginValidation | Public | REQ-003, NFR-003 |
| GET | `/settings/company` | getCompanySettings | settingsRouter@get | authenticate, authorize | settings.manage | REQ-012 |
| PUT | `/settings/company` | updateCompanySettings | settingsRouter@update | authenticate, authorize, validate | settings.manage | REQ-012 |
| POST | `/settings/company/logo` | uploadCompanyLogo | settingsRouter@uploadLogo | authenticate, authorize, uploadValidation | settings.manage | REQ-013 |
| GET | `/products` | listProducts | productsRouter@list | authenticate, pagination/search validation | products.manage | REQ-002, REQ-003 |
| POST | `/products` | createProduct | productsRouter@create | authenticate, authorize, validate | products.manage | REQ-002, REQ-003 |
| GET | `/products/{id}` | getProduct | productsRouter@get | authenticate | products.manage | REQ-002 |
| PUT | `/products/{id}` | updateProduct | productsRouter@update | authenticate, authorize, validate | products.manage | REQ-002, REQ-003 |
| DELETE | `/products/{id}` | deleteProduct | productsRouter@delete | authenticate, authorize | products.manage | REQ-002 |
| GET | `/customers` | listCustomers | customersRouter@list | authenticate, pagination/search validation | customers.manage | REQ-004 |
| POST | `/customers` | createCustomer | customersRouter@create | authenticate, authorize, validate | customers.manage | REQ-004 |
| GET | `/customers/{id}` | getCustomer | customersRouter@get | authenticate | customers.manage | REQ-004 |
| PUT | `/customers/{id}` | updateCustomer | customersRouter@update | authenticate, authorize, validate | customers.manage | REQ-004 |
| DELETE | `/customers/{id}` | deleteCustomer | customersRouter@delete | authenticate, authorize | customers.manage | REQ-004 |
| POST | `/stock/movements` | createStockMovement | stockRouter@createMovement | authenticate, authorize, validate | stock.manage | REQ-005 |
| GET | `/stock/movements` | listStockMovements | stockRouter@listMovements | authenticate, pagination/filter validation | stock.manage | REQ-008 |
| GET | `/stock/low` | listLowStock | stockRouter@listLow | authenticate, pagination validation | stock.manage | REQ-001 |
| GET | `/invoices` | listInvoices | invoicesRouter@list | authenticate, pagination/search/filter validation | invoices.manage | REQ-010 |
| POST | `/invoices` | createDraftInvoice | invoicesRouter@create | authenticate, authorize, validate | invoices.manage | REQ-009 |
| GET | `/invoices/{id}` | getInvoice | invoicesRouter@get | authenticate | invoices.manage | REQ-009 |
| PUT | `/invoices/{id}` | updateDraftInvoice | invoicesRouter@update | authenticate, authorize, validate | invoices.manage | REQ-009 |
| POST | `/invoices/{id}/issue` | issueInvoice | invoicesRouter@issue | authenticate, authorize, lifecycle guard | invoices.manage | REQ-006, REQ-018, REQ-019 |
| POST | `/invoices/{id}/cancel` | cancelInvoice | invoicesRouter@cancel | authenticate, authorize, lifecycle guard | invoices.manage | REQ-007, REQ-009 |
| GET | `/invoices/{id}/pdf` | getInvoicePdf | pdfRouter@get | authenticate, snapshot lookup | invoices.manage | REQ-011 |
| GET | `/dashboard/summary` | getDashboardSummary | dashboardRouter@summary | authenticate | reports.view | REQ-001 |

## Validation Rules

### Login

- `email`: string, valid email, maximum 254 characters
- `password`: nonempty string
- Reject inactive accounts consistently from security perspective

### Company Settings

- `company_name`: required, 1-200 characters
- `address`: required, nonempty
- `state`: required
- `state_code`: required, 1-2 character state code policy
- `email`: optional, valid email
- `phone`: optional, exactly 10 digits
- `iec`: optional string
- `gstin`: optional, exactly 15 characters and pattern validation
- `bank_account_holder`, `bank_account_no`, `bank_name_branch`: optional strings
- `bank_ifsc`: optional, pattern `^[A-Z]{4}0[A-Z0-9]{6}$`
- `invoice_prefix`: required nonempty, maximum 20 characters
- `invoice_padding`: integer 1-20
- `declaration_text`: required nonempty
- Logo/signature: PNG, JPEG, or SVG for logo; size <= 2 MB for logo

### Product

- `name`: required, 1-200 characters
- `description`: optional
- `type`: required, GOODS or SERVICE
- `hsn_sac`: optional, digits only, 4-8 characters
- `unit`: required, allowlisted or 1-20-character string depending on final UX
- `default_rate_paise`: integer >= 0
- `default_tax_rate`: allowed 0,5,12,18,28
- `track_stock`: boolean
- `stock_qty`: decimal 0-2 places; >= 0 unless negative stock is approved
- `reorder_level`: decimal 0-2 places, >= 0
- Services must not track stock unless explicitly overridden by an approved rule

### Customer

- `name`: required, 1-200 characters
- `address`: required
- `state`: required
- `state_code`: required
- `email`: optional, valid email
- `phone`: optional, exactly 10 digits
- `gstin`: optional, exactly 15 characters

### Stock Movement

- `product_id`: existing, non-deleted goods product
- `change_qty`: decimal with 0-2 places and nonzero
- `reason`: PURCHASE, ADJUSTMENT for positive; ADJUSTMENT or manual STOCK OUT behavior for negative
- `note`: optional
- Reject insufficient stock for stock out unless negative stock is approved

### Draft Invoice

- `customer_id`: required, existing, non-deleted customer
- `invoice_date`: valid date, not future unless setting allows
- `items`: at least 1
- Item `qty`: decimal > 0, 0-2 places
- Item `rate_paise`: integer >= 0
- Item `add_cost_paise`: integer >= 0
- Item `tax_rate`: allowed 0,5,12,18,28
- Item `sn`: unique per invoice, positive and sequential after normalization
- `additional_cost_paise`: integer >= 0
- `discount_paise`: integer >= 0 and <= item total + additional cost
- Reject edits when status is not DRAFT

## Response Shapes

### Company Settings

```json
{
  "id": "...",
  "company_name": "DevXNexus",
  "address": "...",
  "state": "...",
  "state_code": "...",
  "email": "...",
  "phone": "...",
  "iec": "...",
  "gstin": "...",
  "bank": {
    "account_holder_name": "...",
    "account_number": "...",
    "ifsc": "...",
    "name_and_branch": "..."
  },
  "invoice_prefix": "INV-",
  "invoice_padding": 6,
  "declaration_text": "..."
}
```

### Product

```json
{
  "id": "...",
  "name": "VPS Hosting",
  "description": "...",
  "type": "SERVICE",
  "hsn_sac": "998315",
  "unit": "MTH",
  "default_rate_paise": 92900,
  "default_tax_rate": 0,
  "track_stock": false,
  "stock_qty": "0.00",
  "reorder_level": "0.00"
}
```

### Invoice

```json
{
  "id": "...",
  "invoice_no": "INV-000001",
  "invoice_date": "16-12-2026",
  "status": "ISSUED",
  "customer": {
    "id": "...",
    "snapshot": {}
  },
  "item_total_paise": 2115500,
  "additional_cost_paise": 0,
  "discount_paise": 0,
  "total_tax_paise": 0,
  "grand_total_paise": 2115500,
  "amount_in_words": "Twenty One Thousand One Hundred Fifty Five Rupees Only",
  "tax_in_words": "Zero Only",
  "items": [],
  "tax_lines": []
}
```

Draft detail responses may omit `invoice_no` or return a temporary client-facing draft identifier only. `invoice_no` remains null in the database until issue.

### PDF Response

- `Content-Type: application/pdf`
- `Content-Disposition: inline` when `?inline=1` is present; otherwise `attachment`
- `X-Content-Type-Options: nosniff`
- Generate from immutable issued snapshots
- Drafts may return `409` until issued

## Pagination, Filtering, and Sorting

- Products: `q`, pagination, sorting, optional `type`, `is_deleted` excluded by default
- Customers: `q`, pagination, sorting, soft-deleted records excluded by default
- Stock movements: `product_id`, `reason`, `start_date`, `end_date`, pagination
- Invoices: `q`, `status`, `customer_id`, `start_date`, `end_date`, pagination
- Dashboard: no pagination; returns 10 recent invoices and low-stock list

Sorting fields must be allowlisted by endpoint and mapped to indexed columns. Invalid sort fields return `400`.
