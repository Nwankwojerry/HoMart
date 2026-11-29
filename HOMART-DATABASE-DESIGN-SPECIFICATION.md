# HoMart — Database Design Specification

**Document:** HOMART-DATABASE-DESIGN-SPECIFICATION.md  
**Project:** HoMart  
**Version:** 1.0  
**Status:** Approved by project owner  
**Stage:** Stage 3 — Implementation Planning  
**Milestone:** 3.2 — Database Design  
**Prepared:** 29 November 2026  
**Approved:** 29 November 2026  
**Approval:** Explicit project-owner approval received.  
**Depends on:** Approved Stage 1 Requirements Specification (Version 1.0) and approved Stage 2 UI/UX & Technical Architecture Specification (Version 1.0)

---

## 1. Purpose and status

This document consolidates the proposed relational database design for HoMart. It is a planning specification, not an executable schema or migration.

**Owner approval is required before this design becomes the Stage 3.2 baseline.** No database schema, Prisma models, migrations, seed data or application implementation are authorised by this draft alone. Open business rules remain open and must be resolved at their designated implementation gates.

The design supports a single-business, multi-category retailer operating an online storefront and one physical shop initially, with structural room for additional locations later. It is not a multi-vendor marketplace.

## 2. Design principles

1. PostgreSQL is the relational source of truth; Prisma is the proposed ORM.
2. Use a modular monolith and domain-oriented service boundaries.
3. Share catalogue, pricing and inventory records across online and POS channels.
4. Keep online orders and POS sales as distinct transaction types.
5. Use UUID primary keys and unique human-readable references for orders, receipts, purchase orders and transfers.
6. Use fixed-precision decimal types for monetary values; never floating-point types for money.
7. Store currency with monetary records; NGN is the initial operating currency.
8. Store timestamps in UTC and convert for display.
9. Preserve purchase-time product, price, address, delivery and transaction snapshots.
10. Preserve stock, payment, order, return and audit history. Correct mistakes with compensating records rather than silently rewriting history.
11. Archive products and business records when history depends on them; avoid destructive deletion of referenced transactions.
12. Store uploaded files in object storage and persist references/metadata in PostgreSQL.
13. Enforce authorization and business rules on the server, not only in the interface.
14. Use database constraints and transactions for integrity; application validation alone is insufficient.
15. Manage schema changes through reviewed, version-controlled migrations. Test migrations on an isolated database branch/environment before production.

## 3. Logical domain map

The proposed database is organised into these domains:

- **Identity and access:** authentication identities, customers, staff, roles, permissions and assignments.
- **Catalogue and pricing:** products, variants, categories, brands, attributes, images, price history and promotions.
- **Inventory:** locations, balances, stock movements, reservations, transfers and cost history.
- **Shopping:** carts and cart items.
- **Online commerce:** orders, order items, status history, payment attempts, payment events, payments and refunds.
- **Fulfilment:** delivery zones, rules, methods, rates, deliveries and delivery history.
- **Physical retail:** POS sessions, POS sales, sale items and receipt issuance.
- **Procurement:** suppliers, purchase orders, goods receipts, supplier invoices and supplier payments.
- **Returns:** return cases and return items, connected to the original online or POS transaction.
- **Operations:** audit logs, store settings, content, banners and notifications.

Online orders and POS sales are separate business aggregates. They share products, variants, inventory, payment records, returns and reporting conventions where appropriate.

## 4. Identity, customers and staff

### 4.1 Authentication identity

Authentication credentials and sessions belong to the selected authentication system. The business schema must not duplicate passwords or store raw credentials. Business records reference the authentication user ID.

### 4.2 `customers`

Suggested fields: `id`, nullable unique `user_id`, `first_name`, `last_name`, nullable `email`, nullable `phone`, `status`, `created_at`, `updated_at`.

A customer profile is a business record, not an authentication credential. A physical walk-in sale may have no linked customer. Guest checkout remains a Stage 1 policy decision; the schema can support a nullable customer link and captured contact snapshots without deciding the final policy.

### 4.3 `customer_addresses`

