import { describe, expect, it } from "vitest";
import { validateSeedEnvironment } from "../prisma/seed-safety.mjs";

const validEnv = {
  DATABASE_URL: "postgresql://seed:secret@ep-test.neon.tech/homart?sslmode=require",
  DIRECT_URL: "postgresql://seed:secret@ep-test.neon.tech/homart?sslmode=require",
  NODE_ENV: "development",
  HOMART_SEED_ALLOW: "1",
  HOMART_SEED_TARGET: "test",
  HOMART_SEED_ALLOWED_HOSTS: "ep-test.neon.tech",
};

describe("HoMart seed safety guard", () => {
  it("accepts a fully explicit test-target allowlist", () => {
    expect(() => validateSeedEnvironment(validEnv)).not.toThrow();
  });

  it("refuses production mode", () => {
    expect(() => validateSeedEnvironment({ ...validEnv, NODE_ENV: "production" }))
      .toThrow(/production/);
  });

  it("requires explicit opt-in", () => {
    expect(() => validateSeedEnvironment({ ...validEnv, HOMART_SEED_ALLOW: undefined }))
      .toThrow(/HOMART_SEED_ALLOW/);
  });

  it("requires an explicit dev/test target", () => {
    expect(() => validateSeedEnvironment({ ...validEnv, HOMART_SEED_TARGET: "staging" }))
      .toThrow(/HOMART_SEED_TARGET/);
  });

  it("requires a host allowlist", () => {
    expect(() => validateSeedEnvironment({ ...validEnv, HOMART_SEED_ALLOWED_HOSTS: "" }))
      .toThrow(/HOMART_SEED_ALLOWED_HOSTS/);
  });

  it("rejects a host outside the allowlist", () => {
    expect(() => validateSeedEnvironment({
      ...validEnv,
      DIRECT_URL: "postgresql://seed:secret@production.neon.tech/homart",
    })).toThrow(/not in HOMART_SEED_ALLOWED_HOSTS/);
  });

  it("rejects database names other than homart", () => {
    expect(() => validateSeedEnvironment({
      ...validEnv,
      DATABASE_URL: "postgresql://seed:secret@ep-test.neon.tech/production",
    })).toThrow(/expected database homart/);
  });
});
