import "dotenv/config";
import { createApp } from "./app.js";
import { env } from "./config/env.js";
import { pool } from "./db/pool.js";

const app = createApp();

async function start(): Promise<void> {
  await pool.query("SELECT 1");
  app.listen(env.PORT, () => {
    console.log(`DevX.Nexus API listening on http://localhost:${env.PORT}`);
  });
}

void start().catch((error: unknown) => {
  const message =
    error instanceof Error ? error.message : "Unknown startup failure";
  console.error(`API startup failed: ${message}`);
  process.exit(1);
});