Suggested fields: `id`, `customer_id`, `label`, `recipient_name`, `phone`, `address_line_1`, nullable `address_line_2`, `city`, `state`, nullable `postal_code`, `country_code`, nullable `landmark`, `is_default`, timestamps.

Orders must preserve a delivery-address snapshot. Editing a saved address must not alter an earlier order's destination record.

### 4.4 `staff_users`

Suggested fields: `id`, unique `user_id`, `first_name`, `last_name`, `email`, nullable `phone`, unique `employee_code`, `status`, timestamps.

### 4.5 Roles and permissions

- `roles`: `id`, unique `name`, `description`, `is_system_role`, timestamps.
- `permissions`: `id`, unique `key`, `description`, `module`, `created_at`.
- `role_permissions`: `role_id`, `permission_id`; unique pair.
- `staff_role_assignments`: `staff_user_id`, `role_id`, nullable `location_id`, `assigned_by`, `assigned_at`, nullable `expires_at`.

Initial role examples from Stage 2 include Super Admin, Store Manager, Inventory Manager, Order Manager, Cashier, Customer Support, Marketing Manager and Finance Staff. The final role and permission matrix is not yet approved. Support multiple roles per staff member and future location-scoped assignments. All authorization checks must be server-side.

## 5. Catalogue and pricing

### 5.1 `products`

Suggested fields: `id`, `name`, unique `slug`, nullable `description`, nullable `brand_id`, `status` (for example draft/active/archived), timestamps.

Do not store one `category_id` on the product if products may appear in multiple categories.

### 5.2 `categories` and `product_categories`

- `categories`: `id`, `name`, unique `slug`, nullable `description`, nullable `parent_id`, nullable `image_reference`, `sort_order`, `is_active`, timestamps.
- `product_categories`: `product_id`, `category_id`, optional `is_primary`; unique product/category pair.

Categories support parent/child hierarchy. Prevent self-parenting and category cycles through application logic and suitable database safeguards.

### 5.3 `brands`

Suggested fields: `id`, `name`, unique `slug`, nullable `description`, nullable `logo_reference`, `is_active`, timestamps.

### 5.4 `product_variants`

Suggested fields: `id`, `product_id`, unique `sku`, `variant_name`, optional dimensions/weight, `status`, timestamps.

A product may have one default variant or multiple sellable variants. Inventory, barcodes and prices attach to variants.

### 5.5 Barcodes, attributes and images

- `product_barcodes`: `id`, `variant_id`, unique `barcode`, `barcode_type`, `created_at`. Multiple barcodes per variant may be supported.
- `attributes`: `id`, unique `name`, `data_type`, optional `unit`.
- `product_attribute_values` and/or `variant_attribute_values`: attribute/value associations. The final split depends on whether a specification applies to the whole product or a particular variant.
- `product_images`: `id`, `product_id`, nullable `variant_id`, `storage_key` or URL, `alt_text`, `sort_order`, `is_primary`, timestamps.

### 5.6 Price history

`variant_prices`: `id`, `variant_id`, `amount` (DECIMAL), `currency`, `effective_from`, nullable `effective_until`, `created_by`, `created_at`.

Selling price history is distinct from supplier purchase cost and inventory valuation. Checkout and POS transactions snapshot the actual unit price and discounts used.

### 5.7 Promotions

- `promotions`: `id`, `name`, `description`, `promotion_type`, `discount_value`, `starts_at`, `ends_at`, `status`, timestamps.
- `promotion_products`: `promotion_id` and either a product or variant target, with constraints ensuring the target shape is valid.

Promotion eligibility, stacking, coupon rules and precedence require separate business rules before implementation.

## 6. Locations and inventory

### 6.1 `locations`

Suggested fields: `id`, `name`, unique `code`, `location_type` (shop/warehouse), address fields, `is_active`, timestamps.

One physical shop is the initial operating assumption. The model supports additional locations without claiming they are part of launch scope.

### 6.2 `inventory`

Suggested fields: `id`, `variant_id`, `location_id`, `quantity_on_hand`, `quantity_reserved`, `updated_at`.

Unique constraint on (`variant_id`, `location_id`). Available quantity is calculated as on-hand minus reserved; it should not be independently editable. Enforce non-negative quantities and reserved quantity not exceeding on-hand.

