-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "customer_status" AS ENUM ('ACTIVE', 'INACTIVE', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "staff_status" AS ENUM ('INVITED', 'ACTIVE', 'SUSPENDED', 'TERMINATED');

-- CreateEnum
CREATE TYPE "product_status" AS ENUM ('DRAFT', 'ACTIVE', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "product_variant_status" AS ENUM ('ACTIVE', 'INACTIVE', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "barcode_type" AS ENUM ('EAN_8', 'EAN_13', 'UPC_A', 'UPC_E', 'CODE_128', 'QR', 'OTHER');

-- CreateEnum
CREATE TYPE "attribute_data_type" AS ENUM ('TEXT', 'NUMBER', 'BOOLEAN');

-- CreateEnum
CREATE TYPE "location_type" AS ENUM ('SHOP', 'WAREHOUSE');

-- CreateEnum
CREATE TYPE "stock_movement_type" AS ENUM ('RECEIPT', 'ONLINE_SALE', 'POS_SALE', 'CUSTOMER_RETURN', 'ADJUSTMENT', 'DAMAGE', 'TRANSFER_OUT', 'TRANSFER_IN', 'TRANSFER_DAMAGE');

-- CreateEnum
CREATE TYPE "stock_movement_source_type" AS ENUM ('GOODS_RECEIPT_ITEM', 'ORDER_ITEM', 'POS_SALE_ITEM', 'RETURN_ITEM', 'STOCK_TRANSFER_ITEM', 'ADJUSTMENT', 'OPENING_BALANCE');

-- CreateEnum
CREATE TYPE "stock_reservation_status" AS ENUM ('ACTIVE', 'RELEASED', 'CONSUMED', 'EXPIRED');

-- CreateEnum
CREATE TYPE "cart_status" AS ENUM ('ACTIVE', 'CONVERTED', 'ABANDONED', 'EXPIRED');

-- CreateEnum
CREATE TYPE "order_status_domain" AS ENUM ('ORDER', 'PAYMENT', 'FULFILMENT');

-- CreateTable
CREATE TABLE "customers" (
    "id" UUID NOT NULL,
    "user_id" VARCHAR(255),
    "first_name" VARCHAR(100) NOT NULL,
    "last_name" VARCHAR(100) NOT NULL,
    "email" VARCHAR(320),
    "phone" VARCHAR(32),
    "status" "customer_status" NOT NULL DEFAULT 'ACTIVE',
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "customers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "customer_addresses" (
    "id" UUID NOT NULL,
    "customer_id" UUID NOT NULL,
    "label" VARCHAR(80),
    "recipient_name" VARCHAR(200) NOT NULL,
    "phone" VARCHAR(32) NOT NULL,
    "address_line_1" VARCHAR(255) NOT NULL,
    "address_line_2" VARCHAR(255),
    "city" VARCHAR(120) NOT NULL,
    "state" VARCHAR(120) NOT NULL,
    "postal_code" VARCHAR(24),
    "country_code" CHAR(2) NOT NULL DEFAULT 'NG',
    "landmark" VARCHAR(255),
    "is_default" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "customer_addresses_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "staff_users" (
    "id" UUID NOT NULL,
    "user_id" VARCHAR(255) NOT NULL,
    "first_name" VARCHAR(100) NOT NULL,
    "last_name" VARCHAR(100) NOT NULL,
    "email" VARCHAR(320) NOT NULL,
    "phone" VARCHAR(32),
    "employee_code" VARCHAR(40) NOT NULL,
    "status" "staff_status" NOT NULL DEFAULT 'INVITED',
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "staff_users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "roles" (
    "id" UUID NOT NULL,
    "name" VARCHAR(80) NOT NULL,
    "description" VARCHAR(500),
    "is_system_role" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "roles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "permissions" (
    "id" UUID NOT NULL,
    "key" VARCHAR(120) NOT NULL,
    "description" VARCHAR(500),
    "module" VARCHAR(80) NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "permissions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "role_permissions" (
    "role_id" UUID NOT NULL,
    "permission_id" UUID NOT NULL,

    CONSTRAINT "role_permissions_pkey" PRIMARY KEY ("role_id","permission_id")
);

-- CreateTable
CREATE TABLE "staff_role_assignments" (
    "id" UUID NOT NULL,
    "staff_user_id" UUID NOT NULL,
    "role_id" UUID NOT NULL,
    "location_id" UUID,
    "assigned_by_user_id" VARCHAR(255),
    "assigned_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMPTZ(6),

    CONSTRAINT "staff_role_assignments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "brands" (
    "id" UUID NOT NULL,
    "name" VARCHAR(160) NOT NULL,
    "slug" VARCHAR(180) NOT NULL,
    "description" TEXT,
    "logo_reference" VARCHAR(1024),
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "brands_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "categories" (
    "id" UUID NOT NULL,
    "name" VARCHAR(160) NOT NULL,
    "slug" VARCHAR(180) NOT NULL,
    "description" TEXT,
    "parent_id" UUID,
    "image_reference" VARCHAR(1024),
    "sort_order" INTEGER NOT NULL DEFAULT 0,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "categories_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "products" (
    "id" UUID NOT NULL,
    "name" VARCHAR(240) NOT NULL,
    "slug" VARCHAR(260) NOT NULL,
    "description" TEXT,
    "brand_id" UUID,
    "status" "product_status" NOT NULL DEFAULT 'DRAFT',
    "created_by_user_id" VARCHAR(255),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "products_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "product_categories" (
    "product_id" UUID NOT NULL,
    "category_id" UUID NOT NULL,
    "is_primary" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "product_categories_pkey" PRIMARY KEY ("product_id","category_id")
);

-- CreateTable
CREATE TABLE "product_variants" (
    "id" UUID NOT NULL,
    "product_id" UUID NOT NULL,
    "sku" VARCHAR(80) NOT NULL,
    "variant_name" VARCHAR(160) NOT NULL,
    "weight_grams" INTEGER,
    "length_mm" INTEGER,
    "width_mm" INTEGER,
    "height_mm" INTEGER,
    "status" "product_variant_status" NOT NULL DEFAULT 'ACTIVE',
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "product_variants_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "product_barcodes" (
    "id" UUID NOT NULL,
    "variant_id" UUID NOT NULL,
    "barcode" VARCHAR(128) NOT NULL,
    "barcode_type" "barcode_type" NOT NULL DEFAULT 'OTHER',
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "product_barcodes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "attributes" (
    "id" UUID NOT NULL,
    "name" VARCHAR(120) NOT NULL,
    "data_type" "attribute_data_type" NOT NULL,
    "unit" VARCHAR(40),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "attributes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "product_attribute_values" (
    "product_id" UUID NOT NULL,
    "attribute_id" UUID NOT NULL,
    "value" TEXT NOT NULL,

    CONSTRAINT "product_attribute_values_pkey" PRIMARY KEY ("product_id","attribute_id")
);

-- CreateTable
CREATE TABLE "variant_attribute_values" (
    "variant_id" UUID NOT NULL,
    "attribute_id" UUID NOT NULL,
    "value" TEXT NOT NULL,

    CONSTRAINT "variant_attribute_values_pkey" PRIMARY KEY ("variant_id","attribute_id")
);

-- CreateTable
CREATE TABLE "product_images" (
    "id" UUID NOT NULL,
    "product_id" UUID NOT NULL,
    "variant_id" UUID,
    "storage_key" VARCHAR(1024) NOT NULL,
    "alt_text" VARCHAR(300),
    "sort_order" INTEGER NOT NULL DEFAULT 0,
    "is_primary" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "product_images_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "variant_prices" (
    "id" UUID NOT NULL,
    "variant_id" UUID NOT NULL,
    "amount" DECIMAL(14,2) NOT NULL,
    "currency" CHAR(3) NOT NULL DEFAULT 'NGN',
    "effective_from" TIMESTAMPTZ(6) NOT NULL,
    "effective_until" TIMESTAMPTZ(6),
    "created_by_user_id" VARCHAR(255),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "variant_prices_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "locations" (
    "id" UUID NOT NULL,
    "name" VARCHAR(160) NOT NULL,
    "code" VARCHAR(40) NOT NULL,
    "location_type" "location_type" NOT NULL DEFAULT 'SHOP',
    "address_line_1" VARCHAR(255),
    "address_line_2" VARCHAR(255),
    "city" VARCHAR(120),
    "state" VARCHAR(120),
    "postal_code" VARCHAR(24),
    "country_code" CHAR(2) NOT NULL DEFAULT 'NG',
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "locations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "inventory" (
    "id" UUID NOT NULL,
    "variant_id" UUID NOT NULL,
    "location_id" UUID NOT NULL,
    "quantity_on_hand" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "quantity_reserved" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "inventory_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "stock_movements" (
    "id" UUID NOT NULL,
    "variant_id" UUID NOT NULL,
    "location_id" UUID NOT NULL,
    "movement_type" "stock_movement_type" NOT NULL,
    "quantity_change" DECIMAL(14,3) NOT NULL,
    "source_type" "stock_movement_source_type" NOT NULL,
    "goods_receipt_item_id" UUID,
    "order_item_id" UUID,
    "pos_sale_item_id" UUID,
    "return_item_id" UUID,
    "stock_transfer_item_id" UUID,
    "reason" VARCHAR(500),
    "performed_by_staff_id" UUID,
    "performed_by_user_id" VARCHAR(255),
    "idempotency_key_hash" VARCHAR(128),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "stock_movements_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "stock_reservations" (
    "id" UUID NOT NULL,
    "variant_id" UUID NOT NULL,
    "location_id" UUID NOT NULL,
    "order_id" UUID NOT NULL,
    "quantity" DECIMAL(14,3) NOT NULL,
    "status" "stock_reservation_status" NOT NULL DEFAULT 'ACTIVE',
    "expires_at" TIMESTAMPTZ(6),
    "idempotency_key_hash" VARCHAR(128),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "stock_reservations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "carts" (
    "id" UUID NOT NULL,
    "customer_id" UUID,
    "guest_session_token_hash" VARCHAR(128),
    "status" "cart_status" NOT NULL DEFAULT 'ACTIVE',
    "expires_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "carts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cart_items" (
    "id" UUID NOT NULL,
    "cart_id" UUID NOT NULL,
    "variant_id" UUID NOT NULL,
    "quantity" DECIMAL(14,3) NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "cart_items_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "orders" (
    "id" UUID NOT NULL,
    "order_number" VARCHAR(48) NOT NULL,
    "cart_id" UUID,
    "customer_id" UUID,
    "channel" VARCHAR(20) NOT NULL DEFAULT 'ONLINE',
    "order_status" VARCHAR(40) NOT NULL DEFAULT 'PENDING',
    "payment_status" VARCHAR(40) NOT NULL DEFAULT 'PENDING',
    "fulfilment_status" VARCHAR(40) NOT NULL DEFAULT 'PENDING',
    "subtotal" DECIMAL(14,2) NOT NULL,
    "discount_total" DECIMAL(14,2) NOT NULL DEFAULT 0,
    "delivery_fee" DECIMAL(14,2) NOT NULL DEFAULT 0,
    "tax_total" DECIMAL(14,2) NOT NULL DEFAULT 0,
    "grand_total" DECIMAL(14,2) NOT NULL,
    "currency" CHAR(3) NOT NULL DEFAULT 'NGN',
    "customer_name_snapshot" VARCHAR(200) NOT NULL,
    "customer_phone_snapshot" VARCHAR(32) NOT NULL,
    "customer_email_snapshot" VARCHAR(320),
    "delivery_recipient_name" VARCHAR(200) NOT NULL,
    "delivery_phone" VARCHAR(32) NOT NULL,
    "delivery_address_line_1" VARCHAR(255) NOT NULL,
    "delivery_address_line_2" VARCHAR(255),
    "delivery_city" VARCHAR(120) NOT NULL,
    "delivery_state" VARCHAR(120) NOT NULL,
    "delivery_postal_code" VARCHAR(24),
    "delivery_country_code" CHAR(2) NOT NULL DEFAULT 'NG',
    "delivery_landmark" VARCHAR(255),
    "customer_note" TEXT,
    "checkout_idempotency_key_hash" VARCHAR(128),
    "placed_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "orders_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "order_items" (
    "id" UUID NOT NULL,
    "order_id" UUID NOT NULL,
    "variant_id" UUID,
    "product_name_snapshot" VARCHAR(240) NOT NULL,
    "variant_name_snapshot" VARCHAR(160) NOT NULL,
    "sku_snapshot" VARCHAR(80) NOT NULL,
    "quantity" DECIMAL(14,3) NOT NULL,
    "unit_price" DECIMAL(14,2) NOT NULL,
    "discount_amount" DECIMAL(14,2) NOT NULL DEFAULT 0,
    "tax_amount" DECIMAL(14,2) NOT NULL DEFAULT 0,
    "line_total" DECIMAL(14,2) NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "order_items_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "order_status_history" (
    "id" UUID NOT NULL,
    "order_id" UUID NOT NULL,
    "status_domain" "order_status_domain" NOT NULL,
    "old_status" VARCHAR(40),
    "new_status" VARCHAR(40) NOT NULL,
    "changed_by_user_id" VARCHAR(255),
    "reason" VARCHAR(500),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "order_status_history_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "customers_user_id_key" ON "customers"("user_id");

-- CreateIndex
CREATE INDEX "customers_email_idx" ON "customers"("email");

-- CreateIndex
CREATE INDEX "customers_phone_idx" ON "customers"("phone");

-- CreateIndex
CREATE INDEX "customer_addresses_customer_id_is_default_idx" ON "customer_addresses"("customer_id", "is_default");

-- CreateIndex
CREATE UNIQUE INDEX "staff_users_user_id_key" ON "staff_users"("user_id");

-- CreateIndex
CREATE UNIQUE INDEX "staff_users_email_key" ON "staff_users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "staff_users_employee_code_key" ON "staff_users"("employee_code");

-- CreateIndex
CREATE INDEX "staff_users_status_idx" ON "staff_users"("status");

-- CreateIndex
CREATE UNIQUE INDEX "roles_name_key" ON "roles"("name");

-- CreateIndex
CREATE UNIQUE INDEX "permissions_key_key" ON "permissions"("key");

-- CreateIndex
CREATE INDEX "permissions_module_idx" ON "permissions"("module");

-- CreateIndex
CREATE INDEX "role_permissions_permission_id_idx" ON "role_permissions"("permission_id");

-- CreateIndex
CREATE INDEX "staff_role_assignments_staff_user_id_role_id_idx" ON "staff_role_assignments"("staff_user_id", "role_id");

-- CreateIndex
CREATE INDEX "staff_role_assignments_location_id_idx" ON "staff_role_assignments"("location_id");

-- CreateIndex
CREATE INDEX "staff_role_assignments_expires_at_idx" ON "staff_role_assignments"("expires_at");

-- CreateIndex
CREATE UNIQUE INDEX "brands_slug_key" ON "brands"("slug");

-- CreateIndex
CREATE INDEX "brands_is_active_name_idx" ON "brands"("is_active", "name");

-- CreateIndex
CREATE UNIQUE INDEX "categories_slug_key" ON "categories"("slug");

-- CreateIndex
CREATE INDEX "categories_parent_id_sort_order_idx" ON "categories"("parent_id", "sort_order");

-- CreateIndex
CREATE INDEX "categories_is_active_sort_order_idx" ON "categories"("is_active", "sort_order");

-- CreateIndex
CREATE UNIQUE INDEX "products_slug_key" ON "products"("slug");

-- CreateIndex
CREATE INDEX "products_status_created_at_idx" ON "products"("status", "created_at");

-- CreateIndex
CREATE INDEX "products_brand_id_idx" ON "products"("brand_id");

-- CreateIndex
CREATE INDEX "product_categories_category_id_product_id_idx" ON "product_categories"("category_id", "product_id");

-- CreateIndex
CREATE UNIQUE INDEX "product_variants_sku_key" ON "product_variants"("sku");

-- CreateIndex
CREATE INDEX "product_variants_product_id_status_idx" ON "product_variants"("product_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "product_barcodes_barcode_key" ON "product_barcodes"("barcode");

-- CreateIndex
CREATE INDEX "product_barcodes_variant_id_idx" ON "product_barcodes"("variant_id");

-- CreateIndex
CREATE UNIQUE INDEX "attributes_name_key" ON "attributes"("name");

-- CreateIndex
CREATE INDEX "product_attribute_values_attribute_id_idx" ON "product_attribute_values"("attribute_id");

-- CreateIndex
CREATE INDEX "variant_attribute_values_attribute_id_idx" ON "variant_attribute_values"("attribute_id");

-- CreateIndex
CREATE INDEX "product_images_product_id_sort_order_idx" ON "product_images"("product_id", "sort_order");

-- CreateIndex
CREATE INDEX "product_images_variant_id_sort_order_idx" ON "product_images"("variant_id", "sort_order");

-- CreateIndex
CREATE INDEX "variant_prices_variant_id_effective_until_idx" ON "variant_prices"("variant_id", "effective_until");

-- CreateIndex
CREATE UNIQUE INDEX "variant_prices_variant_id_effective_from_key" ON "variant_prices"("variant_id", "effective_from");

-- CreateIndex
CREATE UNIQUE INDEX "locations_code_key" ON "locations"("code");

-- CreateIndex
CREATE INDEX "locations_location_type_is_active_idx" ON "locations"("location_type", "is_active");

-- CreateIndex
CREATE INDEX "inventory_location_id_variant_id_idx" ON "inventory"("location_id", "variant_id");

-- CreateIndex
CREATE UNIQUE INDEX "inventory_variant_id_location_id_key" ON "inventory"("variant_id", "location_id");

-- CreateIndex
CREATE UNIQUE INDEX "stock_movements_idempotency_key_hash_key" ON "stock_movements"("idempotency_key_hash");

-- CreateIndex
CREATE INDEX "stock_movements_variant_id_location_id_created_at_idx" ON "stock_movements"("variant_id", "location_id", "created_at");

-- CreateIndex
CREATE INDEX "stock_movements_location_id_created_at_idx" ON "stock_movements"("location_id", "created_at");

-- CreateIndex
CREATE INDEX "stock_movements_goods_receipt_item_id_idx" ON "stock_movements"("goods_receipt_item_id");

-- CreateIndex
CREATE INDEX "stock_movements_order_item_id_idx" ON "stock_movements"("order_item_id");

-- CreateIndex
CREATE INDEX "stock_movements_pos_sale_item_id_idx" ON "stock_movements"("pos_sale_item_id");

-- CreateIndex
CREATE INDEX "stock_movements_return_item_id_idx" ON "stock_movements"("return_item_id");

-- CreateIndex
CREATE INDEX "stock_movements_stock_transfer_item_id_idx" ON "stock_movements"("stock_transfer_item_id");

-- CreateIndex
CREATE UNIQUE INDEX "stock_reservations_idempotency_key_hash_key" ON "stock_reservations"("idempotency_key_hash");

-- CreateIndex
CREATE INDEX "stock_reservations_order_id_status_idx" ON "stock_reservations"("order_id", "status");

-- CreateIndex
CREATE INDEX "stock_reservations_variant_id_location_id_status_idx" ON "stock_reservations"("variant_id", "location_id", "status");

-- CreateIndex
CREATE INDEX "stock_reservations_expires_at_status_idx" ON "stock_reservations"("expires_at", "status");

-- CreateIndex
CREATE INDEX "carts_customer_id_status_updated_at_idx" ON "carts"("customer_id", "status", "updated_at");

-- CreateIndex
CREATE INDEX "carts_status_expires_at_idx" ON "carts"("status", "expires_at");

-- CreateIndex
CREATE INDEX "cart_items_variant_id_idx" ON "cart_items"("variant_id");

-- CreateIndex
CREATE UNIQUE INDEX "cart_items_cart_id_variant_id_key" ON "cart_items"("cart_id", "variant_id");

-- CreateIndex
CREATE UNIQUE INDEX "orders_order_number_key" ON "orders"("order_number");

-- CreateIndex
CREATE UNIQUE INDEX "orders_cart_id_key" ON "orders"("cart_id");

-- CreateIndex
CREATE UNIQUE INDEX "orders_checkout_idempotency_key_hash_key" ON "orders"("checkout_idempotency_key_hash");

-- CreateIndex
CREATE INDEX "orders_customer_id_created_at_idx" ON "orders"("customer_id", "created_at");

-- CreateIndex
CREATE INDEX "orders_order_status_created_at_idx" ON "orders"("order_status", "created_at");

-- CreateIndex
CREATE INDEX "orders_payment_status_created_at_idx" ON "orders"("payment_status", "created_at");

-- CreateIndex
CREATE INDEX "orders_fulfilment_status_created_at_idx" ON "orders"("fulfilment_status", "created_at");

-- CreateIndex
CREATE INDEX "orders_created_at_idx" ON "orders"("created_at");

-- CreateIndex
CREATE INDEX "order_items_order_id_idx" ON "order_items"("order_id");

-- CreateIndex
CREATE INDEX "order_items_variant_id_idx" ON "order_items"("variant_id");

-- CreateIndex
CREATE INDEX "order_status_history_order_id_status_domain_created_at_idx" ON "order_status_history"("order_id", "status_domain", "created_at");

-- CreateIndex
CREATE INDEX "order_status_history_changed_by_user_id_created_at_idx" ON "order_status_history"("changed_by_user_id", "created_at");

-- AddForeignKey
ALTER TABLE "customer_addresses" ADD CONSTRAINT "customer_addresses_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "role_permissions" ADD CONSTRAINT "role_permissions_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "roles"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "role_permissions" ADD CONSTRAINT "role_permissions_permission_id_fkey" FOREIGN KEY ("permission_id") REFERENCES "permissions"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "staff_role_assignments" ADD CONSTRAINT "staff_role_assignments_staff_user_id_fkey" FOREIGN KEY ("staff_user_id") REFERENCES "staff_users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "staff_role_assignments" ADD CONSTRAINT "staff_role_assignments_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "roles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "staff_role_assignments" ADD CONSTRAINT "staff_role_assignments_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "locations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "categories" ADD CONSTRAINT "categories_parent_id_fkey" FOREIGN KEY ("parent_id") REFERENCES "categories"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "products" ADD CONSTRAINT "products_brand_id_fkey" FOREIGN KEY ("brand_id") REFERENCES "brands"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_categories" ADD CONSTRAINT "product_categories_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_categories" ADD CONSTRAINT "product_categories_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "categories"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_variants" ADD CONSTRAINT "product_variants_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_barcodes" ADD CONSTRAINT "product_barcodes_variant_id_fkey" FOREIGN KEY ("variant_id") REFERENCES "product_variants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_attribute_values" ADD CONSTRAINT "product_attribute_values_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_attribute_values" ADD CONSTRAINT "product_attribute_values_attribute_id_fkey" FOREIGN KEY ("attribute_id") REFERENCES "attributes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "variant_attribute_values" ADD CONSTRAINT "variant_attribute_values_variant_id_fkey" FOREIGN KEY ("variant_id") REFERENCES "product_variants"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "variant_attribute_values" ADD CONSTRAINT "variant_attribute_values_attribute_id_fkey" FOREIGN KEY ("attribute_id") REFERENCES "attributes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_images" ADD CONSTRAINT "product_images_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_images" ADD CONSTRAINT "product_images_variant_id_fkey" FOREIGN KEY ("variant_id") REFERENCES "product_variants"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "variant_prices" ADD CONSTRAINT "variant_prices_variant_id_fkey" FOREIGN KEY ("variant_id") REFERENCES "product_variants"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventory" ADD CONSTRAINT "inventory_variant_id_fkey" FOREIGN KEY ("variant_id") REFERENCES "product_variants"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventory" ADD CONSTRAINT "inventory_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "locations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_variant_id_fkey" FOREIGN KEY ("variant_id") REFERENCES "product_variants"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "locations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_performed_by_staff_id_fkey" FOREIGN KEY ("performed_by_staff_id") REFERENCES "staff_users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_movements" ADD CONSTRAINT "stock_movements_order_item_id_fkey" FOREIGN KEY ("order_item_id") REFERENCES "order_items"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_reservations" ADD CONSTRAINT "stock_reservations_variant_id_fkey" FOREIGN KEY ("variant_id") REFERENCES "product_variants"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_reservations" ADD CONSTRAINT "stock_reservations_location_id_fkey" FOREIGN KEY ("location_id") REFERENCES "locations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_reservations" ADD CONSTRAINT "stock_reservations_variant_id_location_id_fkey" FOREIGN KEY ("variant_id", "location_id") REFERENCES "inventory"("variant_id", "location_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "stock_reservations" ADD CONSTRAINT "stock_reservations_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "orders"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "carts" ADD CONSTRAINT "carts_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cart_items" ADD CONSTRAINT "cart_items_cart_id_fkey" FOREIGN KEY ("cart_id") REFERENCES "carts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cart_items" ADD CONSTRAINT "cart_items_variant_id_fkey" FOREIGN KEY ("variant_id") REFERENCES "product_variants"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "orders" ADD CONSTRAINT "orders_cart_id_fkey" FOREIGN KEY ("cart_id") REFERENCES "carts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "orders" ADD CONSTRAINT "orders_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_items" ADD CONSTRAINT "order_items_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "orders"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_items" ADD CONSTRAINT "order_items_variant_id_fkey" FOREIGN KEY ("variant_id") REFERENCES "product_variants"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order_status_history" ADD CONSTRAINT "order_status_history_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "orders"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- PostgreSQL integrity safeguards not currently expressible in Prisma Schema Language.
CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE UNIQUE INDEX "customer_addresses_one_default_idx"
  ON "customer_addresses" ("customer_id")
  WHERE "is_default" = TRUE;

CREATE UNIQUE INDEX "staff_role_assignments_global_unique_idx"
  ON "staff_role_assignments" ("staff_user_id", "role_id")
  WHERE "location_id" IS NULL;

CREATE UNIQUE INDEX "staff_role_assignments_location_unique_idx"
  ON "staff_role_assignments" ("staff_user_id", "role_id", "location_id")
  WHERE "location_id" IS NOT NULL;

CREATE UNIQUE INDEX "product_categories_one_primary_idx"
  ON "product_categories" ("product_id")
  WHERE "is_primary" = TRUE;

CREATE UNIQUE INDEX "product_images_one_primary_product_idx"
  ON "product_images" ("product_id")
  WHERE "is_primary" = TRUE AND "variant_id" IS NULL;

CREATE UNIQUE INDEX "product_images_one_primary_variant_idx"
  ON "product_images" ("product_id", "variant_id")
  WHERE "is_primary" = TRUE AND "variant_id" IS NOT NULL;

ALTER TABLE "categories"
  ADD CONSTRAINT "categories_parent_not_self_check"
  CHECK ("parent_id" IS NULL OR "parent_id" <> "id");

ALTER TABLE "product_variants"
  ADD CONSTRAINT "product_variants_positive_dimensions_check"
  CHECK (
    ("weight_grams" IS NULL OR "weight_grams" > 0)
    AND ("length_mm" IS NULL OR "length_mm" > 0)
    AND ("width_mm" IS NULL OR "width_mm" > 0)
    AND ("height_mm" IS NULL OR "height_mm" > 0)
  );

ALTER TABLE "variant_prices"
  ADD CONSTRAINT "variant_prices_nonnegative_amount_check"
  CHECK ("amount" >= 0);

ALTER TABLE "variant_prices"
  ADD CONSTRAINT "variant_prices_valid_period_check"
  CHECK ("effective_until" IS NULL OR "effective_until" > "effective_from");

ALTER TABLE "variant_prices"
  ADD CONSTRAINT "variant_prices_no_overlapping_periods_excl"
  EXCLUDE USING gist (
    "variant_id" WITH =,
    tstzrange(
      "effective_from",
      COALESCE("effective_until", 'infinity'::timestamptz),
      '[)'
    ) WITH &&
  );

ALTER TABLE "inventory"
  ADD CONSTRAINT "inventory_nonnegative_quantities_check"
  CHECK ("quantity_on_hand" >= 0 AND "quantity_reserved" >= 0);

ALTER TABLE "inventory"
  ADD CONSTRAINT "inventory_reserved_not_over_on_hand_check"
  CHECK ("quantity_reserved" <= "quantity_on_hand");

ALTER TABLE "stock_movements"
  ADD CONSTRAINT "stock_movements_nonzero_quantity_check"
  CHECK ("quantity_change" <> 0);

ALTER TABLE "stock_movements"
  ADD CONSTRAINT "stock_movements_direction_check"
  CHECK (
    ("movement_type" IN ('RECEIPT', 'CUSTOMER_RETURN', 'TRANSFER_IN') AND "quantity_change" > 0)
    OR ("movement_type" IN ('ONLINE_SALE', 'POS_SALE', 'TRANSFER_OUT', 'DAMAGE', 'TRANSFER_DAMAGE') AND "quantity_change" < 0)
    OR "movement_type" = 'ADJUSTMENT'
  );

ALTER TABLE "stock_movements"
  ADD CONSTRAINT "stock_movements_source_shape_v1_check"
  CHECK (
    (
      "source_type" = 'ORDER_ITEM'
      AND "order_item_id" IS NOT NULL
      AND "goods_receipt_item_id" IS NULL
      AND "pos_sale_item_id" IS NULL
      AND "return_item_id" IS NULL
      AND "stock_transfer_item_id" IS NULL
      AND "movement_type" = 'ONLINE_SALE'
    )
    OR
    (
      "source_type" = 'OPENING_BALANCE'
      AND "goods_receipt_item_id" IS NULL
      AND "order_item_id" IS NULL
      AND "pos_sale_item_id" IS NULL
      AND "return_item_id" IS NULL
      AND "stock_transfer_item_id" IS NULL
      AND "movement_type" = 'ADJUSTMENT'
    )
    OR
    (
      "source_type" = 'ADJUSTMENT'
      AND "goods_receipt_item_id" IS NULL
      AND "order_item_id" IS NULL
      AND "pos_sale_item_id" IS NULL
      AND "return_item_id" IS NULL
      AND "stock_transfer_item_id" IS NULL
      AND "movement_type" IN ('ADJUSTMENT', 'DAMAGE')
    )
  );

ALTER TABLE "stock_reservations"
  ADD CONSTRAINT "stock_reservations_positive_quantity_check"
  CHECK ("quantity" > 0);

ALTER TABLE "carts"
  ADD CONSTRAINT "carts_exactly_one_owner_check"
  CHECK (
    ("customer_id" IS NOT NULL AND "guest_session_token_hash" IS NULL)
    OR
    ("customer_id" IS NULL AND "guest_session_token_hash" IS NOT NULL)
  );

CREATE UNIQUE INDEX "carts_one_active_customer_idx"
  ON "carts" ("customer_id")
  WHERE "customer_id" IS NOT NULL AND "status" = 'ACTIVE';

CREATE UNIQUE INDEX "carts_one_active_guest_idx"
  ON "carts" ("guest_session_token_hash")
  WHERE "guest_session_token_hash" IS NOT NULL AND "status" = 'ACTIVE';

ALTER TABLE "cart_items"
  ADD CONSTRAINT "cart_items_positive_quantity_check"
  CHECK ("quantity" > 0);

ALTER TABLE "orders"
  ADD CONSTRAINT "orders_online_channel_only_check"
  CHECK ("channel" = 'ONLINE');

ALTER TABLE "orders"
  ADD CONSTRAINT "orders_nonnegative_totals_check"
  CHECK (
    "subtotal" >= 0
    AND "discount_total" >= 0
    AND "delivery_fee" >= 0
    AND "tax_total" >= 0
    AND "grand_total" >= 0
    AND "discount_total" <= "subtotal"
  );

ALTER TABLE "orders"
  ADD CONSTRAINT "orders_required_snapshot_text_check"
  CHECK (
    length(btrim("customer_name_snapshot")) > 0
    AND length(btrim("customer_phone_snapshot")) > 0
    AND length(btrim("delivery_recipient_name")) > 0
    AND length(btrim("delivery_phone")) > 0
    AND length(btrim("delivery_address_line_1")) > 0
    AND length(btrim("delivery_city")) > 0
    AND length(btrim("delivery_state")) > 0
  );

ALTER TABLE "order_items"
  ADD CONSTRAINT "order_items_valid_amounts_check"
  CHECK (
    "quantity" > 0
    AND "unit_price" >= 0
    AND "discount_amount" >= 0
    AND "tax_amount" >= 0
    AND "line_total" >= 0
    AND "discount_amount" <= ("quantity" * "unit_price")
  );

ALTER TABLE "order_status_history"
  ADD CONSTRAINT "order_status_history_new_status_not_empty_check"
  CHECK (length(btrim("new_status")) > 0);
