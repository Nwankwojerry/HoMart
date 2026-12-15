# HoMart — Phase 2 Database Verification Report

> **Historical verification snapshot — 1 December 2026.** This document is retained as an accurate record of the earlier manual-SQL verification state. Its statement that `prisma migrate deploy` had not yet been exercised was correct at the time, but was superseded by the successful isolated Prisma CLI deployment and migration-ledger verification documented in `PHASE-2-DATABASE-VERIFICATION-REPORT.md` (database verification dated 4 December 2026, with dependency-remediation update dated 15 December 2026). Use that newer report for the current Phase 2 technical status. Formal owner sign-off remains pending.

**Verification date:** 1 December 2026  
**Phase:** 2 — Database schema and migration foundation  
**Status:** Technical verification completed; owner sign-off pending  
**Target:** Isolated Neon verification branch only

## Scope

Verified the approved database baseline, three versioned migrations, PostgreSQL integrity safeguards, repeatable synthetic seed data, and automated project quality checks. The Neon parent branch `main` remains untouched.

## Migration and schema evidence

- Three versioned migration files are present: initial schema, immutable ledger/snapshot protections, and order-customer ownership integrity.
- All three migration SQL files were applied to a fresh isolated Neon verification branch derived from the empty parent `main`.
- The applied branch contains **27 tables, 12 enums, 37 foreign keys, and 103 indexes**.
- The read-only schema integrity assertion script completed without error. It checks schema counts, core checks/exclusion constraint, reservation-to-inventory FK, order customer deletion restriction and ownership trigger, plus append-only/history protection triggers.
- The schema preview and migration packaging workflow completed successfully and published artifact `homart-reviewed-sql-and-migrations`. The artifact includes the current three migrations, schema preview, integrity scripts, seed and seed safety files.
- Prisma schema validation and client generation passed in CI.

**Important limitation:** Migrations were applied individually as SQL on the isolated Neon branch for database verification. The `prisma migrate deploy` command and Prisma migration-ledger tracking were not exercised on a connected branch. The isolated branch does not have a `_prisma_migrations` ledger because it was manually applied for SQL-level verification. Do not treat this as evidence of a completed Prisma deploy workflow.

## Database integrity test results

The corrected rollback-safe harness ran on the isolated Neon branch:

- **41 tests passed**
- **0 failed**
- **0 fixture rows left behind**

Coverage includes inventory non-negative bounds and reserved/on-hand relationship; reservation quantity and inventory FK; stock movement quantity, direction, source-shape and append-only protections; price-period validity, overlap exclusion and history protection; order snapshot and customer ownership protection; order lifecycle status mutability; order deletion restriction; order items/status history immutability; customer/address/cart ownership and uniqueness; unique order number/SKU/barcode; online-channel restriction; discount/quantity checks; FK deletion restrictions; orphan product-variant rejection; and rollback verification.

The initial harness defect (UUID values compared with `LIKE`) was corrected by explicit UUID-to-text casts. A test expectation was also corrected: discount-limit validation is tested on insert, because the order snapshot trigger correctly blocks editing the purchase snapshot first. The corrected rerun passed all 41 cases.

## Seed verification

The seed was executed and rerun on the isolated Neon branch. Counts remained unchanged, confirming idempotency:

| Seed entity | Count |
|---|---:|
| Candidate system roles | 8 |
| Candidate permissions | 36 |
| Role-permission assignments | 0 |
| Staff users | 0 |
| Brand | 1 |
| Categories | 2 |
| Product | 1 |
| Variant | 1 |
| Price | 1 |
| Location | 1 |
| Inventory balance | 1 |
| Customers | 0 |
| Orders | 0 |

The role and permission names/keys are seeded as **candidates from the approved security plan**. No role-permission matrix or staff assignments are seeded; the final authorization matrix remains an explicit Phase 3 decision.

Seed safety requires explicit opt-in, a development/test target, PostgreSQL URLs, the `homart` database name and a host allowlist; production mode is refused. Seven automated seed-safety tests passed in CI.

## CI and migration packaging

Latest commit verified:

- GitHub Actions CI run **#58**: passed — schema validate/generate, typecheck, lint, unit tests, seed safety tests, production build.
- Database schema preview and migration packaging run **#13**: passed — current migration package and verification assets uploaded.

## Phase 2 exit criteria review

| Criterion | Result |
|---|---|
| Schema matches approved design or refinements are documented | Pass — ownership protection refinement is included in migration 3 |
| Migrations apply cleanly to a fresh isolated database | Pass for direct SQL application; `prisma migrate deploy` remains unverified |
| Core invalid records are prevented by constraints | Pass — 41/41 database tests |
| Synthetic seed is repeatable | Pass — rerun counts stable |
| Migration/schema validation and CI tests pass | Pass — CI #58 and preview/package #13 |

## Outstanding verification / approval

1. Exercise `prisma migrate deploy` against an isolated branch with the Prisma migration ledger, when a connected execution environment/credential can be made available. This was not run by the current CI workflow.
2. Owner review and explicit Phase 2 sign-off.
3. Only after sign-off, decide whether to apply the migrations to the HoMart development parent branch. The parent `main` is still empty and has not been migrated.

**Conclusion:** The database constraints and seed have passed their real isolated-PostgreSQL tests, and the repository CI/package checks passed. Phase 2 is ready for owner review but is not marked signed off because the Prisma migration deployment path has not been exercised.
