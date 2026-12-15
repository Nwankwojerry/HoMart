# HoMart

**A multi-category online retail platform for Nigeria.**

HoMart is a single-business retail platform combining an online storefront with a physical-shop point-of-sale workflow. It is being developed as a professional portfolio application with a foundation intended to support future production use and rebranding.

> **Working tagline:** Home. Lifestyle. Gadgets. Everyday Essentials.

## Business model

- One retail business managing multiple product departments.
- One online storefront and one active physical shop in the initial launch baseline.
- Shared catalogue and inventory across online and POS sales.
- Home delivery for online orders; connected POS for walk-in sales.
- Nigerian Naira (₦ / NGN) as the initial operating currency.
- No third-party sellers or multi-vendor marketplace in the initial scope.

## Initial product departments

1. **Groceries** — packaged foodstuff, beverages, snacks and cooking ingredients. Fresh produce, meat and fish are excluded initially.
2. **Home & Living** — furniture, lighting and home décor.
3. **Kitchen & Dining** — cookware, utensils and kitchen accessories.
4. **Home Appliances** — fans, blenders, irons, microwaves and related appliances.
5. **Electronics & Gadgets** — smartphones, speakers, headphones, chargers, smartwatches and accessories.
6. **Personal Lifestyle** — watches, bags and personal accessories.
7. **Storage & Organisation** — shelves, organisers and storage boxes.
8. **Everyday Essentials** — cleaning supplies, toiletries and household essentials.

The final catalogue and availability remain subject to the business.

## Planned capabilities

### Customer experience
- Responsive homepage, department navigation and product discovery.
- Search, filtering, sorting and product detail pages.
- Shopping cart and checkout.
- Customer accounts and order history/tracking.
- Online payment and Pay on Delivery, subject to approved policies.
- Order communication and customer support information.

### Business operations
- Protected administration and staff permissions.
- Product, category, media, pricing and inventory management.
- Online order and delivery processing.
- Connected POS for in-store sales.
- Payment, return/refund and reconciliation workflows.
- Operational reporting and audit history.

Capabilities will be introduced in controlled phases. Features with unresolved business or operational policies will not be activated by assumption.

## Technology stack

| Area | Direction |
|---|---|
| Application | Next.js |
| Language | TypeScript |
| Styling | Tailwind CSS |
| Database | PostgreSQL (Neon) |
| ORM | Prisma ORM 7 |
| Authentication | Better Auth |
| Payments | Paystack or Flutterwave — decision pending |
| Hosting | Vercel |
| Version control | Git and GitHub |

Payment provider and operational decisions remain open in the implementation decision register.

## Project documents

- `HOMART-REQUIREMENTS-SPECIFICATION.md` — approved requirements baseline.
- `HOMART-UI-UX-ARCHITECTURE-SPECIFICATION.md` — approved UI/UX and architecture baseline.
- `HOMART-IMPLEMENTATION-ROADMAP.md` — approved execution roadmap.
- `HOMART-IMPLEMENTATION-DECISION-REGISTER.md` — open, proposed and deferred implementation decisions.
- `docs/DEVELOPMENT-WORKFLOW.md` — branch, review, environment and verification workflow.
- `docs/DATABASE-SETUP.md` — Prisma and Neon environment setup.
- `PHASE-2-DATABASE-VERIFICATION-REPORT.md` — authoritative Phase 2 database and dependency-remediation evidence, formally signed off on 15 December 2026.
- `HOMART-AUTHENTICATION-SECURITY-PLAN.md` — approved authentication and security implementation baseline.
- `HOMART-PHASE-3-AUTHORIZATION-MATRIX-PROPOSAL.md` — owner-approved eight-role permission matrix and authorization rules.
- `PHASE-2-VERIFICATION-REPORT.md` — historical 1 December 2026 verification snapshot; superseded for current deploy status by the authoritative report.

## Current implementation status

- **Planning stages 1–3:** Complete and approved.
- **Phase 0 — Implementation readiness:** Complete. Repository structure, branch workflow, Codespaces development environment and isolated database strategy are established.
- **Phase 1 — Project foundation:** Complete. The application skeleton, homepage, health endpoint, currency utility, tests, typecheck, lint, production build and GitHub CI foundation are in place.
- **Phase 2 — Database schema and migration foundation:** Complete and formally signed off by the project owner on 15 December 2026. The approved initial schema and three migrations were deployed and verified on a dedicated isolated Neon branch. A separate isolated branch passed the 41/41-check database integrity harness and synthetic seed/idempotency verification. The parent development Neon branch and production were not migrated.
- **Phase 2 dependency security and reproducible installation:** Remediation committed on `phase-2/dependency-security-remediation` at `4cef93f1a6e3d112775d887a226209f2144001d6`. The lockfile is committed; Prisma remains at 7.10.1; the `@prisma/config` override resolves `effect@3.22.1`; version-pinned Prisma install-script approvals and strict local clean-install verification passed. GitHub Actions CI run [#68](https://github.com/Nwankwojerry/HoMart/actions/runs/49497804741) passed, including dependency installation/audit, Prisma checks, typecheck, lint, tests, seed-safety and production build.
- **Phase 3 — Authentication, staff identity and authorization:** Active on `phase-3/authentication-foundation`. D-013 and the eight-role permission matrix were approved on 15 December 2026. Better Auth integration and server-side RBAC are the next implementation work; remaining MFA, Super Admin bootstrap/recovery and session policies remain gated.
- **Production deployment:** Not configured. HoMart is not production-ready; no live payment collection, public customer traffic or live POS operation is authorised.

The detailed evidence and exact isolation boundaries are recorded in `PHASE-2-DATABASE-VERIFICATION-REPORT.md`.
## Scope boundaries

Initial launch planning assumes one business, one active physical shop, one online storefront, shared catalogue/inventory, packaged groceries and approved non-perishable departments, online delivery and connected POS.

The following are not assumed for initial launch: multi-vendor marketplace, active multi-branch operations, offline POS, fresh produce/meat/fish, loyalty/rewards, advanced BI, supplier portal, complex procurement/accounting suite or native mobile apps.

## Rebranding

Store identity, logo, colours, contact details, policies and domain should be configurable and kept separate from core commerce logic where practical.

## License

No license has been selected. All rights are reserved by the repository owner unless and until a license is added.


## Synthetic development seed

The database seed creates only clearly synthetic catalogue fixtures (demo brand, demo categories, demo product/SKU, demo price, demo shop location, and inventory). It is idempotent and intentionally does not create customer or staff identities.

Run only against an isolated HoMart development or test database after Prisma client generation:

```bash
DATABASE_URL=<dev-branch-url> DIRECT_URL=<dev-branch-direct-url> HOMART_SEED_ALLOW=1 HOMART_SEED_TARGET=development NODE_ENV=development npm run db:seed
```

The script requires the `homart` database, a Neon or local host, explicit seed opt-in, and a development/test target. It refuses production mode and does not contain credentials. Never point it at a live/production database.

## Phase 2 database verification

Run catalog assertions after applying the three initial Phase 2 migrations on a disposable test branch:

```sql
-- Execute the contents of prisma/tests/schema-integrity.sql
```

The assertions check the expected table/enum counts, core inventory/cart/price constraints, reservation foreign key, append-only triggers, and immutable order ownership. Migration files are versioned under `prisma/migrations`.
