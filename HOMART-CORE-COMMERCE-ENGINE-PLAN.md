# HoMart — Core Commerce Engine Implementation Plan

**Document:** HOMART-CORE-COMMERCE-ENGINE-PLAN.md  
**Version:** 1.0  
**Status:** Approved by project owner  
**Stage:** Stage 3 — Implementation Planning  
**Milestone:** 3.4 — Core Commerce Engine Planning  
**Prepared:** 29 November 2026  
**Approved:** 29 November 2026  
**Approval:** Explicit project-owner approval received.  
**Depends on:** Approved Stage 1 Requirements Specification (Version 1.0), approved Stage 2 UI/UX & Technical Architecture Specification (Version 1.0), approved Stage 3.2 Database Design Specification (Version 1.0), and approved Stage 3.3 Authentication & Security Plan (Version 1.0).

---

## 1. Purpose and status

This document plans the domain services, business rules, data flows, implementation order and tests for HoMart's core commerce engine: catalogue, product variants, pricing, stock availability and inventory operations.

It is a planning specification, not implementation. No application code, Prisma schema, database migration, live inventory, payment integration or production configuration is created by this document. This document is the approved Stage 3.4 planning baseline.

The core engine is the shared business foundation for the online storefront, administration area and physical POS. Those interfaces must use the same authoritative product, price and inventory rules rather than implementing separate versions.

## 2. Scope and boundaries

### Included in this milestone

- Product and category lifecycle.
- Product variants, SKUs and barcode lookup.
- Product attributes/specifications and media references.
- Selling-price management and price history.
- Product publication and availability state.
- Inventory balances by location.
- Stock receipt, adjustment, damage, write-off and transfer foundations.
- Shared availability calculation for online and POS channels.
- Low-stock thresholds and inventory alerts as a planned capability.
- Auditability, permissions, validation and automated tests.
- Service boundaries and integration contracts for later cart/order/POS work.

### Not implemented in this milestone

- Full customer-facing storefront experience (Stage 3.5).
- Cart and checkout workflows.
- Order creation, payment processing and delivery orchestration (Stage 3.6).
- Complete POS selling/session workflow (Stage 3.7).
- Full procurement, supplier invoice and supplier payment workflows.
- Advanced analytics, loyalty, offline POS or marketplace capabilities.

The approved Stage 3.2 database design contains the structural model for later domains. This milestone plans the commerce engine services and contracts; it does not silently pull every later workflow into the first implementation.

## 3. Core architectural principles

1. **One source of truth:** catalogue, variant, selling price and inventory records are shared by storefront, admin and POS.
2. **Server-authoritative rules:** clients may request operations but cannot authoritatively set price, stock, publication state or permissions.
3. **Variant-level saleability:** SKU, barcode, sellable unit, price and stock attach to a product variant.
4. **Separate lifecycle concepts:** product publication, variant status, inventory availability and orderability are not one status field.
5. **Historical integrity:** sales snapshot product name, variant, SKU and applied price; later catalogue edits do not rewrite old transactions.
6. **Auditable inventory:** every stock change has a movement source, actor/system identity, reason and timestamp.
7. **Concurrency safety:** stock-changing operations use database transactions and atomic updates/locking.
8. **No overselling:** availability checks are informative; final allocation/reservation must re-check and mutate stock atomically.
9. **Money safety:** use fixed-precision decimal amounts and currency; never floating-point arithmetic for money.
10. **Least privilege:** every write operation checks the specific permission at the server service boundary.
11. **Modular monolith:** separate domain modules and service interfaces without premature microservices.
12. **Measured performance:** add indexes and caching only where query patterns and measurements justify them.

## 4. Proposed domain modules

| Module | Responsibility | Main records |
|---|---|---|
| Catalogue | Product, category, brand, variant, attribute and media lifecycle | products, categories, product_categories, brands, product_variants, attributes, product_images, product_barcodes |
| Pricing | Active selling price and price history | variant_prices, promotions (promotion engine later) |
| Inventory | Balances, availability, movements and adjustments | locations, inventory, stock_movements, stock_reservations |
| Transfers | Movement between locations | stock_transfers, stock_transfer_items |
| Audit | Actor and sensitive-operation history | audit_logs |
| Access | Permission enforcement | staff_users, roles, permissions, role_permissions, staff_role_assignments |

