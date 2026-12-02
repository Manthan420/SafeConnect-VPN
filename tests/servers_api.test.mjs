import { describe, it, mock, before, afterEach } from "node:test";
import assert from "node:assert/strict";
import { registerHooks } from "node:module";
import { createRequire } from "node:module";

// Resolve extensionless TypeScript imports (e.g. `../neon` in `src/index.ts`).
registerHooks({
  resolve(specifier, context, nextResolve) {
    if (specifier === "../neon" && context.parentURL?.endsWith("/src/index.ts")) {
      return nextResolve("../neon.ts", context);
    }
    return nextResolve(specifier, context);
  },
});

const require = createRequire(import.meta.url);
const pg = require("pg");

let app;

before(async () => {
  process.env.DATABASE_URL ??=
    "postgres://test:test@localhost:5432/safeconnect_test";
  const mod = await import("../src/index.ts");
  app = mod.default;
});

afterEach(() => {
  mock.restoreAll();
});

describe("SafeConnect Servers API", () => {
  it("GET / returns health check payload with CORS headers", async () => {
    const res = await app.request("/");
    assert.equal(res.status, 200);
    assert.equal(res.headers.get("access-control-allow-origin"), "*");

    const body = await res.json();
    assert.deepEqual(body, { ok: true, service: "safeconnect-servers" });
  });

  it("GET /servers returns active servers with ping formatted as string", async () => {
    const queryMock = mock.method(pg.Pool.prototype, "query", async () => ({
      rows: [
        {
          id: 1,
          country: "Canada",
          city: "Toronto (vpn1)",
          flag: "🇨🇦",
          ping_ms: 24,
          endpoint: "20.104.103.148:51820",
          api_url: "http://20.104.103.148:3000",
        },
        {
          id: 2,
          country: "Canada",
          city: "Toronto (vpn2)",
          flag: "🇨🇦",
          ping_ms: 24,
          endpoint: "20.220.221.105:51820",
          api_url: "http://20.220.221.105:3000",
        },
      ],
    }));

    const res = await app.request("/servers");
    assert.equal(res.status, 200);

    const body = await res.json();
    assert.deepEqual(body, {
      servers: [
        {
          id: 1,
          country: "Canada",
          city: "Toronto (vpn1)",
          flag: "🇨🇦",
          ping: "24",
          endpoint: "20.104.103.148:51820",
          apiUrl: "http://20.104.103.148:3000",
        },
        {
          id: 2,
          country: "Canada",
          city: "Toronto (vpn2)",
          flag: "🇨🇦",
          ping: "24",
          endpoint: "20.220.221.105:51820",
          apiUrl: "http://20.220.221.105:3000",
        },
      ],
    });
    assert.equal(queryMock.mock.callCount(), 1);
    const sql = queryMock.mock.calls[0].arguments[0];
    assert.match(sql, /FROM servers/i);
    assert.match(sql, /WHERE is_active = true/i);
  });

  it("GET /servers returns empty array when no active servers exist", async () => {
    mock.method(pg.Pool.prototype, "query", async () => ({ rows: [] }));

    const res = await app.request("/servers");
    assert.equal(res.status, 200);
    assert.deepEqual(await res.json(), { servers: [] });
  });

  it("GET /servers returns 500 when database query fails", async () => {
    mock.method(console, "error", () => {});
    mock.method(pg.Pool.prototype, "query", async () => {
      throw new Error("connection refused");
    });

    const res = await app.request("/servers");
    assert.equal(res.status, 500);
    assert.deepEqual(await res.json(), { error: "Failed to load servers" });
  });
});
