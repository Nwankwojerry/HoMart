import { PrismaNeon } from "@prisma/adapter-neon";
import { PrismaClient } from "../lib/generated/prisma/client";

const connectionString = process.env.DATABASE_URL?.trim();
if (!connectionString) throw new Error("DATABASE_URL is required.");
if (process.env.NODE_ENV === "production") throw new Error("Refusing to seed when NODE_ENV=production.");
if (process.env.HOMART_SEED_ALLOW !== "1") throw new Error("Set HOMART_SEED_ALLOW=1 to explicitly allow synthetic HoMart seed data.");

const parsed = new URL(connectionString);
const dbName = parsed.pathname.replace(/^\//, "");
if (dbName !== "homart") throw new Error(`Refusing seed: database must be homart (found ${dbName || "unknown"}).`);
const branchHint = parsed.hostname;
if (!branchHint.includes("neon.tech") && !["localhost", "127.0.0.1"].includes(branchHint)) {
  throw new Error("Refusing seed: only Neon or local development database hosts are permitted.");
}
if (process.env.HOMART_SEED_TARGET !== "development" && process.env.HOMART_SEED_TARGET !== "test") {
  throw new Error("Set HOMART_SEED_TARGET=development or test; production is not an accepted target.");
}

const adapter = new PrismaNeon({ connectionString });
const prisma = new PrismaClient({ adapter });

const ids = {
  brand: "10000000-0000-4000-8000-000000000001",
  categoryHome: "20000000-0000-4000-8000-000000000001",
  categoryKitchen: "20000000-0000-4000-8000-000000000002",
  product: "30000000-0000-4000-8000-000000000001",
  variant: "40000000-0000-4000-8000-000000000001",
  location: "50000000-0000-4000-8000-000000000001",
  price: "60000000-0000-4000-8000-000000000001",
};

try {
  await prisma.$transaction(async (tx) => {
    await tx.brand.upsert({
      where: { slug: "homart-synthetic-brand" },
      update: { name: "HoMart Demo Brand", description: "Synthetic development-only brand" },
      create: { id: ids.brand, name: "HoMart Demo Brand", slug: "homart-synthetic-brand", description: "Synthetic development-only brand" },
    });
    await tx.category.upsert({
      where: { slug: "homart-demo-home-living" },
      update: { name: "Demo Home & Living", description: "Synthetic demo category" },
      create: { id: ids.categoryHome, name: "Demo Home & Living", slug: "homart-demo-home-living", description: "Synthetic demo category", sortOrder: 900 },
    });
    await tx.category.upsert({
      where: { slug: "homart-demo-kitchen-dining" },
      update: { name: "Demo Kitchen & Dining", description: "Synthetic demo category" },
      create: { id: ids.categoryKitchen, name: "Demo Kitchen & Dining", slug: "homart-demo-kitchen-dining", description: "Synthetic demo category", sortOrder: 901 },
    });
    await tx.product.upsert({
      where: { slug: "homart-demo-storage-box" },
      update: { name: "Demo Storage Box", description: "Synthetic product fixture", status: "ACTIVE", brandId: ids.brand },
      create: { id: ids.product, name: "Demo Storage Box", slug: "homart-demo-storage-box", description: "Synthetic product fixture", status: "ACTIVE", brandId: ids.brand },
    });
    await tx.productCategory.upsert({
      where: { productId_categoryId: { productId: ids.product, categoryId: ids.categoryHome } },
      update: { isPrimary: true },
      create: { productId: ids.product, categoryId: ids.categoryHome, isPrimary: true },
    });
    await tx.productVariant.upsert({
      where: { sku: "HOMART-DEMO-STORAGE-001" },
      update: { variantName: "Demo Storage Box - Medium", status: "ACTIVE" },
      create: { id: ids.variant, productId: ids.product, sku: "HOMART-DEMO-STORAGE-001", variantName: "Demo Storage Box - Medium", status: "ACTIVE" },
    });
    await tx.location.upsert({
      where: { code: "HOMART-DEMO-SHOP" },
      update: { name: "HoMart Demo Shop", city: "Synthetic City", state: "Demo State", isActive: true },
      create: { id: ids.location, name: "HoMart Demo Shop", code: "HOMART-DEMO-SHOP", locationType: "SHOP", city: "Synthetic City", state: "Demo State", countryCode: "NG", isActive: true },
    });
    await tx.variantPrice.upsert({
      where: { id: ids.price },
      update: { amount: "2500.00", currency: "NGN", effectiveFrom: new Date("2026-01-01T00:00:00.000Z"), effectiveUntil: null },
      create: { id: ids.price, variantId: ids.variant, amount: "2500.00", currency: "NGN", effectiveFrom: new Date("2026-01-01T00:00:00.000Z") },
    });
    await tx.inventory.upsert({
      where: { variantId_locationId: { variantId: ids.variant, locationId: ids.location } },
      update: { quantityOnHand: "25.000", quantityReserved: "0.000" },
      create: { variantId: ids.variant, locationId: ids.location, quantityOnHand: "25.000", quantityReserved: "0.000" },
    });
  });
  console.log("HoMart synthetic seed applied idempotently.");
} finally {
  await prisma.$disconnect();
}
