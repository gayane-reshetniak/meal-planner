/*
  Warnings:

  - You are about to drop the column `tolerancePercent` on the `Household` table. All the data in the column will be lost.
  - You are about to drop the column `planMealId` on the `MealIngredient` table. All the data in the column will be lost.
  - You are about to drop the column `allergens` on the `Member` table. All the data in the column will be lost.
  - You are about to drop the column `name` on the `Member` table. All the data in the column will be lost.
  - You are about to drop the column `planMealId` on the `PantryMovement` table. All the data in the column will be lost.
  - You are about to drop the column `childNote` on the `PlanMeal` table. All the data in the column will be lost.
  - You are about to drop the column `cookedAt` on the `PlanMeal` table. All the data in the column will be lost.
  - You are about to drop the column `daysCovered` on the `PlanMeal` table. All the data in the column will be lost.
  - You are about to drop the column `instructions` on the `PlanMeal` table. All the data in the column will be lost.
  - You are about to drop the column `status` on the `PlanMeal` table. All the data in the column will be lost.
  - You are about to drop the column `title` on the `PlanMeal` table. All the data in the column will be lost.
  - A unique constraint covering the columns `[planId,dayIndex,slot]` on the table `PlanMeal` will be added. If there are existing duplicate values, this will fail.
  - Added the required column `planDishId` to the `MealIngredient` table without a default value. This is not possible if the table is not empty.
  - Added the required column `label` to the `Member` table without a default value. This is not possible if the table is not empty.

*/
-- CreateEnum
CREATE TYPE "DishType" AS ENUM ('MAIN', 'SIDE', 'SALAD', 'VEGETABLES', 'SOUP', 'PORRIDGE', 'SNACK', 'DESSERT');

-- CreateEnum
CREATE TYPE "DishSource" AS ENUM ('RECIPE', 'AI_IDEA', 'MANUAL');

-- CreateEnum
CREATE TYPE "MemberRole" AS ENUM ('ADULT', 'CHILD');

-- CreateEnum
CREATE TYPE "DishStatus" AS ENUM ('PLANNED', 'COOKED', 'SKIPPED');

-- CreateEnum
CREATE TYPE "ConsentKind" AS ENUM ('TERMS');

-- DropForeignKey
ALTER TABLE "MealIngredient" DROP CONSTRAINT "MealIngredient_planMealId_fkey";

-- DropForeignKey
ALTER TABLE "PantryMovement" DROP CONSTRAINT "PantryMovement_packageId_fkey";

-- DropForeignKey
ALTER TABLE "PantryMovement" DROP CONSTRAINT "PantryMovement_planMealId_fkey";

-- DropIndex
DROP INDEX "MealIngredient_planMealId_idx";

-- DropIndex
DROP INDEX "PlanMeal_planId_dayIndex_idx";

-- AlterTable
ALTER TABLE "Household" DROP COLUMN "tolerancePercent",
ADD COLUMN     "expiresAt" TIMESTAMP(3),
ADD COLUMN     "gramTolerancePercent" INTEGER NOT NULL DEFAULT 10,
ADD COLUMN     "macroTolerancePercent" INTEGER NOT NULL DEFAULT 10;

-- AlterTable
ALTER TABLE "Ingredient" ADD COLUMN     "aliases" TEXT[],
ADD COLUMN     "gramsPerMl" DOUBLE PRECISION,
ADD COLUMN     "openedShelfLifeDays" INTEGER;

-- AlterTable
ALTER TABLE "MealIngredient" DROP COLUMN "planMealId",
ADD COLUMN     "planDishId" TEXT NOT NULL;

-- AlterTable
ALTER TABLE "Member" DROP COLUMN "allergens",
DROP COLUMN "name",
ADD COLUMN     "carbsTargetG" INTEGER,
ADD COLUMN     "fatTargetG" INTEGER,
ADD COLUMN     "label" TEXT NOT NULL,
ADD COLUMN     "role" "MemberRole" NOT NULL DEFAULT 'ADULT';

-- AlterTable
ALTER TABLE "Package" ADD COLUMN     "shoppingItemId" TEXT;

-- AlterTable
ALTER TABLE "PantryMovement" DROP COLUMN "planMealId",
ADD COLUMN     "planDishId" TEXT,
ADD COLUMN     "shoppingItemId" TEXT;

-- AlterTable
ALTER TABLE "Plan" ADD COLUMN     "pendingChange" JSONB;

-- AlterTable
ALTER TABLE "PlanMeal" DROP COLUMN "childNote",
DROP COLUMN "cookedAt",
DROP COLUMN "daysCovered",
DROP COLUMN "instructions",
DROP COLUMN "status",
DROP COLUMN "title";

-- DropEnum
DROP TYPE "MealStatus";

