import pg from "pg";
import { requireDatabaseUrl } from "../config/env.js";

const { Pool } = pg;

export function createPool(testMode = false): pg.Pool {
  return new Pool({
    connectionString: requireDatabaseUrl(testMode),
    max: testMode ? 5 : 10,
  });
}

export const pool = envPool();

function envPool(): pg.Pool {
  const testMode = process.env.NODE_ENV === "test";
  return createPool(testMode);
}
