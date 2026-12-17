# DevX.Nexus Business Rules

## Document Status

Status: `Approved`
Approved on: 2026-12-16

## Rule Table

| ID | Rule | Source | Related Requirements | Enforced At | Status | Approved On |
|---|---|---|---|---|---|---|
| BR-001 | The same invoice item amount is quantity multiplied by rate plus additional cost per unit | Section 5.1 | REQ-014 | Service calculation | Proposed | - |
| BR-002 | Round each line amount to two decimal places using half-up rounding before adding totals | Section 5.4 | REQ-014, REQ-015, NFR-008 | Pure calculation utility | Proposed | - |
| BR-003 | Store and transfer monetary values in integer paise, never binary floating point | Section 5.4 | REQ-015, NFR-008 | API validation, database, calculator | Proposed | - |
| BR-004 | Item total is the sum of all line amounts | Section 5.2 | REQ-015 | Invoice service/calculator | Proposed | - |
| BR-005 | Grand total is item total + additional cost - discount + total tax. 0/no tax adds no amount | Section 5.2-5.3 | REQ-015, REQ-016 | Invoice service/calculator | Approved | 2026-12-16 |
| BR-006 | Discount cannot exceed item total plus additional cost | Section 11 | REQ-015 | Draft validation and issue service | Proposed | - |
| BR-007 | Each line has an optional tax rate of 0, 5, 12, 18, or 28 percent; default 0 | Section 5.3 | REQ-016 | Product draft and invoice validation | Proposed | - |
| BR-008 | If seller and buyer states match, split GST equally into CGST and SGST | Section 5.3 | REQ-016 | Tax calculator | Proposed | - |
| BR-009 | If seller and buyer states differ, calculate IGST at the full line tax rate | Section 5.3 | REQ-016 | Tax calculator | Proposed | - |
| BR-010 | Tax is calculated on the taxable value; discount allocation behavior requires confirmation | Section 5.3 | REQ-015, REQ-016 | Tax calculator | Proposed | - |
| BR-011 | Taxable values are grouped by tax type and rate in invoice tax summary rows | Section 5.3 | REQ-016 | Invoice issue service | Proposed | - |
| BR-012 | Tax-exclusive pricing is approved. A positive line tax is added to the grand total; 0/no tax adds nothing | Section 5.3 | REQ-015, REQ-016 | Invoice calculator | Approved | 2026-12-16 |
| BR-013 | Display Indian currency grouping and two decimal places | Section 5.4 | REQ-017 | PDF and UI formatting utility | Proposed | - |
| BR-014 | Amount in words uses Indian lakh/crore terminology and appends Paise only when applicable | Section 5.4 | REQ-017 | Number words utility | Proposed | - |
| BR-015 | A 0 tax amount displays 0.00 and “Zero Only” in tax words and does not increase the grand total | Section 5.3-5.4 | REQ-017 | PDF and calculator | Approved | 2026-12-16 |
| BR-016 | Draft invoices must have at least one item and a valid customer | Section 9.4 | REQ-009 | Invoice validation and issue service | Proposed | - |
| BR-017 | Qty must be greater than zero and use at most two decimal places | Section 11 | REQ-009, REQ-014 | Validation | Proposed | - |
| BR-018 | Rate and additional cost must be integer paise values greater than or equal to zero | Section 11 | REQ-014 | Validation and service | Proposed | - |
| BR-019 | Invoice number is assigned only when DRAFT transitions to ISSUED | Section 5.5 | REQ-018 | Invoice issue service | Proposed | - |
| BR-020 | Invoice number format uses the configured prefix and padding, for example INV-000001 | Section 5.5 | REQ-018 | Sequence service and database constraints | Proposed | - |
| BR-021 | Concurrent issue operations must produce unique invoice numbers without duplicates | Section 5.5 | REQ-018, NFR-007 | Atomic sequence counter + transaction | Proposed | - |
| BR-022 | A failed issue operation rolls back number assignment, snapshots, totals, stock deduction, and status change | Section 9.4 | REQ-006, REQ-018, NFR-007 | Database transaction | Proposed | - |
| BR-023 | Issued invoices cannot be edited | Section 4.5 | REQ-009 | Service and API lifecycle guard | Proposed | - |
| BR-024 | Cancellation is terminal from ISSUED to CANCELLED and is not repeatable | Section 4.5 | REQ-007, REQ-009 | Lifecycle guard and service | Proposed | - |
| BR-025 | Cancelling an invoice restores stock only for goods items where tracking is enabled | Section 4.4 | REQ-007 | Stock service transaction | Proposed | - |
| BR-026 | Issuing an invoice deducts stock only for goods items where tracking is enabled | Section 4.4 | REQ-006 | Stock service transaction | Proposed | - |
| BR-027 | Negative stock is proposed disabled by default | Section 4.4 | REQ-005, REQ-006 | Stock validation and setting | Proposed | - |
| BR-028 | Services may not perform stock tracking unless an explicit approved override exists | Section 4.2 | REQ-003, REQ-005 | Product validation/service | Proposed | - |
| BR-029 | Delete products with invoice references by soft-delete, preserving historical invoice items | Section 4.2 | REQ-002, REQ-019 | Product service | Proposed | - |
| BR-030 | Seller and customer details are snapshotted when an invoice is issued | Section 6 | REQ-019 | Invoice issue service | Proposed | - |
| BR-031 | Product item name, description, HSN/SAC, unit, rate, additional cost, and tax are snapshotted on invoice items | Section 6 | REQ-019 | Invoice issue service/draft update | Proposed | - |
| BR-032 | Future invoice dates are proposed rejected unless the setting allows it | Section 11 | NFR-016 | Invoice validation | Proposed | - |
| BR-033 | The seller and buyer state names determine same-state CGST/SGST or inter-state IGST | Section 5.3 | REQ-016 | Tax calculator | Proposed | - |
| BR-034 | The HSN/SAC code is optional and must contain only 4-8 digits when present | Section 11 | REQ-003 | Product/invoice validation | Proposed | - |
| BR-035 | GSTIN is optional and must contain exactly 15 characters when present | Section 11 | REQ-004, REQ-012 | Validation | Proposed | - |
| BR-036 | Email, phone, and IFSC values follow the specified format when present | Section 11 | REQ-004, REQ-012 | Validation | Proposed | - |
| BR-037 | Stock movements are append-only and record actor and timestamp | Section 4.4 | REQ-008 | Stock service/database | Proposed | - |
| BR-038 | Cancellation creates stock return movements and does not mutate or delete original sale movements | Section 4.4 | REQ-007, REQ-008 | Stock cancel service | Proposed | - |
| BR-039 | Invoice PDF is regenerated from issued snapshots, never from live customer or company settings | Section 6 | REQ-011, REQ-019 | PDF service | Proposed | - |
| BR-040 | PDF totals appear only on the final page and item-table headers repeat on overflow pages | Section 7 | REQ-020 | PDF template/pagination | Proposed | - |
| BR-041 | PDF fallback logo is DevXNexus text when no valid logo exists | Section 4.6 | REQ-013 | PDF service/template | Proposed | - |
| BR-042 | No legacy seller name or brand may appear in application screens, PDFs, seeds, or configuration | Acceptance requirements | REQ-012, REQ-022 | Seed validation and PDF template review | Proposed | - |

## Reference Calculation

For a single reference invoice:

- VPS Hosting: $12.00 \times (₹929.00 + ₹167.25) = ₹13,155.00$
- Service Charge: $1.00 \times (₹8,000.00 + ₹0.00) = ₹8,000.00$
- Item Total: $₹13,155.00 + ₹8,000.00 = ₹21,155.00$
- Additional Cost: $₹0.00$
- Discount: $₹0.00$
- Total Tax: $₹0.00$
- Grand Total: $₹21,155.00$

## State Transitions

```mermaid
stateDiagram-v2
  [*] --> DRAFT
  DRAFT --> ISSUED: issue succeeds
  ISSUED --> CANCELLED: cancellation succeeds
  ISSUED --> ISSUED: forbidden edit attempt
  CANCELLED --> CANCELLED: repeat cancellation forbidden
```

## Acceptance Invariants

- Invoice number format: `INV-000001`.
- Invoice date format: `DD-MM-YYYY`.
- Item total: `₹ 21,155.00`.
- Grand total: `₹ 21,155.00`.
- Amount words: `Twenty One Thousand One Hundred Fifty Five Rupees Only`.
- Tax words: `Zero Only`.
- Seller and dynamic invoice signatory text use the configured DevXNexus company settings.