Suggested code boundaries (illustrative, not a final folder mandate):
- `catalogue`: product/category/variant services and validation.
- `pricing`: price lookup and price-change services.
- `inventory`: availability, receipts, adjustments, movements and reservation interfaces.
- `transfers`: dispatch and receipt operations.
- `audit`: structured audit event creation.
- `permissions`: permission guard and location-scope checks.

Route handlers, server actions and UI components should call these services. They should not contain independent stock or price calculations.

## 5. Catalogue lifecycle

### 5.1 Product creation

Proposed flow:
1. An authorised staff member starts a product record.
2. Server validates required fields, slug uniqueness, category assignments and brand references.
3. Product is created in draft state.
4. At least one sellable variant is configured before the product can be purchased.
5. Staff add images, attributes, SKU, barcode (where applicable) and price.
6. Preview/validation checks required catalogue information.
7. An authorised user publishes the product.
8. Product becomes discoverable only when publication, variant, price and saleability conditions are satisfied.

Do not allow a product with no valid purchasable variant or no valid selling price to appear as purchasable. Whether incomplete products may be published as informational pages is a later merchandising decision.

### 5.2 Product fields and identity

- Product has a stable internal UUID and unique slug.
- Product name and description are editable content, not transaction identity.
- Product can belong to multiple categories through `product_categories`; one may be marked primary for navigation/breadcrumb defaults.
- Product may reference a brand.
- Product lifecycle should support draft, active/published, archived and optionally discontinued states, with precise semantics defined in code.
- Avoid hard deletion once referenced by orders, POS sales, stock movements or returns.

### 5.3 Variant and SKU rules

- Each independently stocked/sold configuration has its own variant and unique SKU.
- A simple product may have one default variant.
- Different sizes, colours, capacities, pack sizes or models that have distinct stock/prices require separate variants.
- Variant status controls whether it may be sold; product status controls overall catalogue visibility.
- Barcode is an alternate lookup identifier, not the primary database identity.
- SKU generation policy (manual, automatic or hybrid), barcode standards and SKU immutability policy must be decided before implementation.
- SKU and barcode values must be normalised consistently and uniquely constrained.

### 5.4 Attributes and product specifications

Use structured attributes for variable product specifications such as capacity, wattage, dimensions, colour, size, material and compatibility.

- Distinguish product-level attributes from variant-specific attributes.
- Define allowed attribute data types and units.
- Avoid placing every possible department-specific property as a dedicated nullable column on the product table.
- Use validated values; do not accept arbitrary untyped JSON as the only source for searchable specifications.
- Category-specific required attributes can be configured later once the catalogue taxonomy is known.

### 5.5 Product images and files

- Store binaries in object storage; database stores storage key/reference, alt text, ordering and primary-image designation.
- Validate file type, size and image dimensions server-side.
- Do not trust client-provided MIME types or file extensions alone.
- Use generated storage names rather than user-supplied paths.
- Restrict upload operations to authorised staff.
- Remove/replace media references safely; do not break historical order snapshots or required audit evidence.
- Image transformations/CDN delivery are an infrastructure concern, not a reason to store binary files in PostgreSQL.

## 6. Categories, brands and merchandising

- Support parent/child categories and active/inactive state.
- Prevent self-parenting and cycles.
- Avoid deleting categories that are referenced by products; prefer archive/deactivate and controlled reassignment.
- Define slug collision and rename/redirect behaviour.
- Product category assignment must be validated so inactive categories are not newly assigned for publication unless explicitly allowed.
- Brand records should also support archive/deactivation without destroying historical product references.
- Sorting order is explicit and stable; do not rely on insertion order.
- Featured items, banners and merchandising placement may be managed separately from core category membership.

## 7. Selling-price management

### 7.1 Price lookup

A single server-side pricing service returns the applicable current selling price for a variant and channel/context. It must consider:
- Active variant and product status.
- Current effective price record.
- Currency (NGN initially).
- Effective date/time boundaries.
- Applicable approved promotion/discount rules when the promotion engine is implemented.
- Any explicitly approved channel/location pricing policy.

