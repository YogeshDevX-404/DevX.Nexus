import pg from "pg";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { requireDatabaseUrl } from "../src/config/env.js";

process.env.NODE_ENV = "test";

const pool = new pg.Pool({ connectionString: requireDatabaseUrl(true) });

beforeAll(async () => {
  await pool.query(
    "TRUNCATE TABLE stock_movements, invoice_tax_lines, invoice_items, invoices, customers, users RESTART IDENTITY CASCADE",
  );
});

afterAll(async () => {
  await pool.query(
    "TRUNCATE TABLE stock_movements, invoice_tax_lines, invoice_items, invoices, customers, users RESTART IDENTITY CASCADE",
  );
  await pool.end();
});

describe("Database integrity", () => {
  it("rejects duplicate issued invoice numbers", async () => {
    const user = await pool.query<{ id: string }>(`
      INSERT INTO users (name, email, password_hash, role)
      VALUES ('Test Admin', 'admin@devxnexus.test', 'test-hash', 'ADMIN')
      RETURNING id
    `);
    const customer = await pool.query<{ id: string }>(`
      INSERT INTO customers (name, address, state, state_code)
      VALUES ('Test Buyer', 'Test Address', 'Maharashtra', '27')
      RETURNING id
    `);

    await pool.query(
      `INSERT INTO invoices (invoice_no, invoice_date, status, customer_id, created_by)
       VALUES ('INV-000001', CURRENT_DATE, 'ISSUED', $1, $2)`,
      [customer.rows[0].id, user.rows[0].id],
    );

    await expect(
      pool.query(
        `INSERT INTO invoices (invoice_no, invoice_date, status, customer_id, created_by)
       VALUES ('INV-000001', CURRENT_DATE, 'ISSUED', $1, $2)`,
        [customer.rows[0].id, user.rows[0].id],
      ),
    ).rejects.toMatchObject({ code: "23505" });
  });

  it("rejects an invoice with a missing customer", async () => {
    const user = await pool.query<{ id: string }>(`
      INSERT INTO users (name, email, password_hash, role)
      VALUES ('Test Staff', 'staff@devxnexus.test', 'test-hash', 'STAFF')
      RETURNING id
    `);

    await expect(
      pool.query(
        `INSERT INTO invoices (invoice_date, status, customer_id, created_by)
       VALUES (CURRENT_DATE, 'DRAFT', '00000000-0000-0000-0000-000000000000', $1)`,
        [user.rows[0].id],
      ),
    ).rejects.toMatchObject({ code: "23503" });
  });
});