### 6.3 `stock_movements`

Suggested fields: `id`, `variant_id`, `location_id`, `movement_type`, signed `quantity_change`, `source_type`, nullable source reference fields, `reason`, `performed_by`, `created_at`.

Movement types include receipt, online sale, POS sale, customer return/restock, adjustment, damage/write-off and transfer. Every inventory balance change must have a traceable movement record. Prefer explicit nullable foreign keys to important source records (such as goods receipt item, order item, POS sale item, return item and transfer item) with a constraint that validates the allowed source shape. Avoid relying only on an unconstrained polymorphic text ID.

Stock movements are append-only. Corrections create reversing or compensating movements.

### 6.4 `stock_reservations`

Suggested fields: `id`, `variant_id`, `location_id`, `order_id`, `quantity`, `status` (active/released/consumed/expired), `expires_at`, timestamps.

Reservations affect reserved quantity, not physical on-hand quantity. The reservation trigger, duration, payment relationship, cancellation and expiry rules remain open business/checkout decisions. They must be defined before implementation.

### 6.5 Transfers

The implementation must account for stock in transit. Once dispatched, quantity leaves the source location but must not become sellable at the destination until received. Model this either with a dedicated in-transit location/balance or an explicit transfer-in-transit ledger linked to transfer items. Partial receipt and damaged quantities must reconcile against dispatched quantities; cancellation after dispatch requires a reversal/return movement, not deletion.

- `stock_transfers`: `id`, unique `transfer_number`, `source_location_id`, `destination_location_id`, `status`, `requested_by`, nullable `approved_by`, `dispatched_at`, nullable `received_at`, `notes`, timestamps.
- `stock_transfer_items`: `id`, `stock_transfer_id`, `variant_id`, `quantity_requested`, `quantity_dispatched`, `quantity_received`, `quantity_damaged`, `notes`.

A transfer must not create stock. Dispatch and receipt produce traceable movement entries at the source and destination. Partial receipt and damage discrepancies must be recorded and resolved.

## 7. Carts and shopping

### 7.1 `carts`

Suggested fields: `id`, nullable `customer_id`, nullable hashed guest `session_token`, `status` (active/converted/abandoned/expired), `expires_at`, timestamps.

Do not store a raw guest session token. Guest checkout remains a policy decision, but the data model can support guest carts.

### 7.2 `cart_items`

Suggested fields: `id`, `cart_id`, `variant_id`, `quantity`, timestamps. Unique (`cart_id`, `variant_id`) unless later requirements justify distinct cart lines.

Cart prices are indicative only. Revalidate current price, product/variant status and stock on the server at checkout. Merge carts after sign-in only after revalidating availability and pricing.

## 8. Online orders

### 8.1 `orders`

Suggested fields: `id`, unique `order_number`, nullable `customer_id`, `channel` (online), `order_status`, `payment_status`, `fulfilment_status`, `subtotal`, `discount_total`, `delivery_fee`, `tax_total`, `grand_total`, `currency`, contact snapshots, delivery-address snapshot, nullable `customer_note`, timestamps.

Keep order, payment and fulfilment statuses separate. Use controlled state transitions and retain status history. Exact status values and transition rules require workflow definition.

### 8.2 `order_items`

Suggested fields: `id`, `order_id`, nullable `variant_id`, `product_name_snapshot`, `variant_name_snapshot`, `sku_snapshot`, `quantity`, `unit_price`, `discount_amount`, `tax_amount`, `line_total`.

Snapshots preserve historical transaction meaning if a product is renamed, archived or changed. A nullable live variant reference may be retained for reporting, but historical snapshots remain authoritative.

### 8.3 `order_status_history`

Suggested fields: `id`, `order_id`, `status_domain` (order/payment/fulfilment), nullable `old_status`, `new_status`, `changed_by`, `reason`, `created_at`.

## 9. Payments and refunds

### 9.1 One shared `payments` table

Use one shared payments table for online orders and POS sales rather than maintaining separate `payments` and `pos_payments` financial ledgers.

