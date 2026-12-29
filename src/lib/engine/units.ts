// Every weight in the app is stored as whole grams.
// This is the only place where other units are converted.

export type Unit = "g" | "kg" | "ml" | "l" | "pcs";

// matches the optional columns of the Ingredient model
export type UnitInfo = {
  gramsPerPiece: number | null;
  gramsPerMl: number | null;
};

export type ConversionResult =
  | { ok: true; grams: number }
  | { ok: false; reason: "invalid_amount" | "too_small" | "no_piece_weight" | "no_density" };

export function toGrams(
  amount: number,
  unit: Unit,
  info: UnitInfo,
): ConversionResult {
  if (!Number.isFinite(amount) || amount <= 0) {
    return { ok: false, reason: "invalid_amount" };
  }

  let grams: number;
  switch (unit) {
    case "g":
      grams = amount;
      break;
    case "kg":
      grams = amount * 1000;
      break;
    case "ml":
    case "l": {
      if (info.gramsPerMl == null) return { ok: false, reason: "no_density" };
      const ml = unit === "l" ? amount * 1000 : amount;
      grams = ml * info.gramsPerMl;
      break;
    }
    case "pcs":
      if (info.gramsPerPiece == null) {
        return { ok: false, reason: "no_piece_weight" };
      }
      grams = amount * info.gramsPerPiece;
      break;
  }

  // Rounding happens only here, at input. Plan calculations keep fractions
  // and round at the very end, so that errors do not add up.
  const rounded = Math.round(grams);
  if (rounded === 0) return { ok: false, reason: "too_small" };
  return { ok: true, grams: rounded };
}
