// Downloads nutrition per 100 g from USDA FoodData Central into a JSON file.
// Review the file before seeding.
import "dotenv/config";
import { writeFileSync } from "node:fs";
import { products } from "../prisma/data/products";

type Food = {
  fdcId: number;
  description: string;
  foodNutrients: { nutrientNumber: string; value: number }[];
};

async function main() {
  const key = process.env.USDA_API_KEY;
  if (!key) throw new Error("USDA_API_KEY is missing in .env");

  const result: Record<string, object> = {};
  for (const product of products) {
    const params = new URLSearchParams({
      api_key: key,
      query: product.usda,
      dataType: "SR Legacy",
      pageSize: "25",
    });
    const response = await fetch(`https://api.nal.usda.gov/fdc/v1/foods/search?${params}`);
    if (!response.ok) throw new Error(`USDA ${response.status} for ${product.name}`);
    const { foods } = (await response.json()) as { foods: Food[] };

    const exact = foods.find((f) => f.description.toLowerCase() === product.usda.toLowerCase());
    const food = exact ?? foods[0];
    const value = (n: string) => food?.foodNutrients.find((x) => x.nutrientNumber === n)?.value;
    const [kcal, protein, fat, carbs] = ["208", "203", "204", "205"].map(value);
    if (!food || [kcal, protein, fat, carbs].includes(undefined)) {
      console.log(`MISSING  ${product.name}`);
      continue;
    }
    result[product.name] = { fdcId: food.fdcId, description: food.description, kcal, protein, fat, carbs };
    console.log(`${exact ? "ok     " : "CHECK  "}  ${product.name} -> ${food.description} (${kcal} kcal)`);
  }
  writeFileSync("prisma/data/nutrition.json", JSON.stringify(result, null, 2));
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});