Suggested fields: `id`, nullable `order_id`, nullable `pos_sale_id`, `payment_method`, nullable `provider`, nullable `provider_reference`, `amount`, `currency`, `status`, `paid_at`, `recorded_by`, timestamps.

A database CHECK constraint must enforce exactly one owner: an order OR a POS sale, never both and never neither. Multiple payment rows per transaction support split tender and multiple attempts/settlements where the business workflow permits. Payment method eligibility and exact POS methods remain business decisions.

### 9.2 Online payment attempts and events

- `payment_attempts`: `id`, `order_id`, `provider`, nullable `provider_reference`, unique `idempotency_key`, `amount`, `status`, nullable `failure_reason`, timestamps.

A payment attempt represents an attempt to collect money through an online provider; a `payments` row represents a recorded tender/settlement against the order or POS sale. Link a successful attempt to its resulting payment using a nullable unique `payment_attempt_id` on `payments` (or an equivalent explicit one-to-one relation). Failed attempts must not create successful payment rows. This avoids treating every retry as a separate captured payment. POS tender rows normally have no online payment-attempt link.
- `payment_events`: `id`, `provider`, `provider_event_id`, `event_type`, nullable `payment_attempt_id`, `payload_reference`, `processing_status`, `received_at`, nullable `processed_at`. Unique (`provider`, `provider_event_id`).

Verify provider callback authenticity server-side. Process callbacks idempotently. A browser redirect alone must never establish payment success. Do not store raw card numbers, CVV or other prohibited payment credentials. Provider selection remains open (Paystack or Flutterwave).

### 9.3 `refunds`

Suggested fields: `id`, `payment_id`, `amount`, `reason`, `status` (requested/approved/processing/completed/failed/rejected), nullable `provider_reference`, `requested_by`, nullable `approved_by`, timestamps.

Support partial refunds. The sum of completed/in-flight refunds must not exceed the refundable amount. This requires transactional locking or equivalent concurrency-safe business logic; a simple row CHECK cannot enforce an aggregate across multiple refund rows. Approval thresholds and role rules remain open.

## 10. Delivery and fulfilment

- `delivery_zones`: `id`, `name`, unique `code`, `description`, `is_active`, timestamps.
- `delivery_zone_rules`: `id`, `zone_id`, nullable `state`, nullable `city`, nullable `area`, nullable `postal_code`, `is_active`. Define matching precedence and overlapping-rule behaviour before implementation.
- `delivery_methods`: `id`, `name`, `description`, `is_active`.
- `delivery_rates`: `id`, `zone_id`, `delivery_method_id`, `base_fee`, optional order-value bounds, effective dates, `is_active`.
- `deliveries`: `id`, unique or appropriately scoped tracking reference, `order_id`, `location_id`, `delivery_method_id`, `zone_id`, `delivery_status`, recipient/contact and address snapshots, `delivery_fee_snapshot`, nullable carrier/driver reference, dispatch/delivery timestamps, timestamps.
- `delivery_status_history`: `id`, `delivery_id`, nullable `old_status`, `new_status`, `updated_by`, `notes`, `created_at`.

Possible delivery statuses include pending, preparing, ready for dispatch, dispatched, in transit, delivered, failed, rescheduled, cancelled and returned to store. Final transitions, delivery partners, rate rules, estimates and nationwide serviceability are not yet defined.

## 11. POS and physical sales

### 11.1 `pos_sessions`

Suggested fields: `id`, `staff_user_id`, `location_id`, `opened_at`, nullable `closed_at`, `opening_cash`, nullable `expected_closing_cash`, nullable `counted_closing_cash`, nullable `cash_difference`, `status`, `closing_notes`.

A sale must be associated with an eligible open session. Cash reconciliation rules and session override permissions require workflow definition.

### 11.2 `pos_sales`

Suggested fields: `id`, `pos_session_id`, `cashier_id`, nullable `customer_id`, `sale_status`, `subtotal`, `discount_total`, `tax_total`, `grand_total`, `currency`, `completed_at`, timestamps.

### 11.3 `pos_sale_items`

Suggested fields: `id`, `pos_sale_id`, nullable `variant_id`, product/variant/SKU snapshots, `quantity`, `unit_price`, `discount_amount`, `tax_amount`, `line_total`.

