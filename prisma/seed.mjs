import { spawn } from "node:child_process";
import { URL } from "node:url";

const connectionString = process.env.DATABASE_URL?.trim();
const directUrl = process.env.DIRECT_URL?.trim();
if (!connectionString || !directUrl) throw new Error("Both DATABASE_URL and DIRECT_URL are required.");
if (process.env.NODE_ENV === "production") throw new Error("Refusing to seed when NODE_ENV=production.");
if (process.env.HOMART_SEED_ALLOW !== "1") throw new Error("Set HOMART_SEED_ALLOW=1 to explicitly opt into synthetic seed data.");
if (!["development", "test"].includes(process.env.HOMART_SEED_TARGET ?? "")) throw new Error("HOMART_SEED_TARGET must be development or test.");

for (const value of [connectionString, directUrl]) {
  const parsed = new URL(value);
  const dbName = parsed.pathname.replace(/^\//, "");
  if (dbName !== "homart") throw new Error(`Refusing seed: expected database homart, got ${dbName || "unknown"}.`);
  if (!parsed.hostname.includes("neon.tech") && !["localhost", "127.0.0.1"].includes(parsed.hostname)) {
    throw new Error("Refusing seed: host must be Neon or local.");
  }
}
const child = spawn("npx", ["prisma", "db", "execute", "--file", "prisma/seed.sql"], { stdio: "inherit", shell: process.platform === "win32" });
child.on("error", (error) => { console.error(error); process.exitCode = 1; });
child.on("exit", (code) => { process.exitCode = code ?? 1; });
