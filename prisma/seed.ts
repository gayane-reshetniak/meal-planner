import "dotenv/config";
import { PrismaNeon } from "@prisma/adapter-neon";
import { PrismaClient } from "../src/generated/prisma/client";
import nutrition from "./data/nutrition.json";
import { products } from "./data/products";

const prisma = new PrismaClient({
  adapter: new PrismaNeon({ connectionString: process.env.DATABASE_URL_UNPOOLED }),
});

type Nutrition = { fdcId: number; kcal: number; protein: number; fat: number; carbs: number };

async function main() {
  const table: Record<string, Nutrition | undefined> = nutrition;
  let saved = 0;
  for (const { usda, ...product } of products) {
    const n = table[product.name];
    if (!n) {
      console.log(`skipped, no nutrition: ${product.name}`);
      continue;
    }
    const data = {
      ...product,
      kcalPer100g: n.kcal,
      proteinPer100g: n.protein,
      fatPer100g: n.fat,
      carbsPer100g: n.carbs,
      source: `usda:${n.fdcId}`,
    };
    // upsert: running the seed twice does not create duplicates
    await prisma.ingredient.upsert({ where: { name: product.name }, create: data, update: data });
    saved++;
  }
  console.log(`saved ${saved} of ${products.length}`);
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
