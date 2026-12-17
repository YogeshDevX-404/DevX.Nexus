CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id UUID,
  name VARCHAR(150) NOT NULL,
  email VARCHAR(254) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role VARCHAR(10) NOT NULL CHECK (role IN ('ADMIN', 'STAFF')),
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE company_settings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id UUID,
  company_name VARCHAR(200) NOT NULL,
  address TEXT NOT NULL,
  state VARCHAR(100) NOT NULL,
  state_code VARCHAR(2) NOT NULL,
  email VARCHAR(254),
  phone VARCHAR(10),
  iec VARCHAR(20),
  gstin VARCHAR(15),
  bank_account_holder VARCHAR(150),
  bank_account_no VARCHAR(34),
  bank_ifsc VARCHAR(11),
  bank_name_branch VARCHAR(250),
  logo_path VARCHAR(500),
  signature_path VARCHAR(500),
  signatory_name VARCHAR(150),
  invoice_prefix VARCHAR(20) NOT NULL DEFAULT 'INV-',
  invoice_padding SMALLINT NOT NULL DEFAULT 6 CHECK (invoice_padding BETWEEN 1 AND 20),
  declaration_text TEXT NOT NULL,
  negative_stock_allowed BOOLEAN NOT NULL DEFAULT false,
  allow_future_invoice_date BOOLEAN NOT NULL DEFAULT false,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE customers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id UUID,
  name VARCHAR(200) NOT NULL,
  address TEXT NOT NULL,
  state VARCHAR(100) NOT NULL,
  state_code VARCHAR(2) NOT NULL,
  email VARCHAR(254),
  phone VARCHAR(10),
  gstin VARCHAR(15),
  is_deleted BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id UUID,
  name VARCHAR(200) NOT NULL,
  description TEXT,
  type VARCHAR(7) NOT NULL CHECK (type IN ('GOODS', 'SERVICE')),
  hsn_sac VARCHAR(8),
  unit VARCHAR(20) NOT NULL,
  default_rate_paise BIGINT NOT NULL DEFAULT 0 CHECK (default_rate_paise >= 0),
  default_tax_rate SMALLINT NOT NULL DEFAULT 0 CHECK (default_tax_rate IN (0, 5, 12, 18, 28)),
  track_stock BOOLEAN NOT NULL DEFAULT false,
  stock_qty NUMERIC(12,2) NOT NULL DEFAULT 0,
  reorder_level NUMERIC(12,2) NOT NULL DEFAULT 0,
  is_deleted BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE invoices (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id UUID,
  invoice_no VARCHAR(40),
  invoice_date DATE NOT NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'DRAFT' CHECK (status IN ('DRAFT', 'ISSUED', 'CANCELLED')),
  customer_id UUID NOT NULL REFERENCES customers(id),
  customer_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  seller_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  item_total_paise BIGINT NOT NULL DEFAULT 0 CHECK (item_total_paise >= 0),
  additional_cost_paise BIGINT NOT NULL DEFAULT 0 CHECK (additional_cost_paise >= 0),
  discount_paise BIGINT NOT NULL DEFAULT 0 CHECK (discount_paise >= 0),
  total_tax_paise BIGINT NOT NULL DEFAULT 0 CHECK (total_tax_paise >= 0),
  grand_total_paise BIGINT NOT NULL DEFAULT 0 CHECK (grand_total_paise >= 0),
  amount_in_words TEXT,
  tax_in_words TEXT DEFAULT 'Zero Only',
  created_by UUID NOT NULL REFERENCES users(id),
  updated_by UUID REFERENCES users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  issued_at TIMESTAMPTZ,
  cancelled_at TIMESTAMPTZ
);

CREATE UNIQUE INDEX invoices_invoice_no_unique ON invoices(invoice_no) WHERE invoice_no IS NOT NULL;
CREATE INDEX invoices_status_date_idx ON invoices(status, invoice_date DESC);
CREATE INDEX invoices_customer_date_idx ON invoices(customer_id, invoice_date DESC);
CREATE INDEX invoices_created_at_idx ON invoices(created_at DESC);

CREATE TABLE invoice_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  invoice_id UUID NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
  sn INTEGER NOT NULL CHECK (sn > 0),
  product_id UUID REFERENCES products(id),
  item_name VARCHAR(200) NOT NULL,
  description TEXT,
  hsn_sac VARCHAR(8),
  qty NUMERIC(12,2) NOT NULL CHECK (qty > 0),
  unit VARCHAR(20) NOT NULL,
  rate_paise BIGINT NOT NULL CHECK (rate_paise >= 0),
  add_cost_paise BIGINT NOT NULL CHECK (add_cost_paise >= 0),
  tax_rate SMALLINT NOT NULL DEFAULT 0 CHECK (tax_rate IN (0, 5, 12, 18, 28)),
  amount_paise BIGINT NOT NULL CHECK (amount_paise >= 0),
  UNIQUE (invoice_id, sn)
);

CREATE TABLE invoice_tax_lines (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  invoice_id UUID NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
  tax_type VARCHAR(4) NOT NULL CHECK (tax_type IN ('CGST', 'SGST', 'IGST')),
  rate NUMERIC(5,2) NOT NULL,
  taxable_value_paise BIGINT NOT NULL CHECK (taxable_value_paise >= 0),
  tax_amount_paise BIGINT NOT NULL CHECK (tax_amount_paise >= 0),
  UNIQUE (invoice_id, tax_type, rate)
);

CREATE TABLE stock_movements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id UUID,
  product_id UUID NOT NULL REFERENCES products(id),
  change_qty NUMERIC(12,2) NOT NULL,
  reason VARCHAR(20) NOT NULL CHECK (reason IN ('PURCHASE', 'SALE', 'ADJUSTMENT', 'CANCEL_RETURN')),
  ref_invoice_id UUID REFERENCES invoices(id),
  note TEXT,
  created_by UUID NOT NULL REFERENCES users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX stock_movements_product_created_idx ON stock_movements(product_id, created_at DESC);
CREATE INDEX stock_movements_invoice_idx ON stock_movements(ref_invoice_id);

CREATE TABLE sequences (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(50) NOT NULL,
  last_value BIGINT NOT NULL DEFAULT 0 CHECK (last_value >= 0),
  company_id UUID,
  UNIQUE (name)
);

INSERT INTO sequences (name, last_value) VALUES ('invoice', 0);

CREATE INDEX users_email_idx ON users(email);
CREATE INDEX customers_deleted_name_idx ON customers(is_deleted, name);
CREATE INDEX products_deleted_name_idx ON products(is_deleted, name);
CREATE INDEX products_low_stock_idx ON products(track_stock, stock_qty, reorder_level);