No browser-supplied price is trusted at checkout or POS. A client may display a previously fetched price, but the server recalculates at transaction time.

### 7.2 Price changes and history

- Price changes create a new effective-dated price record or a documented history event; do not overwrite history without trace.
- Prevent overlapping effective periods for the same variant/currency under the chosen pricing model.
- Validate non-negative/allowed amounts and currency.
- Restrict who can create, approve and publish price changes.
- High-impact changes may require approval, but thresholds and approval workflow remain open.
- Sales retain snapshots of the actual unit price, discounts, tax and line totals used.

### 7.3 Cost-price separation

Selling price must not be treated as supplier cost or inventory valuation. Cost data is restricted to explicitly authorised roles. The inventory costing method remains an open accounting decision from Stage 3.2 and must not be assumed by the selling-price service.

### 7.4 Promotions

A later promotion service should evaluate eligibility centrally. Before implementation, define:
- Percentage vs fixed discount.
- Product, variant, category or basket-level targeting.
- Start/end boundary and timezone semantics.
- Coupon requirements.
- Stacking and precedence.
- Minimum spend and quantity conditions.
- Maximum discount and usage limits.
- Whether POS and online channels share the same promotions.
- Permission and approval rules.

Until those rules are approved, do not build a complex promotion engine or let clients calculate final discounts.

## 8. Inventory model and availability

### 8.1 Shared inventory

One inventory balance exists for each variant/location pair. Online and POS availability use the same source of truth. Initial operation has one physical shop; the schema can support additional locations later.

### 8.2 Quantity meanings

- **On hand:** physically recorded quantity at the location.
- **Reserved:** quantity allocated to an active reservation and unavailable for another sale.
- **Available:** on hand minus reserved, subject to any future quarantine/safety-stock policy.
- **In transit:** dispatched transfer quantity not yet received at destination; not available for sale at either location unless a specific business policy says otherwise.
- **Quarantined/damaged:** not sellable; must be represented explicitly or excluded from sellable on-hand under a clearly defined stock-state model.

Do not add a second manually editable available-quantity field. Derive availability from authoritative quantities.

### 8.3 Availability query

A read operation may return:
- Variant saleable status.
- Quantity available at a selected fulfilment location.
- Whether stock is sufficient for a requested quantity.
- Low-stock/out-of-stock indicators where appropriate.

Availability is not a guarantee until the transaction that reserves or consumes stock succeeds. Public storefront responses should avoid exposing unnecessary exact stock quantities if the business prefers stock messaging such as “In stock” or “Low stock”.

### 8.4 Inventory balance mutation

All inventory changes go through inventory services. Direct ad hoc updates from product, order or POS UI are prohibited.

A mutation must:
1. Authenticate the actor or trusted system process.
2. Authorise the requested operation and location scope.
3. Validate variant, location, quantity and reason.
4. Start a database transaction.
5. Lock or atomically conditionally update the relevant inventory row(s).
6. Verify sufficient available/on-hand quantity where required.
7. Insert the stock movement and source reference.
8. Update the balance in the same transaction.
9. Write an audit event for sensitive/manual actions.
10. Commit; otherwise roll back all related changes.

### 8.5 Stock receipt

Accepted goods receipt quantities increase on-hand stock and create receipt-linked stock movements in the same transaction. The receiving workflow is planned in the procurement domain; the inventory service owns the balance mutation. Rejected, damaged or quarantined units must not become sellable.

### 8.6 Stock adjustment and count

Adjustment reasons should be controlled, for example:
- Opening balance.
- Physical count gain/loss.
- Damage or spoilage.
- Theft/loss.
- Data correction.
- Approved write-off.

A physical stock count should record the counted quantity, expected system quantity, variance, counter, time, location and approval where required. Applying a variance creates a movement; it must not silently overwrite the balance. Define whether count sessions freeze stock or reconcile movements occurring during the count.

### 8.7 Returns and restocking

A return request does not increase stock. Only an inspected and approved sellable quantity may be restocked. Damaged/defective returns are recorded separately and must not increase sellable availability. The returns workflow is planned in a later milestone but must call the shared inventory service.

### 8.8 Reservations

