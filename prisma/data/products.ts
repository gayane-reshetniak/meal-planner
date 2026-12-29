import type { Aisle, Allergen } from "../../src/generated/prisma/client";

export type Product = {
  name: string;
  aliases: string[]; // Polish names, used to recognise typed input
  usda: string; // SR Legacy description to look up
  aisle: Aisle;
  packSizesG: number[]; // approximate: check in a shop
  allergens?: Allergen[];
  perishable?: boolean;
  shelfLifeDays?: number; // conservative estimate
  openedShelfLifeDays?: number;
  gramsPerPiece?: number; // edible part
  gramsPerMl?: number;
  freezable?: boolean;
  isStaple?: boolean;
};

const fresh = (shelfLifeDays: number) => ({ perishable: true, shelfLifeDays });

export const products: Product[] = [
  {
    name: "Feta",
    aliases: ["feta", "ser feta"],
    usda: "Cheese, feta",
    aisle: "DAIRY_EGGS",
    packSizesG: [150, 200],
    allergens: ["MILK"],
    ...fresh(30),
    openedShelfLifeDays: 5,
  },
  {
    name: "Cottage cheese",
    aliases: ["serek wiejski"],
    usda: "Cheese, cottage, lowfat, 2% milkfat",
    aisle: "DAIRY_EGGS",
    packSizesG: [200],
    allergens: ["MILK"],
    ...fresh(14),
    openedShelfLifeDays: 2,
  },
  {
    name: "Greek yogurt",
    aliases: ["jogurt grecki"],
    usda: "Yogurt, Greek, plain, lowfat",
    aisle: "DAIRY_EGGS",
    packSizesG: [150, 400],
    allergens: ["MILK"],
    ...fresh(14),
    openedShelfLifeDays: 3,
  },
  {
    name: "Milk 2%",
    aliases: ["mleko"],
    usda: "Milk, reduced fat, fluid, 2% milkfat, with added vitamin A and vitamin D",
    aisle: "DAIRY_EGGS",
    packSizesG: [1030],
    allergens: ["MILK"],
    gramsPerMl: 1.03,
    ...fresh(7),
    openedShelfLifeDays: 2,
  },
  {
    name: "Egg",
    aliases: ["jajko", "jajka"],
    usda: "Egg, whole, raw, fresh",
    aisle: "DAIRY_EGGS",
    packSizesG: [330, 550],
    allergens: ["EGGS"],
    gramsPerPiece: 55,
    ...fresh(14),
  },
  {
    name: "Salmon",
    aliases: ["łosoś"],
    usda: "Fish, salmon, Atlantic, farmed, raw",
    aisle: "MEAT_FISH",
    packSizesG: [250, 400],
    allergens: ["FISH"],
    ...fresh(2),
    openedShelfLifeDays: 1,
    freezable: true,
  },
  {
    name: "Broccoli",
    aliases: ["brokuł"],
    usda: "Broccoli, raw",
    aisle: "PRODUCE",
    packSizesG: [500],
    ...fresh(5),
    freezable: true,
  },
  {
    name: "Spinach",
    aliases: ["szpinak"],
    usda: "Spinach, raw",
    aisle: "PRODUCE",
    packSizesG: [150, 200],
    ...fresh(4),
    openedShelfLifeDays: 2,
    freezable: true,
  },
  {
    name: "Pumpkin",
    aliases: ["dynia"],
    usda: "Pumpkin, raw",
    aisle: "PRODUCE",
    packSizesG: [1000],
    ...fresh(14),
    openedShelfLifeDays: 4,
    freezable: true,
  },
  {
    name: "Cucumber",
    aliases: ["ogórek"],
    usda: "Cucumber, with peel, raw",
    aisle: "PRODUCE",
    packSizesG: [300],
    gramsPerPiece: 300,
    ...fresh(5),
  },
  {
    name: "Tomato",
    aliases: ["pomidor"],
    usda: "Tomatoes, red, ripe, raw, year round average",
    aisle: "PRODUCE",
    packSizesG: [500],
    gramsPerPiece: 120,
    ...fresh(5),
  },
  {
    name: "Onion",
    aliases: ["cebula"],
    usda: "Onions, raw",
    aisle: "PRODUCE",
    packSizesG: [1000],
    gramsPerPiece: 100,
    ...fresh(21),
  },
  {
    name: "Banana",
    aliases: ["banan"],
    usda: "Bananas, raw",
    aisle: "PRODUCE",
    packSizesG: [600],
    gramsPerPiece: 115,
    ...fresh(5),
  },
  {
    name: "Avocado",
    aliases: ["awokado"],
    usda: "Avocados, raw, all commercial varieties",
    aisle: "PRODUCE",
    packSizesG: [140],
    gramsPerPiece: 140,
    ...fresh(4),
  },
  {
    name: "Chickpeas, canned",
    aliases: ["ciecierzyca"],
    usda: "Chickpeas 'garbanzo beans, bengal gram', mature seeds, canned, drained solids",
    aisle: "DRY_GOODS",
    packSizesG: [240],
  },
  {
    name: "Rice, dry",
    aliases: ["ryż"],
    usda: "Rice, white, long-grain, regular, raw, enriched",
    aisle: "DRY_GOODS",
    packSizesG: [400, 1000],
  },
  {
    name: "Oats",
    aliases: ["płatki owsiane"],
    usda: "Cereals, oats, regular and quick, not fortified, dry",
    aisle: "DRY_GOODS",
    packSizesG: [500],
    allergens: ["GLUTEN"],
  },
  {
    name: "Pasta, dry",
    aliases: ["makaron"],
    usda: "Pasta, dry, enriched",
    aisle: "DRY_GOODS",
    packSizesG: [400, 500],
    allergens: ["GLUTEN"],
  },
  {
    name: "Wheat flour",
    aliases: ["mąka pszenna"],
    usda: "Wheat flour, white, all-purpose, enriched, bleached",
    aisle: "DRY_GOODS",
    packSizesG: [1000],
    allergens: ["GLUTEN"],
  },
  {
    name: "Olive oil",
    aliases: ["oliwa"],
    usda: "Oil, olive, salad or cooking",
    aisle: "DRY_GOODS",
    packSizesG: [455, 910],
    gramsPerMl: 0.91,
    isStaple: true,
  },
];
