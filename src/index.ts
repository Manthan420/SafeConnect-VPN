import { Hono } from "hono";
import { cors } from "hono/cors";
import { Pool } from "pg";
import { parseEnv } from "@neon/env";
import { attachDatabasePool } from "@neon/functions";
import config from "../neon";

const { postgres } = parseEnv(config, ["DATABASE_URL"]);
const pool = new Pool({ connectionString: postgres.databaseUrl, max: 5 });
attachDatabasePool(pool);

const app = new Hono();

app.use("*", cors());

app.get("/", (c) => c.json({ ok: true, service: "safeconnect-servers" }));

app.get("/servers", async (c) => {
  try {
    const { rows } = await pool.query<{
      id: number;
      country: string;
      city: string;
      flag: string;
      ping_ms: number;
      endpoint: string | null;
      api_url: string | null;
    }>(
      `SELECT id, country, city, flag, ping_ms, endpoint, api_url
       FROM servers
       WHERE is_active = true
       ORDER BY id ASC`
    );

    const servers = rows.map((row) => ({
      id: row.id,
      country: row.country,
      city: row.city,
      flag: row.flag,
      ping: String(row.ping_ms),
      endpoint: row.endpoint ?? "",
      apiUrl: row.api_url ?? "",
    }));

    return c.json({ servers });
  } catch (err) {
    console.error("Failed to query servers:", err);
    return c.json({ error: "Failed to load servers" }, 500);
  }
});

export default app;