### 11.4 Receipt-number reconciliation

Do not maintain two competing canonical receipt numbers in both `pos_sales` and `receipts`. The recommended baseline is:
- `pos_sales.receipt_number` is the canonical unique receipt number assigned when a sale is completed.
- An optional `receipt_issues` table records original/duplicate print or digital issue events, with `pos_sale_id`, `issued_by`, `issue_type`, `issued_at` and delivery/print metadata. It does not generate a second sale receipt number.

If the later workflow needs formal receipt documents independent of sales, revisit this choice before implementation. Receipt numbering format and fiscal/legal requirements require confirmation.

The initial POS is connected to the central database; offline POS is outside launch scope unless approved. Split tender can be represented by multiple shared `payments` rows against one POS sale.

## 12. Returns

### 12.1 `returns`

Suggested fields: `id`, unique `return_number`, nullable `order_id`, nullable `pos_sale_id`, nullable `customer_id`, `return_status`, `reason`, `requested_by`, nullable `approved_by`, `received_at`, `completed_at`, timestamps.

A CHECK constraint must enforce exactly one original transaction owner: online order OR POS sale.

### 12.2 `return_items`

Suggested fields: `id`, `return_id`, nullable `order_item_id`, nullable `pos_sale_item_id`, `quantity`, `condition`, `restock_quantity`, `inspection_notes`.

Each return item must reference an item belonging to the parent transaction. Returned quantity must not exceed the eligible unreturned purchased quantity; enforce this transactionally. A return request does not automatically increase stock. Restock only after inspection and approval, with a corresponding stock movement. A return and a refund are separate workflows.

Return windows, exclusions, exchange rules and refund timelines remain policy decisions.

## 13. Procurement and suppliers

### 13.1 `suppliers`

Suggested fields: `id`, unique `supplier_code`, `business_name`, nullable `contact_person`, nullable `email`, nullable `phone`, address fields, `notes`, `status`, timestamps.

Supplier/product relationships are many-to-many over time: a supplier can supply many variants and a variant can be sourced from multiple suppliers. A supplier catalogue/pricing association may be added if comparative sourcing, supplier SKU or lead-time management is required.

### 13.2 `purchase_orders`

Suggested fields: `id`, unique `purchase_order_number`, `supplier_id`, `location_id`, `status`, `order_date`, nullable `expected_delivery_date`, `subtotal`, `discount_total`, `shipping_cost`, `other_costs`, `grand_total`, `currency`, `notes`, `created_by`, nullable `approved_by`, timestamps.

### 13.3 `purchase_order_items`

Suggested fields: `id`, `purchase_order_id`, `variant_id`, `quantity_ordered`, derived/controlled `quantity_received`, `unit_cost`, `discount_amount`, `line_total`, timestamps.

Outstanding quantity is ordered less accepted quantity, subject to corrections and cancellations. Partial deliveries and backorders must be supported. Do not manually edit received totals outside the goods-receiving workflow.

### 13.4 `goods_receipts` and `goods_receipt_items`

- `goods_receipts`: `id`, unique `receipt_number`, `purchase_order_id`, `location_id`, `received_by`, `received_at`, `status`, nullable `supplier_delivery_reference`, `notes`, timestamps.
- `goods_receipt_items`: `id`, `goods_receipt_id`, `purchase_order_item_id`, `quantity_delivered`, `quantity_accepted`, `quantity_rejected`, `unit_cost_snapshot`, `rejection_reason`, `inspection_notes`.

Accepted quantities update inventory through a transaction and create stock movements. Rejected, damaged or quarantined quantities must not silently become sellable stock. If quarantined goods may later be accepted or rejected, represent the quarantine state explicitly rather than counting them as available inventory. Partial deliveries create separate receipt records. Receipt item quantities must reconcile with the related purchase order line and inspection outcome. `quantity_received` on a purchase order line should be derived from accepted receipt quantities (or maintained as a transactionally controlled cached total), not manually edited.

### 13.5 Supplier invoices and payments

