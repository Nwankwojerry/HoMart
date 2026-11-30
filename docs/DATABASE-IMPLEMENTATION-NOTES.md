# HoMart database implementation notes

**Authority:** Approved `HOMART-DATABASE-DESIGN-SPECIFICATION.md` (Version 1.0).  
**Branch:** `phase-1/project-foundation`.

This file records implementation sequencing and technical safeguards. It does not resolve open business decisions or enable workflows.

## Implemented schema tranches

### Foundation
- Customer profiles and saved addresses.
- Staff profiles, roles, permissions and location-aware role assignments.
- Brands, hierarchical categories, products, variants/SKUs, barcodes, attributes, product images and effective-dated selling prices.
- Locations, per-variant inventory balances, stock movements and reservation records.

### Online shopping and orders
- Carts support either an optional customer association or a hashed guest-session token. Raw guest tokens must never be persisted.
- Cart items are unique per cart and variant. Cart prices are indicative; checkout must revalidate active product/variant status, current price and stock.
- Orders are a distinct online transaction aggregate. POS sales will have their own aggregate and will not be represented as online orders.
- Order customer/contact/delivery fields and order-item product/SKU/price/discount/tax/quantity fields are purchase-time snapshots. Saved customer addresses and live catalogue values are not substitutes for these snapshots.
- Order, payment and fulfilment statuses are stored separately. Status history is a separate record stream; controlled transitions and their service-layer authorization remain to be implemented.
- Order items retain an optional live variant reference for reporting. Snapshot fields remain authoritative if catalogue records later change or are archived.
- Stock reservations reference their owning order. Stock movements explicitly reference order items; source references for future POS, returns, transfers and goods receipts are added with those owning domains.

## Integrity and service-layer requirements

- Stock balance changes and corresponding stock movements must be committed atomically.
- Available quantity is derived as on-hand less reserved. Enforce non-negative quantities and reserved not exceeding on-hand in database constraints and transactional services.
- Stock movement source type and source reference must agree. Add a database CHECK constraint as the remaining source domains are introduced; avoid unconstrained polymorphic text references.
- Effective price intervals for the same variant must not overlap. Enforce this in PostgreSQL, including concurrent writes.
- Cart conversion and order creation must be one transaction. Cart prices must not be trusted as order prices.
- Order creation must persist all contact, delivery, product and monetary snapshots and initial status-history records in one transaction.
- Checkout retries must be idempotent. Only hashed idempotency/session tokens are persisted.
- Order records and order history must not be hard-deleted. Corrective actions are compensating workflow records, not silent mutation of completed financial history.
- Snapshot totals use fixed precision. Final tax policy (D-010) and promotion policy (D-009) must be decided before final financial calculation is activated.

## Open decisions preserved

- **D-001 Guest checkout:** schema can represent customer-linked and guest carts/orders. Checkout policy and secure guest order retrieval are not decided here.
- **D-008 Stock reservation:** records exist, but trigger, duration, expiry, payment delay and release behaviour remain open. No reservation service is enabled.
- **D-009 Promotions:** no promotion eligibility or stacking behaviour is assumed.
- **D-010 Tax:** tax fields are snapshots only; no rate or inclusive/exclusive treatment is assumed.
- **D-013 Staff roles:** RBAC tables exist, but no final role-to-permission seed matrix is assumed.
- **D-021 Media provider:** only storage references are stored; provider remains open.
- **Shop collection:** remains unapproved for launch; current order address snapshot supports the approved home-delivery baseline.

## Validation and migration status

- CI run `46340057024` validated and generated Prisma Client for the identity/catalogue/inventory tranche, then passed TypeScript, lint, tests and production build.
- The carts/orders tranche has its own CI run and must pass before the schema is treated as validated.
- No migration has yet been applied to Neon. Prisma schema validation/generation is not equivalent to SQL migration review or a live database migration test.
