# HoMart Phase 2 — Database Verification Report

**Status: Phase 2 formally approved by the project owner on 15 December 2026 following completed technical verification.**  
**Database verification date:** 4 December 2026  
**Security/reproducible-installation update:** 15 December 2026  
**Database implementation branch:** `phase-1/project-foundation`  
**Dependency remediation branch:** `phase-2/dependency-security-remediation`  
**Final remediation commit:** `4cef93f1a6e3d112775d887a226209f2144001d6`  
**Approved baseline:** `HOMART-DATABASE-DESIGN-SPECIFICATION.md` Version 1.0 (approved 29 November 2026)

## Target and safety boundary

The end-to-end Prisma deployment was performed only on this isolated Neon branch:

- Neon project: `dark-sunset-22325346`
- Branch: `phase-2-prisma-deploy-verify-20261201`
- Branch ID: `br-square-sea-bg3773ls`
- Parent: HoMart development `main` (`br-rough-rice-bgh627tc`)
- Database: `homart`
- PostgreSQL: 18.7

The target branch was verified empty immediately before deployment: zero public tables and no `_prisma_migrations` table. The parent development `main` was independently checked after deployment and still has zero public tables and no Prisma migration ledger. No production database was touched.

## Prisma toolchain and deployment

The Codespaces toolchain used for the deployment was Node.js `v22.23.4`, npm `11.21.3`, Prisma CLI `7.10.1`, and Prisma Client `7.10.1`.

- `prisma validate`: passed.
- `prisma generate`: passed; Prisma Client generated to `lib/generated/prisma`.
- `prisma migrate deploy`: successfully executed against the direct, unpooled connection for the isolated target branch on 4 December 2026.

The Neon `public._prisma_migrations` ledger independently confirms exactly three distinct completed migrations:

| Migration | Started (UTC) | Finished (UTC) | Rolled back |
|---|---|---|---|
| `20261130010000_init` | 2026-12-04 01:11:06.923 | 2026-12-04 01:11:07.213 | No |
| `20261130020000_immutable_ledgers` | 2026-12-04 01:11:07.240 | 2026-12-04 01:11:07.408 | No |
| `20261130030000_order_ownership_integrity` | 2026-12-04 01:11:07.435 | 2026-12-04 01:11:07.536 | No |

All three rows have a non-null `finished_at`, null `rolled_back_at`, null error logs, and `applied_steps_count = 1`. This is the first confirmed Prisma CLI deployment and migration-ledger verification; it is distinct from the earlier manual SQL migration application described below.

## Live schema verification on the Prisma CLI branch

Read-only catalog queries on the target branch confirmed:

- **27 application tables**, excluding Prisma's own `_prisma_migrations` metadata table.
- **12 PostgreSQL enums**.
- **237 application columns**.
- **37 foreign keys**.
- **103 application indexes**, excluding the migration metadata table's index.
- **257 application constraints**, with **0 unvalidated**.
- Required `btree_gist` extension is installed.
- All five expected integrity triggers are present:
  - `order_items_append_only`
  - `order_status_history_append_only`
  - `orders_protect_snapshot`
  - `stock_movements_append_only`
  - `variant_prices_protect_history`

The application table names and all 237 column names were compared against `prisma/schema.prisma`: no missing or extra application tables or columns were found. All 237 live PostgreSQL column types also matched the corresponding Prisma scalar/native/enum types. The live schema contains 28 public tables and 104 indexes when Prisma's own migration metadata table and index are included.

## Database integrity harness (separate isolated branch)

The corrected rollback-safe `prisma/tests/database-integrity.sql` (blob SHA `649423e657e2eb6c96ede9ff5cb57f87eee1c996`) was previously executed in one Neon SQL transaction on a different isolated branch:

- Branch: `phase-2-final-migration-seed-verify-20261201`
- Branch ID: `br-falling-brook-bgy6t4cn`
- **41/41 reported checks passed; 0 failed.**
- Fixture cleanup returned zero leftovers for customers, orders, order items, order status history, stock movements, stock reservations, barcodes, addresses and carts.

This harness run followed manual, SQL-aware application of the same three versioned migration files. It is not represented as having run on the Prisma CLI branch above. The CLI branch's separate evidence is the successful Prisma migration ledger and live schema comparison.

Coverage in the 41-check harness includes inventory bounds and uniqueness; reservation quantity and inventory relationship; stock-movement direction/source shape/append-only protections; price amount, effective-period validity, overlap and history protection; order ownership, snapshots, lifecycle and deletion restrictions; order-item and status-history immutability; SKU, barcode and order-number uniqueness; address/cart ownership; and transaction rollback behavior.

## Synthetic seed verification (separate isolated branch)

On the manual SQL verification branch, synthetic seed SQL was executed and rerun idempotently. Verified counts were: 1 brand, 2 categories, 1 product, 1 variant, 1 price, 1 location, 1 inventory row, 8 candidate roles and 36 permissions. No customers, staff users, orders or role-permission assignments were seeded. Candidate role/permission data does not constitute approval of the final Phase 3 authorization matrix.