- `supplier_invoices`: `id`, `supplier_id`, nullable `purchase_order_id`, `invoice_number`, `invoice_date`, nullable `due_date`, `subtotal`, `additional_costs`, `total_amount`, `status`, timestamps.
- `supplier_invoice_items`: `id`, `supplier_invoice_id`, nullable `purchase_order_item_id`, nullable `goods_receipt_item_id`, `description_snapshot`, `quantity`, `unit_cost`, `line_total`, timestamps. Invoice lines allow an invoice to cover multiple received lines and support matching against purchase orders/receipts. Define whether one invoice can cover multiple purchase orders and how duplicate supplier invoice numbers are scoped before implementation.
- `supplier_payments`: `id`, `supplier_invoice_id`, `amount`, `payment_method`, nullable `payment_reference`, `payment_date`, `recorded_by`, `notes`, `created_at`.

Goods receipt, supplier invoice and supplier payment are distinct events. Support part-payments and invoice balances. Avoid treating this as a full accounting/general-ledger module in the initial release. Invoice matching, tax handling, supplier credits and payment approval policy need later definition.

## 14. Inventory costing

Selling price, supplier purchase cost and inventory valuation are separate concepts.

**Recommendation for evaluation:** perpetual weighted-average costing is a practical initial candidate for a multi-category retailer buying the same variant at changing costs. It is not approved as an accounting policy in this draft.

FIFO is an alternative that assigns costs from oldest available receipt layers. It may be appropriate where batch traceability or stock rotation requires it, but it adds complexity.

### 14.1 Cost history

A proposed `inventory_cost_layers` table may preserve receipt-level cost provenance:
`id`, `variant_id`, `location_id`, `goods_receipt_item_id`, `quantity_received`, `quantity_remaining`, `unit_cost`, `currency`, `created_at`.

If weighted average is selected, the authoritative valuation should be a per-variant/location weighted-average cost balance updated transactionally from accepted receipts, returns, transfers and adjustments; receipt-level layers remain provenance/audit detail and must not independently drive the weighted-average valuation. If FIFO is selected, remaining quantities in layers become operationally significant and the layer ledger drives issue costing. Choose one authoritative valuation method and define migration/reconciliation rules; do not combine weighted-average and FIFO as competing sources of truth.

### 14.2 Cost allocation and valuation policy still required

Before implementing cost of goods sold or gross profit, decide how to treat:
- Supplier discounts and rebates.
- Freight/transport and other landed costs.
- Purchase returns and supplier credits.
- Damaged/rejected goods and write-offs.
- Stock transfers between locations.
- Negative stock prevention and corrections.
- Tax treatment and applicable accounting requirements.

Preserve receipt-level cost snapshots even if the final valuation method is weighted average. Obtain appropriate accounting advice before treating application reports as statutory accounts.

## 15. Audit, settings, content and notifications

### 15.1 `audit_logs`

Suggested fields: `id`, `actor_user_id`, `actor_type` (staff/customer/system), `action`, `module`, `entity_type`, `entity_id`, `old_values` JSONB, `new_values` JSONB, nullable `ip_address`, `created_at`.

Audit records are append-only. Do not include passwords, session tokens, card data, provider secrets or unnecessary personal data. Domain-specific histories such as stock movements and order status history remain separate.

### 15.2 `store_settings`

Suggested fields: `id`, unique `key`, `value` JSONB, `description`, `updated_by`, `updated_at`.

Do not store secrets or credentials as ordinary settings. Use environment variables or an appropriate secrets manager.

### 15.3 Content and banners

- `store_content`: `id`, unique `content_key`, `title`, `body` (structured JSONB or text), `status`, `published_at`, `updated_by`, timestamps.
- `banners`: `id`, `title`, `image_reference`, nullable `target_url`, `position`, `starts_at`, `ends_at`, `status`, `created_by`, timestamps.

### 15.4 Notifications

- `notifications`: `id`, nullable `recipient_user_id`, recipient contact snapshot, `channel` (in-app/email/SMS), `notification_type`, `subject`, `message`, `status`, `sent_at`, `created_at`.
- `notification_attempts`: `id`, `notification_id`, `provider`, nullable `provider_reference`, `status`, nullable `failure_reason`, `attempted_at`.

Email is a required design consideration; SMS and WhatsApp remain possible later channels. Provider selection and templates remain open.