The reservation service interface must support create, consume, release and expire operations idempotently. However, reservation trigger, duration, Pay on Delivery behaviour, cancellation and expiry policy remain open. Do not implement assumptions about those rules until checkout workflow decisions are approved in Stage 3.6.

## 9. Stock transfers

Transfers are designed for future multiple-location operations; the initial one-shop release may not need an active transfer interface.

Proposed lifecycle:
1. Draft/requested.
2. Approved if required.
3. Dispatched: source stock decreases and stock is placed into an in-transit ledger/location.
4. Partially received or fully received at destination.
5. Discrepancies/damage recorded and resolved.
6. Completed or exception-closed.

Source and destination cannot be the same location. Requested, dispatched, received and damaged quantities must reconcile. Transfers must not create or lose stock. A post-dispatch cancellation requires a documented reverse transfer or return movement. Approval policy and in-transit representation are implementation details to finalise before multi-location rollout.

## 10. Service contracts (conceptual)

The exact function names and request/response types will be set during implementation. The service layer should expose operations equivalent to:

### Catalogue
- Create/update/archive product.
- Assign/unassign categories.
- Create/update/archive variant.
- Add/remove barcode.
- Manage attributes and product images.
- Publish/unpublish product.

### Pricing
- Get current price for variant and context.
- Create scheduled price change.
- Approve/publish price change where required.
- Retrieve price history.

### Inventory
- Get availability.
- Receive accepted stock against a goods receipt.
- Record approved adjustment.
- Record damage/write-off.
- Reserve, consume, release or expire stock (when policy is approved).
- Dispatch and receive stock transfer.
- Retrieve movement history and stock-count variance.

Each write operation returns a clear success or domain error. It must not leak internal database details, stack traces or sensitive supplier/cost information.

## 11. Permissions and audit events

Candidate permission keys (to be reconciled with the Stage 3.3 final permission catalogue):
- `products.view`
- `products.create`
- `products.update`
- `products.publish`
- `products.archive`
- `categories.manage`
- `brands.manage`
- `product_media.manage`
- `prices.view`
- `prices.view_cost`
- `prices.update`
- `prices.approve`
- `inventory.view`
- `inventory.receive`
- `inventory.adjust`
- `inventory.count`
- `inventory.write_off`
- `inventory.transfer`

Sensitive audit events include product publish/archive, SKU/barcode changes, selling-price changes, cost-price access where policy requires, manual stock adjustments, write-offs, transfer dispatch/receipt and permission-denied high-risk operations.

The role-to-permission matrix is not silently finalised by this document. Stage 3.3 plan approval establishes the security approach; detailed permission mapping remains an explicit configuration/approval gate.

## 12. Failure handling and concurrency

- If an inventory row does not exist, create it safely under a unique variant/location constraint or return a controlled not-found/initialisation outcome.
- Concurrent updates must not overwrite each other.
- Use serializable transactions only where justified; row locks or conditional updates may be more efficient.
- A stock mutation and its movement record must commit atomically.
- Retrying a request must not duplicate a movement. Use idempotency keys for externally retried or operationally sensitive commands.
- If a later order/payment operation fails, release/restore stock only through the defined compensating workflow, not an arbitrary balance edit.
- Deadlocks and serialization conflicts should be handled with bounded retry policy and observability.
- All domain errors should be typed (for example insufficient stock, inactive variant, invalid price period, permission denied, duplicate SKU, stale version).

## 13. Performance and search

- Use indexes defined in Stage 3.2 as initial candidates.
- Product listing queries must filter to published/active products and eligible variants.
- Paginate catalogue results; avoid unbounded product queries.
- Avoid N+1 query patterns for category/product/variant cards.
- Use PostgreSQL full-text search initially; evaluate trigram matching after real search behaviour is known.
- Cache public catalogue reads only with a clear invalidation strategy when product, price, publication or stock changes.
- Never let stale cache be the authority for stock allocation or checkout price.
- Measure admin list, POS SKU/barcode lookup and storefront catalogue queries under representative data volumes.

## 14. Testing and acceptance evidence

