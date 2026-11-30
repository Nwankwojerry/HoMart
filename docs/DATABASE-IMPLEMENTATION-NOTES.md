# HoMart — Database Implementation Notes

**Status:** Active implementation notes  
**Baseline:** Approved `HOMART-DATABASE-DESIGN-SPECIFICATION.md`, Version 1.0 (29 November 2026)  
**Working branch:** `phase-1/project-foundation`

## 1. Authority

The approved database design is the source of truth for the relational model. This document records implementation sequencing and technical details that the approved design deliberately leaves open. It does not approve new business policies or expand launch scope.

The implementation is split into dependency-aware migrations. A model existing in PostgreSQL does not mean its workflow is enabled or approved for launch.

## 2. Migration sequence

The initial schema tranche establishes:

1. **Identity and staff foundations:** customer profiles and saved addresses, staff profiles, roles, permissions, role-permission mappings and location-aware staff assignments.
2. **Catalogue and selling prices:** brands, hierarchical categories, products, product/category associations, variants/SKUs, barcodes, typed attribute definitions and values, product images and effective-dated variant prices.
3. **Inventory foundation:** locations, variant/location balances, append-only stock movements and the reservation record structure.

Subsequent migrations add carts and online orders; payment attempts, events, payments and refunds; delivery; POS sessions, sales and canonical receipts; returns; and the operational/supporting domains. Procurement, supplier invoices, inventory valuation, advanced reporting and other deferred scope remain subject to their recorded decision gates.

## 3. Technical implementation details

- Business record primary keys use PostgreSQL UUIDs.
- Authentication-provider user IDs are stored as strings. Better Auth owns authentication identity and session lifecycle; its physical table mapping and foreign-key integration are handled in the authentication milestone rather than duplicated here.
- Monetary amounts use fixed-precision `DECIMAL(14,2)`; currency is stored alongside the amount and defaults to the approved initial currency, NGN.
- Inventory quantities use `DECIMAL(14,3)` as storage precision. This is not an approval to sell fractional quantities or a unit-of-measure policy; quantity/UOM behaviour must be defined by the relevant commerce workflow.
- Timestamps are stored as `TIMESTAMPTZ(6)` and application services use UTC.
- Product media is stored outside PostgreSQL. The database stores an opaque storage key/reference; the media provider remains open under D-021.
- Product, category and inventory records are archived or deactivated rather than destructively removed where history depends on them.
- Database CHECK constraints and partial unique indexes are added in SQL migrations where Prisma Schema Language cannot express the required invariant.
- Stock movement source-ID columns are prepared for explicit foreign keys to order, POS, goods-receipt, return and transfer items. Each FK is added in the migration that introduces its owning table; source types without a transaction owner are limited to explicit opening-balance/adjustment events.
- Stock reservations contain the relational foundation only. No reservation trigger, expiry duration, release policy or Pay on Delivery rule is activated before D-008 is decided.

## 4. Decisions deliberately not encoded as approved policy

| Decision | Treatment in the database foundation |
|---|---|
| D-001 Guest checkout | Nullable customer links and contact snapshots support later policy choice; no checkout policy is implemented here. |
| D-008 Stock reservation lifecycle | Reservation records exist, but reservation creation/expiry/release behaviour remains blocked pending approval. |
| D-009 Promotion eligibility and stacking | Promotion workflow is kept out of the initial schema tranche. |
| D-013 Staff role/permission matrix | RBAC tables are created, but no role-to-permission seed policy is invented. |
| D-018 Shop address and operating details | Location structure is created without fabricated shop details or a seeded physical location. |
| D-021 Object storage provider | Only opaque media references are stored. |
| D-028 Procurement and inventory costing | No supplier invoice/payment ledger or cost-valuation policy is activated in this tranche. |
| D-029 Multiple active branches | Location-aware structure is retained for future expansion; initial operation remains one shop. |
| D-010 Tax treatment | No tax rate or inclusive/exclusive policy is assumed; transaction snapshots will support tax fields when orders are introduced. |

## 5. Integrity gates

Before dependent workflows can write records, their migration must add and verify the relevant foreign keys and transactional safeguards. In particular:

- Every stock balance change must be committed atomically with one append-only stock movement.
- Available quantity is derived from on-hand less reserved; it is not separately stored.
- Reserved quantity must never be negative or exceed on-hand quantity.
- Stock movement source ownership must match its source type.
- Effective price ranges must have valid start/end boundaries and must not overlap for the same variant; concurrent price changes require transactional enforcement.
- Global staff-role assignments and location-scoped assignments must not be duplicated. PostgreSQL partial unique indexes handle the nullable location scope.
- A product can have at most one primary category association; an image set can have at most one primary image for its applicable product/variant scope.

## 6. Current limitation

The initial schema tranche is a database foundation only. It does not yet provide catalogue CRUD, stock mutation services, reservations, order placement, payment processing, delivery, POS, staff administration or customer-facing functionality. Those remain later roadmap phases with their own authorization, transaction, testing and decision gates.