## 16. Relationships and ownership rules

Key relationships:
- Product has many variants; product and category are many-to-many.
- Variant has inventory balances by location and many stock movements.
- Customer may have many addresses, carts, orders and POS-linked transactions.
- Order has many items, payment attempts, payments, status events and deliveries.
- POS session has many POS sales; POS sale has many items and payments.
- Payment has many refunds.
- Supplier has many purchase orders and invoices.
- Purchase order has many lines and goods receipts; receipt has many receipt items.
- Goods receipt items provide stock receipt and cost provenance.
- Stock transfer has many transfer items and movements.
- Staff and roles are many-to-many through assignments.
- Return belongs to exactly one original online order or POS sale.
- Payment belongs to exactly one online order or POS sale.

The database must enforce ownership shape with CHECK constraints where possible and foreign keys for actual relationships. Cross-row aggregate rules require transactional application logic or database procedures.

## 17. Transaction safety and business invariants

1. Stock allocation and decrement must be atomic and concurrency-safe, using transactions plus row locks or conditional updates.
2. Order creation and stock reservation must commit or roll back consistently.
3. Do not allow concurrent checkouts to oversell the same available quantity.
4. Reservation consumption/release/expiry must be idempotent.
5. Payment provider events must be authenticated, uniquely identified and idempotently processed.
6. A repeated callback must not create duplicate payments, stock deductions or fulfilment actions.
7. Refund totals must be checked under transaction/locking against the remaining refundable amount.
8. POS sales must be associated with an open session and valid cashier permissions.
9. Stock movements and financial transaction history must be auditable and append-only.
10. Goods receipt acceptance, inventory increase, cost update and movement creation must be one consistent transaction.
11. Transfer dispatch/receipt must update the two location balances without creating or losing stock silently.
12. Return item eligibility and quantity limits must be checked against the original transaction under concurrency control.
13. Status transitions must be validated server-side; clients must not directly set privileged states.
14. External provider calls should use idempotency keys and reliable event/outbox handling where appropriate.
15. Successful online payment attempts must map to a single recorded payment; retries and duplicate callbacks must not create duplicate captured tender rows.
16. Supplier invoice line matching and supplier payment balance updates must be transactional and auditable.
17. Dispatched stock must remain accounted for as in-transit until destination receipt or a documented reversal.

## 18. Constraints, indexes and data types

### 18.1 Constraints

Expected unique constraints include:
- Product/category/brand slugs as applicable.
- Variant SKU and barcode.
- Product/category association.
- Variant/location inventory balance.
- Order, receipt, purchase order, goods receipt and transfer references.
- Provider plus provider event ID.
- Idempotency keys.
- Role/permission association.
- Supplier code and relevant supplier invoice identity.

Expected checks include:
- Positive transaction quantities and valid monetary amounts where zero is not meaningful.
- Non-negative stock and reserved quantity not exceeding on-hand.
- Valid effective date ranges.
- Exactly one owner for payments and returns.
- Valid transfer source and destination (not the same location).
- Accepted/rejected receipt quantities reconciling with delivered quantities.
- Valid promotion target shape and date ranges.

Aggregate limits such as total refunds and returned quantities require transactional enforcement.

### 18.2 Index candidates

Index foreign keys and common operational lookup paths, including:
- Products: slug, status, brand; category association in both lookup directions.
- Variants: SKU, product ID, status; barcodes: barcode.
- Inventory: variant/location pair; stock movements: variant/location/created_at.
- Orders: order number, customer/date, status/date; order items: order ID.
- Payments: order ID, POS sale ID, provider reference; attempts: order/status/idempotency key.
- Deliveries: order/status/tracking reference.
- POS sales: receipt number, session, completion date; sessions: staff/location/status.
- Returns: original transaction and status.
- Procurement: supplier/date/status, purchase order number, receipt/purchase order, invoice number.
- Audit logs: actor, module, entity, timestamp.
- Notifications: recipient/status/created date.

Use PostgreSQL full-text search initially for product discovery. Consider trigram or a dedicated search service only if measured search requirements justify it. Indexes should be validated against actual query patterns; avoid speculative over-indexing.

