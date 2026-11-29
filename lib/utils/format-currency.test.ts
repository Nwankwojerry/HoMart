import { describe, expect, it } from "vitest";
import { formatNaira } from "./format-currency";

describe("formatNaira", () => {
  it("formats a finite amount as Nigerian Naira", () => {
    expect(formatNaira(1500)).toContain("1,500");
    expect(formatNaira(1500)).toContain("₦");
  });

  it("rejects non-finite values", () => {
    expect(() => formatNaira(Number.NaN)).toThrow(TypeError);
    expect(() => formatNaira(Number.POSITIVE_INFINITY)).toThrow(TypeError);
  });
});
