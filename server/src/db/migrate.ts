import fs from "node:fs/promises";
import path from "node:path";
import pg from "pg";
import { requireDatabaseUrl } from "../config/env.js";

const { Pool } = pg;
const action = process.argv[2] ?? "status";

async function main(): Promise<void> {
  const testMode = process.env.NODE_ENV === "test";
  const pool = new Pool({ connectionString: requireDatabaseUrl(testMode) });

  try {
    await pool.query(`
      CREATE TABLE IF NOT EXISTS schema_migrations (
        version TEXT PRIMARY KEY,
        applied_at TIMESTAMPTZ NOT NULL DEFAULT now()
      )
    `);

    const migrationDirectory = path.resolve(process.cwd(), "migrations");
    const entries = await fs.readdir(migrationDirectory, {
      withFileTypes: true,
    });
    const versions = entries
      .filter((entry) => entry.isFile() && entry.name.endsWith(".up.sql"))
      .map((entry) => entry.name.replace(/\.up\.sql$/, ""))
      .sort();

    if (action === "status") {
      const applied = await pool.query<{ version: string }>(
        "SELECT version FROM schema_migrations ORDER BY version",
      );
      const appliedVersions = new Set(applied.rows.map((row) => row.version));
      for (const version of versions) {
        console.log(
          `${appliedVersions.has(version) ? "applied" : "pending"} ${version}`,
        );
      }
      return;
    }

    if (action === "down") {
      const latest = await pool.query<{ version: string }>(
        "SELECT version FROM schema_migrations ORDER BY version DESC LIMIT 1",
      );
      const version = latest.rows[0]?.version;
      if (!version) {
        console.log("No migrations to rollback");
        return;
      }
      const downFile = path.join(migrationDirectory, `${version}.down.sql`);
      const sql = await fs.readFile(downFile, "utf8");
      const client = await pool.connect();
      try {
        await client.query("BEGIN");
        await client.query(sql);
        await client.query("DELETE FROM schema_migrations WHERE version = $1", [
          version,
        ]);
        await client.query("COMMIT");
        console.log(`Rolled back ${version}`);
      } catch (error) {
        await client.query("ROLLBACK");
        throw error;
      } finally {
        client.release();
      }
      return;
    }

    if (action !== "up") {
      throw new Error(`Unknown migration action: ${action}`);
    }

    const applied = await pool.query<{ version: string }>(
      "SELECT version FROM schema_migrations",
    );
    const appliedVersions = new Set(applied.rows.map((row) => row.version));

    for (const version of versions) {
      if (appliedVersions.has(version)) continue;
      const sql = await fs.readFile(
        path.join(migrationDirectory, `${version}.up.sql`),
        "utf8",
      );
      const client = await pool.connect();
      try {
        await client.query("BEGIN");
        await client.query(sql);
        await client.query(
          "INSERT INTO schema_migrations (version) VALUES ($1)",
          [version],
        );
        await client.query("COMMIT");
        console.log(`Applied ${version}`);
      } catch (error) {
        await client.query("ROLLBACK");
        throw error;
      } finally {
        client.release();
      }
    }
  } finally {
    await pool.end();
  }
}

void main().catch((error: unknown) => {
  const message =
    error instanceof Error ? error.message : "Unknown migration failure";
  console.error(`Migration failed: ${message}`);
  process.exit(1);
});