## 19. Retention, privacy and historical records

Define retention and deletion policies before launch, considering Nigerian legal and business requirements. Minimise personal data, restrict access, and avoid logging secrets. Use soft-archive/status fields for products and operational entities where transaction history depends on them. Personal data correction/deletion requests must be handled under an approved privacy policy without corrupting legally required transaction records.

## 20. Open decisions and implementation gates

The following remain unresolved and must not be assumed approved by this draft:

1. Guest checkout and secure guest order retrieval/account linking.
2. Inventory reservation trigger, expiry, release and Pay on Delivery handling.
3. Payment provider and exact online/POS payment methods.
4. Pay on Delivery eligibility, failed delivery and collection workflow.
5. Delivery coverage, zone matching, rates, estimates, partners and failed-delivery rules.
6. Click-and-collect launch scope.
7. Returns, exchanges, excluded products, inspection and refund policy.
8. Staff role/permission matrix, location scope and approval thresholds.
9. POS receipt/fiscal requirements, hardware, cash reconciliation and session overrides.
10. Tax configuration and statutory reporting requirements.
11. Supplier approval, purchase order approval, invoice matching and payment controls.
12. Inventory costing method and landed-cost allocation.
13. Whether lot/batch, serial number, expiry date or warranty tracking is required for selected product classes.
14. Notification channels and providers.
15. Data retention and privacy obligations.
16. Whether procurement and supplier invoice/payment functionality is required in the first operational release or can follow core stock management.

## 21. Scope and delivery recommendation

Implement the database in dependency-aware migrations, not as one unreviewed schema dump. Suggested sequencing:

1. Identity references, staff/customer profiles, roles and permissions.
2. Catalogue, variants, categories, brands, attributes, images and selling prices.
3. Locations, inventory balances, stock movements and reservation foundation.
4. Carts, online orders, order items and status history.
5. Payments, attempts, events and refunds.
6. Delivery zones, rates, deliveries and status history.
7. POS sessions, sales, sale items and shared payments.
8. Returns and stock restocking workflows.
9. Suppliers, purchase orders, goods receipts and cost provenance.
10. Supplier invoices/payments, transfers, audit, settings, content and notifications.
11. Reporting views and performance indexes validated against real query patterns.

This is a proposed implementation sequence, not a final schedule. Dependencies and acceptance criteria will be refined in the remaining Stage 3 planning milestones.

## 22. Consistency-review findings and corrections in Version 0.2

A first internal consistency pass identified several areas that needed clearer rules before owner review:

1. **Online payment attempts versus payments:** clarified that attempts are collection attempts and a payment is the recorded tender/settlement; successful attempts link to a single payment.
2. **Supplier invoice detail:** added `supplier_invoice_items` so invoice totals can be reconciled to PO/receipt lines rather than existing only as a header total.
3. **Stock in transit:** clarified that dispatched transfers leave source stock but are not sellable at destination until receipt; an in-transit ledger/location is required.
4. **Weighted-average versus cost layers:** clarified that one valuation method must be authoritative; receipt layers are provenance under weighted average, not a competing valuation source.
5. **Goods receiving:** clarified treatment of quarantined stock and that received totals are controlled by the receiving workflow.

These are design clarifications, not owner-approved business policies. Further review is still required for tax, supplier invoice matching, serial/batch tracking, payment reconciliation and exact operational workflows.

## 23. Review checklist

Before Stage 3.2 approval, review:
- Are the domains and entities complete for the agreed initial scope?
- Are online orders and POS sales correctly separated while sharing inventory and payment infrastructure?
- Are payment and return ownership constraints sound?
- Is there one authoritative receipt number?
- Can every stock balance change be traced to a source?
- Are supplier orders, goods receipts, invoices and payments distinct?
- Is purchase cost separate from selling price?
- Are concurrency-sensitive operations identified?
- Are unresolved business rules clearly marked rather than assumed?
- Are the launch scope and future extensibility appropriately separated?

**Approval record:** Approved by the project owner on 29 November 2026. Version 1.0 is the approved Stage 3.2 database-design baseline. This approval authorises progression to the next planning milestone; it does not by itself authorise application coding or production database changes.
