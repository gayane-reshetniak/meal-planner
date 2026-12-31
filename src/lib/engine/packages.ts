// Rule P1: the plan must not use more from a pack than is left in it.
// No tolerance here: you cannot cook 220 g from a 200 g pack.

export type PackageStock = {
  id: string;
  availableGrams: number; // ledger sum minus reservations
};

export type PackageUsage = {
  packageId: string | null; // null: bulk product, checked elsewhere
  grams: number;
};

export type PackageViolation = {
  packageId: string;
  usedGrams: number;
  availableGrams: number;
};

export function checkPackages(
  stock: PackageStock[],
  usages: PackageUsage[],
): PackageViolation[] {
  // several dishes can use one pack, so add them up first
  const used = new Map<string, number>();
  for (const { packageId, grams } of usages) {
    if (packageId === null) continue;
    used.set(packageId, (used.get(packageId) ?? 0) + grams);
  }

  const available = new Map(stock.map((p) => [p.id, p.availableGrams]));
  const violations: PackageViolation[] = [];
  for (const [packageId, usedGrams] of used) {
    // an unknown pack has nothing in it
    const availableGrams = available.get(packageId) ?? 0;
    if (usedGrams > availableGrams) {
      violations.push({ packageId, usedGrams, availableGrams });
    }
  }
  return violations;
}