-- CreateTable
CREATE TABLE "Consent" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "kind" "ConsentKind" NOT NULL,
    "policyVersion" TEXT NOT NULL,
    "grantedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "revokedAt" TIMESTAMP(3),

    CONSTRAINT "Consent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "HouseholdSlot" (
    "id" TEXT NOT NULL,
    "householdId" TEXT NOT NULL,
    "slot" "MealSlot" NOT NULL,
    "percent" INTEGER NOT NULL,

    CONSTRAINT "HouseholdSlot_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Recipe" (
    "id" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "dishType" "DishType" NOT NULL,
    "slots" "MealSlot"[],
    "baseServings" INTEGER NOT NULL,
    "cookedWeightG" INTEGER,
    "prepMinutes" INTEGER,
    "cookMinutes" INTEGER,
    "instructions" TEXT NOT NULL,
    "freezable" BOOLEAN NOT NULL DEFAULT false,
    "keepsDays" INTEGER,
    "isPremium" BOOLEAN NOT NULL DEFAULT false,
    "sourceUrl" TEXT,
    "kcalPerServing" DOUBLE PRECISION,
    "proteinPerServing" DOUBLE PRECISION,
    "fatPerServing" DOUBLE PRECISION,
    "carbsPerServing" DOUBLE PRECISION,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Recipe_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RecipeIngredient" (
    "id" TEXT NOT NULL,
    "recipeId" TEXT NOT NULL,
    "ingredientId" TEXT NOT NULL,
    "grams" INTEGER NOT NULL,
    "optional" BOOLEAN NOT NULL DEFAULT false,
    "note" TEXT,

    CONSTRAINT "RecipeIngredient_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PlanDish" (
    "id" TEXT NOT NULL,
    "planId" TEXT NOT NULL,
    "source" "DishSource" NOT NULL DEFAULT 'RECIPE',
    "recipeId" TEXT,
    "title" TEXT NOT NULL,
    "dishType" "DishType" NOT NULL,
    "instructions" TEXT,
    "note" TEXT,
    "childNote" TEXT,
    "cookDayIndex" INTEGER NOT NULL,
    "scalePercent" INTEGER NOT NULL DEFAULT 100,
    "portionsMadePercent" INTEGER NOT NULL,
    "cookedWeightG" INTEGER,
    "keepsDays" INTEGER NOT NULL DEFAULT 2,
    "status" "DishStatus" NOT NULL DEFAULT 'PLANNED',
    "cookedAt" TIMESTAMP(3),

    CONSTRAINT "PlanDish_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "MealItem" (
    "id" TEXT NOT NULL,
    "planMealId" TEXT NOT NULL,
    "planDishId" TEXT NOT NULL,

    CONSTRAINT "MealItem_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "MealItemPortion" (
    "mealItemId" TEXT NOT NULL,
    "memberId" TEXT NOT NULL,
    "percent" INTEGER NOT NULL,

    CONSTRAINT "MealItemPortion_pkey" PRIMARY KEY ("mealItemId","memberId")
);

-- CreateIndex
CREATE INDEX "Consent_userId_kind_idx" ON "Consent"("userId", "kind");

-- CreateIndex
CREATE UNIQUE INDEX "HouseholdSlot_householdId_slot_key" ON "HouseholdSlot"("householdId", "slot");

-- CreateIndex
CREATE UNIQUE INDEX "Recipe_slug_key" ON "Recipe"("slug");

-- CreateIndex
CREATE INDEX "RecipeIngredient_recipeId_idx" ON "RecipeIngredient"("recipeId");

-- CreateIndex
CREATE INDEX "RecipeIngredient_ingredientId_idx" ON "RecipeIngredient"("ingredientId");

-- CreateIndex
CREATE INDEX "PlanDish_planId_cookDayIndex_idx" ON "PlanDish"("planId", "cookDayIndex");

-- CreateIndex
CREATE INDEX "MealItem_planDishId_idx" ON "MealItem"("planDishId");

-- CreateIndex
CREATE UNIQUE INDEX "MealItem_planMealId_planDishId_key" ON "MealItem"("planMealId", "planDishId");

-- CreateIndex
CREATE INDEX "Household_expiresAt_idx" ON "Household"("expiresAt");

-- CreateIndex
CREATE INDEX "MealIngredient_planDishId_idx" ON "MealIngredient"("planDishId");

-- CreateIndex
CREATE UNIQUE INDEX "PlanMeal_planId_dayIndex_slot_key" ON "PlanMeal"("planId", "dayIndex", "slot");

-- AddForeignKey
ALTER TABLE "Consent" ADD CONSTRAINT "Consent_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HouseholdSlot" ADD CONSTRAINT "HouseholdSlot_householdId_fkey" FOREIGN KEY ("householdId") REFERENCES "Household"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RecipeIngredient" ADD CONSTRAINT "RecipeIngredient_recipeId_fkey" FOREIGN KEY ("recipeId") REFERENCES "Recipe"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RecipeIngredient" ADD CONSTRAINT "RecipeIngredient_ingredientId_fkey" FOREIGN KEY ("ingredientId") REFERENCES "Ingredient"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Package" ADD CONSTRAINT "Package_shoppingItemId_fkey" FOREIGN KEY ("shoppingItemId") REFERENCES "ShoppingItem"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PantryMovement" ADD CONSTRAINT "PantryMovement_packageId_fkey" FOREIGN KEY ("packageId") REFERENCES "Package"("id") ON DELETE NO ACTION ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PantryMovement" ADD CONSTRAINT "PantryMovement_planDishId_fkey" FOREIGN KEY ("planDishId") REFERENCES "PlanDish"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PantryMovement" ADD CONSTRAINT "PantryMovement_shoppingItemId_fkey" FOREIGN KEY ("shoppingItemId") REFERENCES "ShoppingItem"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PlanDish" ADD CONSTRAINT "PlanDish_planId_fkey" FOREIGN KEY ("planId") REFERENCES "Plan"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PlanDish" ADD CONSTRAINT "PlanDish_recipeId_fkey" FOREIGN KEY ("recipeId") REFERENCES "Recipe"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "MealItem" ADD CONSTRAINT "MealItem_planMealId_fkey" FOREIGN KEY ("planMealId") REFERENCES "PlanMeal"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "MealItem" ADD CONSTRAINT "MealItem_planDishId_fkey" FOREIGN KEY ("planDishId") REFERENCES "PlanDish"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "MealItemPortion" ADD CONSTRAINT "MealItemPortion_mealItemId_fkey" FOREIGN KEY ("mealItemId") REFERENCES "MealItem"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "MealItemPortion" ADD CONSTRAINT "MealItemPortion_memberId_fkey" FOREIGN KEY ("memberId") REFERENCES "Member"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "MealIngredient" ADD CONSTRAINT "MealIngredient_planDishId_fkey" FOREIGN KEY ("planDishId") REFERENCES "PlanDish"("id") ON DELETE CASCADE ON UPDATE CASCADE;


-- Append to the end of the generated migration.sql (NULL values pass a CHECK)
ALTER TABLE "Household" ADD CONSTRAINT "Household_batchDays_check" CHECK ("batchDays" > 0);
ALTER TABLE "Household" ADD CONSTRAINT "Household_gramTolerancePercent_check" CHECK ("gramTolerancePercent" BETWEEN 0 AND 100);
ALTER TABLE "Household" ADD CONSTRAINT "Household_macroTolerancePercent_check" CHECK ("macroTolerancePercent" BETWEEN 0 AND 100);
ALTER TABLE "HouseholdSlot" ADD CONSTRAINT "HouseholdSlot_percent_check" CHECK ("percent" BETWEEN 1 AND 100);
ALTER TABLE "Member" ADD CONSTRAINT "Member_portionPercent_check" CHECK ("portionPercent" > 0);
ALTER TABLE "Member" ADD CONSTRAINT "Member_kcalTarget_check" CHECK ("kcalTarget" > 0);
ALTER TABLE "Member" ADD CONSTRAINT "Member_proteinTargetG_check" CHECK ("proteinTargetG" >= 0);
ALTER TABLE "Member" ADD CONSTRAINT "Member_fatTargetG_check" CHECK ("fatTargetG" >= 0);
ALTER TABLE "Member" ADD CONSTRAINT "Member_carbsTargetG_check" CHECK ("carbsTargetG" >= 0);
ALTER TABLE "Recipe" ADD CONSTRAINT "Recipe_baseServings_check" CHECK ("baseServings" > 0);
ALTER TABLE "RecipeIngredient" ADD CONSTRAINT "RecipeIngredient_grams_check" CHECK ("grams" > 0);
ALTER TABLE "Package" ADD CONSTRAINT "Package_initialGrams_check" CHECK ("initialGrams" > 0);
ALTER TABLE "PantryMovement" ADD CONSTRAINT "PantryMovement_grams_check" CHECK ("grams" <> 0);
ALTER TABLE "Plan" ADD CONSTRAINT "Plan_days_check" CHECK ("days" BETWEEN 3 AND 7);
ALTER TABLE "PlanDish" ADD CONSTRAINT "PlanDish_cookDayIndex_check" CHECK ("cookDayIndex" >= 0);
ALTER TABLE "PlanDish" ADD CONSTRAINT "PlanDish_scalePercent_check" CHECK ("scalePercent" > 0);
ALTER TABLE "PlanDish" ADD CONSTRAINT "PlanDish_portionsMadePercent_check" CHECK ("portionsMadePercent" > 0);
ALTER TABLE "PlanDish" ADD CONSTRAINT "PlanDish_keepsDays_check" CHECK ("keepsDays" > 0);
ALTER TABLE "PlanMeal" ADD CONSTRAINT "PlanMeal_dayIndex_check" CHECK ("dayIndex" >= 0);
ALTER TABLE "MealItemPortion" ADD CONSTRAINT "MealItemPortion_percent_check" CHECK ("percent" > 0);
ALTER TABLE "MealIngredient" ADD CONSTRAINT "MealIngredient_grams_check" CHECK ("grams" > 0);
ALTER TABLE "ShoppingItem" ADD CONSTRAINT "ShoppingItem_packSizeG_check" CHECK ("packSizeG" > 0);
ALTER TABLE "ShoppingItem" ADD CONSTRAINT "ShoppingItem_packCount_check" CHECK ("packCount" > 0);
