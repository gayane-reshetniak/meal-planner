import { describe, expect, it } from "vitest";
import { checkPackages } from "../packages";

const feta = [{ id: "feta", availableGrams: 200 }];
const use = (grams: number, packageId: string | null = "feta") => ({
  packageId,
  grams,
});

describe("P1: packs", () => {
  it("allows using the whole pack", () => {
    expect(checkPackages(feta, [use(200)])).toEqual([]);
  });

  it("adds up several dishes that share a pack", () => {
    expect(checkPackages(feta, [use(120), use(90)])).toEqual([
      { packageId: "feta", usedGrams: 210, availableGrams: 200 },
    ]);
  });

  it("reports a pack that does not exist", () => {
    expect(checkPackages(feta, [use(10, "ghost")])).toEqual([
      { packageId: "ghost", usedGrams: 10, availableGrams: 0 },
    ]);
  });

  it("ignores bulk products", () => {
    expect(checkPackages(feta, [use(5000, null)])).toEqual([]);
  });
});
