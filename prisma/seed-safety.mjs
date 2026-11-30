import { URL } from "node:url";

export function validateSeedEnvironment(env = process.env) {
  const databaseUrl = env.DATABASE_URL?.trim();
  const directUrl = env.DIRECT_URL?.trim();

  if (!databaseUrl || !directUrl) {
    throw new Error("Both DATABASE_URL and DIRECT_URL are required.");
  }
  if (env.NODE_ENV === "production") {
    throw new Error("Refusing to seed when NODE_ENV=production.");
  }
  if (env.HOMART_SEED_ALLOW !== "1") {
    throw new Error("Set HOMART_SEED_ALLOW=1 to explicitly opt into synthetic seed data.");
  }
  if (!["development", "test"].includes(env.HOMART_SEED_TARGET ?? "")) {
    throw new Error("HOMART_SEED_TARGET must be development or test.");
  }

  const allowedHosts = new Set(
    (env.HOMART_SEED_ALLOWED_HOSTS ?? "")
      .split(",")
      .map((host) => host.trim().toLowerCase())
      .filter(Boolean),
  );
  if (allowedHosts.size === 0) {
    throw new Error("Set HOMART_SEED_ALLOWED_HOSTS to an explicit comma-separated host allowlist.");
  }

  for (const value of [databaseUrl, directUrl]) {
    let parsed;
    try {
      parsed = new URL(value);
    } catch {
      throw new Error("Refusing seed: database URLs must be valid PostgreSQL URLs.");
    }
    if (!["postgres:", "postgresql:"].includes(parsed.protocol)) {
      throw new Error("Refusing seed: URLs must use the PostgreSQL protocol.");
    }
    const dbName = parsed.pathname.replace(/^\//, "");
    if (dbName !== "homart") {
      throw new Error(`Refusing seed: expected database homart, got ${dbName || "unknown"}.`);
    }
    if (!allowedHosts.has(parsed.hostname.toLowerCase())) {
      throw new Error(`Refusing seed: host ${parsed.hostname} is not in HOMART_SEED_ALLOWED_HOSTS.`);
    }
  }
}