### Catalogue tests
- Product slug and SKU uniqueness.
- Multiple category assignment and primary category handling.
- Parent category cycle/self-parent prevention.
- Draft/unpublished products are not publicly purchasable.
- Archived products remain in historical transactions.
- Variant-specific barcode lookup and uniqueness.
- Product cannot become purchasable without valid active variant and price.

### Pricing tests
- Effective price selection at boundaries.
- No overlapping active effective periods for a variant/currency.
- Price change does not rewrite historic order/POS snapshots.
- Client-submitted price is ignored/rejected.
- Decimal arithmetic and currency handling are correct.
- Restricted staff cannot view cost or change/approve prices without permission.

### Inventory tests
- On-hand/reserved/available calculations.
- No negative stock or reserved quantity above on-hand.
- Two concurrent sales cannot consume the same final unit.
- Stock movement and balance update succeed or fail together.
- Duplicate idempotency key does not create a duplicate movement.
- Damage/write-off and count variance are traceable.
- Returns only restock after approved inspection.
- Transfer dispatch/receipt preserves total stock including in-transit quantity.

### Security and integration tests
- Every write checks server-side permissions and location scope.
- Customer identity cannot mutate catalogue or inventory.
- Cashier cannot adjust stock without explicit permission.
- APIs and server actions remain protected when UI controls are bypassed.
- Public product browsing does not reveal supplier cost, internal notes or privileged stock data.

### Quality gates
- Typecheck and lint pass.
- Unit and integration tests pass.
- Migration tests run against an isolated database.
- No secret or private cost data appears in client bundles or logs.
- Query plans for high-volume catalogue and POS lookup paths are reviewed.

## 15. Implementation sequence

1. Create domain module boundaries and shared validation/error conventions.
2. Implement catalogue read services and category/brand relationships.
3. Implement product and variant write services with permissions and audit events.
4. Implement media metadata and secure upload integration.
5. Implement SKU/barcode lookup and attribute validation.
6. Implement selling-price history and central price lookup.
7. Implement inventory balance/movement primitives and transactional mutation service.
8. Implement stock receipt, adjustment, count and write-off foundations.
9. Implement shared availability queries for storefront/admin/POS.
10. Implement transfer service only to the scope required by launch; defer operational multi-location UI if not required.
11. Add concurrency, permission, historical snapshot and regression tests.
12. Integrate with later storefront, checkout and POS milestones through service contracts.

Each step requires reviewed migrations and tests. This sequence does not authorise coding until the relevant implementation gate is approved.

## 16. Open decisions

1. SKU format and who may create/change SKUs.
2. Barcode types and scanning hardware expectations.
3. Whether product attributes are fully configurable by staff or managed from controlled templates.
4. Required product fields by department/category.
5. Whether product can be published without every optional specification/image.
6. Public stock messaging versus exact quantity display.
7. Low-stock threshold policy: global, per variant, per location or configurable combination.
8. Whether safety stock or quarantine quantity is required as a separate balance.
9. Physical stock count workflow and whether counts freeze/reconcile concurrent sales.
10. Who can create, approve and execute price changes.
11. Whether prices vary by channel or location at launch.
12. Promotion rules, stacking and coupon scope.
13. Reservation trigger and expiry, to be resolved with checkout.
14. Launch requirement for stock transfers with one physical shop.
15. Product classes requiring serial, batch, expiry or warranty tracking.
16. Supplier cost visibility and final inventory costing policy.
17. Exact role-to-permission assignments and separation-of-duty rules.

## 17. Acceptance criteria for Stage 3.4

Stage 3.4 planning can be marked complete when:
- Catalogue, variant and pricing responsibilities are clear.
- Shared inventory semantics are unambiguous.
- Stock movement and transaction-safety requirements are explicit.
- Price and stock are server-authoritative.
- Permission and audit requirements are mapped to the approved security model.
- Service contracts and later milestone dependencies are documented.
- Test coverage and acceptance evidence are defined.
- Launch scope is separated from future capabilities.
- Open decisions are clearly recorded for the correct implementation gates.
- The project owner explicitly approves this plan.

**Approval record:** Approved by the project owner on 29 November 2026. Version 1.0 is the approved Stage 3.4 core commerce engine planning baseline. This approval authorises progression to the next planning milestone; it does not authorise application coding or production database changes.
