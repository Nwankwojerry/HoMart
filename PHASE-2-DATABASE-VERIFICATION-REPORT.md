# HoMart Phase 2 — Database Verification Report

**Status: Verification progress; Phase 2 is NOT signed off.**  
**Verification date:** 1 December 2026  
**Target:** Isolated Neon verification branch only  
**Neon project:** `dark-sunset-22325346`  
**Branch:** `phase-2-final-migration-seed-verify-20261201`  
**Branch ID:** `br-falling-brook-bgy6t4cn`  
**Parent:** HoMart development `main` (`br-rough-rice-bgh627tc`)

## Integrity harness execution

The corrected `prisma/tests/database-integrity.sql` was retrieved from GitHub (blob SHA `649423e657e2eb6c96ede9ff5cb57f87eee1c996`) and executed against the isolated branch in one Neon SQL transaction.

**Result: 41/41 reported checks passed; 0 failed.**

Coverage includes inventory checks and uniqueness; reservation quantity and inventory relationship; stock-movement direction/source-shape/zero quantity and append-only protection; price amount, period validity, overlap and historical protection; order customer ownership, snapshots, lifecycle status, deletion restriction and total constraints; order-item quantity and immutability; status history immutability; FK, SKU, barcode, order number, address, cart-owner and active-cart integrity; and the ability to close an open price period.

The test runner captures expected PostgreSQL SQLSTATE values individually. It treats unexpected errors or a successful mutation affecting zero rows as failures. Test fixtures and successful mutation probes are inside a rollback boundary.

## Cleanup evidence

The final cleanup query returned zero leftovers for every fixture group:

- Customers: 0
- Orders: 0
- Order items: 0
- Order status history: 0
- Stock movements: 0
- Stock reservations: 0
- Barcodes: 0
- Addresses: 0
- Carts: 0

## Database inspection

Verified on the same isolated branch:

- PostgreSQL 18.7.
- 27 tables and 12 enums (from prior fresh-branch migration verification).
- 257 PostgreSQL constraints; all 257 validated; 0 unvalidated.
- 5 expected integrity triggers are present: append-only order items, append-only order-status history, protected order snapshots, append-only stock movements, and protected variant-price history.
- The three versioned migration SQL files were previously applied successfully to this fresh isolated branch using a SQL-aware splitter and transaction execution. This was a manual SQL application/verification, not a full Prisma CLI `migrate deploy` run.
- Seed data present: 1 brand, 2 categories, 1 product, 1 variant, 1 price, 1 location, 1 inventory record, 8 candidate roles, and 36 permissions.
- Synthetic seed SQL was previously rerun and verified idempotent.

## Seed safety review

The repository includes an explicit seed safety guard and seven Vitest safety cases in CI configuration. The guard requires both database URLs, rejects production, requires explicit opt-in, restricts target to development/test, requires an explicit host allowlist, restricts PostgreSQL protocol and database name to `homart`, and verifies both URL hosts against the allowlist.

The latest CI execution result has not yet been retrieved in this verification session; the workflow is configured to run seed safety tests.

## Remaining Phase 2 gates

1. Retrieve a confirmed CI run for the latest branch commit (schema validate/generate, typecheck, lint, unit tests, seed-safety tests, build).
2. Perform Prisma schema-to-migration consistency review and an end-to-end `prisma migrate deploy` verification on a clean isolated branch, with migration tracking table evidence. The verification branch used direct SQL execution; it does not have a Prisma migration tracking table from a CLI deploy.
3. Complete final review against the approved database design, record any approved deviations or deferred policy decisions, and then seek formal Phase 2 sign-off.

No migrations were applied to the Neon parent development `main`. No production database was touched.
