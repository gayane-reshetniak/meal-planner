import { describe, expect, it } from "vitest";
import { toGrams } from "../units";

const none = { gramsPerPiece: null, gramsPerMl: null };

describe("toGrams", () => {
  it("converts kilograms to whole grams", () => {
    expect(toGrams(1.5, "kg", none)).toEqual({ ok: true, grams: 1500 });
  });

  it("converts pieces using the ingredient's piece weight", () => {
    const egg = { gramsPerPiece: 55, gramsPerMl: null };
    expect(toGrams(3, "pcs", egg)).toEqual({ ok: true, grams: 165 });
  });

  it("converts litres using density", () => {
    const milk = { gramsPerPiece: null, gramsPerMl: 1.03 };
    expect(toGrams(0.5, "l", milk)).toEqual({ ok: true, grams: 515 });
  });

  it("does not guess a missing piece weight or density", () => {
    expect(toGrams(2, "pcs", none)).toEqual({
      ok: false,
      reason: "no_piece_weight",
    });
    expect(toGrams(200, "ml", none)).toEqual({
      ok: false,
      reason: "no_density",
    });
  });

  it("rejects zero, negative and NaN", () => {
    for (const amount of [0, -5, Number.NaN]) {
      expect(toGrams(amount, "g", none)).toEqual({
        ok: false,
        reason: "invalid_amount",
      });
    }
  });

  it("says when an amount rounds to nothing", () => {
    expect(toGrams(0.4, "g", none)).toEqual({ ok: false, reason: "too_small" });
  });

  it("rounds half a gram up", () => {
    expect(toGrams(2.5, "g", none)).toEqual({ ok: true, grams: 3 });
  });

  it("treats undefined like a missing value", () => {
    const broken = {} as typeof none;
    expect(toGrams(2, "pcs", broken)).toEqual({
      ok: false,
      reason: "no_piece_weight",
    });
    expect(toGrams(2, "ml", broken)).toEqual({
      ok: false,
      reason: "no_density",
    });
  });
});