## CI, dependency security and reproducible installation

The dependency-security and lockfile remediation was completed on the separate branch `phase-2/dependency-security-remediation`. The final lockfile commit is `4cef93f1a6e3d112775d887a226209f2144001d6` (`chore: add reproducible dependency lockfile`).

GitHub Actions CI run **#68** passed on that commit: [view run](https://github.com/Nwankwojerry/HoMart/actions/runs/49497804741). The `Install and verify` job passed locked dependency installation, dependency audit, Prisma validation/client generation, typecheck, lint, unit tests, seed-safety tests and production build.

The committed lockfile contains 617 package entries. Of these, 610 contain both registry `resolved` URLs and `integrity` hashes. The seven entries without those fields are the project root record and six nested Tailwind WASM dependency records. All relevant registry Prisma packages and `effect` have registry metadata.

The reviewed dependency set remains on Prisma CLI, Prisma Client, `@prisma/config` and `@prisma/engines` 7.10.1. An override under `@prisma/config` resolves the vulnerable transitive `effect` dependency to 3.22.1. Version-specific install-script approvals are recorded only for `prisma@7.10.1` and `@prisma/engines@7.10.1`.

A fresh Codespaces installation with `npm ci --strict-allow-scripts --foreground-scripts` passed locally. The two version-pinned Prisma scripts (`prisma@7.10.1` preinstall and `@prisma/engines@7.10.1` postinstall) executed successfully; `npm install-scripts ls` reported no unreviewed scripts. The GitHub Actions workflow uses standard `npm ci`, not the strict flag, and independently passed its full CI checks.

The local `npm audit` and CI audit both reported **zero vulnerabilities** after the override. This resolves the three high-severity findings previously reported through the `prisma@7.10.1 → @prisma/config@7.10.1 → effect` dependency chain. Prisma was not downgraded, and no Prisma 8 release candidate was adopted.

The local remediation verification also passed Prisma validation/generation, typecheck, lint, **9/9 unit tests**, **7/7 seed-safety tests** and production build. The generated routes were `/`, `/_not-found` and `/health`.

The generated client output at `lib/generated/prisma/` remains ignored so generated artifacts are not accidentally committed. No application source, Prisma schema or migration files were changed by the dependency-lockfile commit.


## Approved design scope and deferred domains

The approved database design is a multi-milestone baseline. The current 27-model implementation covers the initial dependency-aware sequence: customer/staff identity references and candidate access catalogue, product catalogue and pricing, locations/inventory/movement/reservation foundation, carts, and online-order core.

The approved sequencing schedules payments/refunds, delivery/fulfilment, POS, returns, transfers, procurement/supplier invoices, inventory costing, audit/settings/content, notifications and reporting for later implementation gates. Those domains are not claimed complete in Phase 2. Open business policies remain open; in particular, the final staff role/permission matrix is reserved for the appropriate later authorization milestone.

The order-customer ownership refinement is implemented in migration `20261130030000_order_ownership_integrity`: ordinary customer deletion cannot silently null or reassign an order's customer association, and the order snapshot protection includes `customer_id`. Customer erasure/anonymisation remains a separate policy decision.

## Follow-up and sign-off

1. **Formal owner review and explicit Phase 2 sign-off:** completed. The project owner explicitly approved Phase 2 on **15 December 2026** after reviewing the database deployment, live-schema comparison, separate integrity/seed verification, dependency remediation and CI evidence.
2. Dependency security remediation is complete on the separate branch: the lockfile is committed, the `effect@3.22.1` override resolves the audited advisory path, `npm audit` reports zero vulnerabilities, and strict local installation passed with only the two version-pinned Prisma script approvals. GitHub Actions CI run #68 also passed on the final remediation commit. These checks form part of the evidence reviewed for sign-off; they do not independently replace owner approval.
3. The manual SQL integrity harness and seed verification were run on their documented separate isolated branch; do not conflate those results with the clean Prisma CLI deployment branch.

### Owner approval record

- **Decision:** Phase 2 approved as technically complete within the documented initial database implementation scope.
- **Approver:** Project owner.
- **Date:** 15 December 2026.
- **Scope boundary:** The approval covers the implemented initial database foundation and its recorded verification evidence. It does not mark deferred domains (including payments/refunds, delivery, POS, returns, procurement, inventory costing, audit/settings/content or notifications) as implemented, approve D-013, or declare the application production-ready.
- **Next gate:** Phase 3 authentication and authorization planning may proceed. D-013 must be resolved before protected staff/admin/POS operations are enabled.

**Conclusion:** The three migrations were successfully deployed and independently recorded on a clean isolated Neon branch. The live Prisma schema/table/column/type comparison and database safeguards match the expected Phase 2 baseline. The separate database-integrity harness and synthetic seed checks passed, and dependency security/reproducible-installation remediation and CI verification are complete. **Phase 2 is formally signed off by the project owner on 15 December 2026**, limited to the documented implementation scope.
