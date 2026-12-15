# HoMart — Consolidated Implementation Roadmap

**Document:** HOMART-IMPLEMENTATION-ROADMAP.md  
**Project:** HoMart  
**Version:** 1.1 — execution-status update; approved scope and sequencing unchanged  
**Status:** Approved by project owner  
**Prepared:** 29 November 2026  
**Execution status last updated:** 15 December 2026  
**Planning status:** Stage 3 — Implementation Planning is complete; all eight planning milestones have been approved.  
**Execution status:** Phase 0 and Phase 1 are complete. Phase 2 database technical verification and dependency-security/reproducible-installation remediation are complete; the project owner formally signed off Phase 2 on 15 December 2026. Phase 3 is active on `phase-3/authentication-foundation`; D-013 (staff roles and permission matrix) was approved on 15 December 2026.

---

## 1. Purpose

This roadmap consolidates the approved requirements, UI/UX and architecture, database, security, commerce, storefront, checkout, administration/POS, and testing/deployment plans into one practical build sequence.

It is the execution guide for turning the approved plans into a working HoMart application. It does not silently resolve business decisions that the approved plans intentionally left open. Those decisions must be settled at the relevant implementation gate and recorded before affected functionality is built or activated.

The roadmap is a proposal for the next execution phase. This roadmap is approved by the project owner and is the execution baseline for implementation.

## 2. Approved planning baseline

The following planning work is complete and approved:

| Planning area | Baseline |
|---|---|
| Stage 1 — Requirements | Approved requirements specification |
| Stage 2 — UI/UX and technical architecture | Approved architecture and design direction |
| Stage 3.2 — Database design | Approved database design baseline |
| Stage 3.3 — Authentication and security | Approved authentication/security plan |
| Stage 3.4 — Core commerce engine | Approved core commerce plan |
| Stage 3.5 — Storefront | Approved storefront implementation plan |
| Stage 3.6 — Checkout, orders, payments and delivery | Approved checkout and fulfilment plan |
| Stage 3.7 — Administration and POS | Approved administration/POS plan |
| Stage 3.8 — Testing, deployment and launch | Approved testing/deployment/launch plan |

The approved plans remain authoritative for their respective subject areas. If this roadmap conflicts with a detailed approved plan, the detailed plan takes precedence until the owner approves a documented change.

## 3. Delivery principles

1. Build a modular monolith first; do not introduce microservices without demonstrated need.
2. Use one shared catalogue, price and inventory foundation across online and POS channels.
3. Keep online orders and physical POS sales as distinct transaction workflows.
4. Enforce authorization and business rules on the server.
5. Treat payment, inventory, refunds and historical transaction records as high-risk domains.
6. Use migrations, tests and reviewable commits for changes.
7. Do not activate real payment collection, production customer traffic or live POS operations before the relevant launch gates pass.
8. Keep launch scope deliberately narrow; defer optional capabilities rather than destabilising core purchase journeys.
9. Preserve historical purchase snapshots and append-only financial/stock histories.
10. Record every material decision and update affected specifications when implementation reveals a necessary change.

## 4. Recommended execution phases

### Phase 0 — Implementation readiness and decision register

**Current status:** Complete. The repository, branch workflow, Codespaces development environment, application configuration and isolated database strategy have been established. The initial 29 November repository inspection is preserved as a historical snapshot in the decision register and is no longer the current repository state.

**Goal:** Make sure the repository, access, environment plan and implementation gates are ready before feature development.

Tasks:
- Review repository structure and current branch state.
- Confirm the primary development workflow and protected main-branch approach.
- Establish issue/PR conventions and definition-of-done checklist.
- Create a decision register from all approved plans' open decisions.
- Assign each decision an owner, deadline/gate and affected feature.
- Identify decisions that block the foundation versus decisions that can wait.
- Confirm that no production secrets or live customer data are used in development.
- Establish a clean, isolated development database strategy.

Exit criteria:
- Repository and branch workflow verified.
- Development environment approach documented.
- Open decisions catalogued with implementation gates.
- No unresolved decision is silently treated as approved.
- Owner authorises the foundation work.

### Phase 1 — Project foundation

**Current status:** Complete. The Next.js/TypeScript application foundation, homepage, health endpoint, currency utility, test/lint/typecheck/build setup and GitHub Actions CI are implemented and verified. This completion does not imply that storefront, checkout, admin or POS business features are complete.

**Goal:** Establish a reliable, testable application skeleton.

Tasks:
- Initialise the agreed Next.js + TypeScript application structure.
- Configure Tailwind and shared design tokens based on approved visual direction C (Contemporary Retail), while retaining the ability to evaluate A or B before final visual implementation if the owner requests.
- Configure linting, formatting, typechecking and test runner.
- Establish environment-variable validation and safe example environment file.
- Configure Prisma and isolated PostgreSQL/Neon development connection.
- Add health-check and basic error-handling conventions.
- Establish shared layout, navigation shells and accessible UI primitives.
- Configure GitHub CI checks and preview deployment without production secrets.
- Add initial documentation for local setup and contribution workflow.

Exit criteria:
- Application starts locally.
- CI checks run on pull requests.
- Typecheck, lint and production build pass.
- Development database connection is isolated and verified.
- No production credentials are committed or exposed.
- Base layouts are accessible and responsive.

### Phase 2 — Database schema and migration foundation

**Current status:** Complete and formally signed off by the project owner on 15 December 2026. The approved initial schema and three migrations were deployed with `prisma migrate deploy` on a dedicated empty Neon verification branch. The live schema was compared with the Prisma schema. A separate isolated branch passed 41/41 database integrity checks and synthetic seed/idempotency verification. Dependency remediation is committed on `phase-2/dependency-security-remediation`; strict local `npm ci` with version-pinned Prisma script approvals passed, and GitHub Actions CI run #68 passed on commit `4cef93f1a6e3d112775d887a226209f2144001d6`. The parent development Neon branch and production were not migrated. The sign-off is limited to the implemented initial database foundation; later domains remain deferred. See `PHASE-2-DATABASE-VERIFICATION-REPORT.md`.

**Goal:** Implement the approved relational model in controlled increments.

Tasks:
- Translate the approved database design into Prisma schema models.
- Reconcile canonical ownership and avoid duplicate sources of truth, especially:
  - one shared payments model for online orders and POS sales, with exactly one owning transaction;
  - one canonical receipt-number source, with reprint/issuance records separated from the sale if needed;
  - distinct return and refund processes;
  - shared stock movement history.
- Add PostgreSQL constraints and indexes, including constraints Prisma cannot express directly through reviewed SQL migrations.
- Add seed data for synthetic categories, products, variants, roles and permissions.
- Add migration validation and database reset/seed instructions.
- Test referential integrity, uniqueness, deletion/archive behaviour and snapshots.
- Document schema decisions where the approved conceptual model requires a concrete relational choice.

Exit criteria:
- Schema matches the approved design or has documented approved refinements.
- Migrations apply cleanly to a fresh isolated database.
- Constraints prevent invalid core records.
- Seed data is synthetic and repeatable.
- Migration tests pass.

### Phase 3 — Authentication, staff identity and authorization

**Current status:** In progress on `phase-3/authentication-foundation`. Phase 2 was formally signed off and D-013 was decided on 15 December 2026. The owner-approved eight-role permission matrix is documented in `HOMART-PHASE-3-AUTHORIZATION-MATRIX-PROPOSAL.md`. Work now begins with Better Auth/Prisma integration, identity linking, customer-only public registration and deny-by-default server authorization. Super Admin bootstrap/recovery, MFA, session lifetime and operation-specific approval thresholds remain separate gates before the corresponding privileged workflows are enabled.

**Goal:** Secure customer and staff access before exposing protected business operations.

Tasks:
- Implement the approved authentication solution and session lifecycle.
- Separate authentication identity from customer/staff business profiles.
- Implement server-side authorization helpers and permission checks.
- Implement staff role, permission and optional location-scope assignment.
- Protect admin and POS routes and server actions.
- Implement customer ownership checks for account and order data.
- Add account recovery, verification and abuse controls according to the approved plan.
- Add audit events for privileged role/permission changes.
- Add tests for unauthenticated, unauthorized, cross-customer and privilege-escalation cases.

Exit criteria:
- Protected endpoints deny by default.
- Customer and staff authorization boundaries pass tests.
- Users cannot self-assign privileges.
- Role assignment and sensitive actions are audited.
- No protected route relies solely on client-side hiding.

### Phase 4 — Core catalogue, pricing and inventory services

**Goal:** Build the shared product and stock foundation used by every sales channel.

Tasks:
- Implement categories, brands, products, variants, SKUs and barcodes.
- Implement product attributes and image references.
- Implement effective-dated variant prices.
- Implement inventory by location and stock movement records.
- Implement atomic stock adjustment and availability calculation.
- Implement reservations with explicit lifecycle only after the reservation policy is approved.
- Implement promotions after stacking, eligibility and discount rules are settled.
- Implement low-stock views and initial inventory reporting.
- Add concurrency tests for simultaneous online/POS stock consumption.
- Add supplier receiving and stock transfers only after their detailed policies and scope are approved.

Exit criteria:
- Product/variant catalogue is manageable through protected services.
- Prices are calculated server-side.
- Inventory quantity changes always have traceable movements.
- Concurrency tests demonstrate the approved no-oversell behaviour.
- Historical sale snapshots are independent of later catalogue edits.

### Phase 5 — Storefront experience

**Goal:** Deliver the public shopping experience on top of real catalogue services.

Tasks:
- Implement responsive homepage and approved merchandising sections.
- Implement department/category browsing.
- Implement search, filtering, sorting and pagination.
- Implement product detail pages, variants, availability and image galleries.
- Implement cart and guest/session cart behaviour according to the approved checkout policy.
- Implement customer registration/sign-in integration.
- Add SEO metadata, accessible interactions, loading/empty/error states.
- Verify mobile and desktop behaviour.

Exit criteria:
- Public catalogue pages expose only active/published products.
- Search and navigation work against actual database records.
- Product variants and prices are accurate.
- Cart state behaves correctly across the approved guest/account flows.
- Accessibility and responsive checks pass.

### Phase 6 — Checkout, orders, payments and delivery

**Goal:** Complete reliable online order placement and fulfilment.

Tasks:
- Finalise checkout-blocking policies: guest checkout, delivery zones/rates, payment methods, COD eligibility and stock reservation timing.
- Implement address/contact validation and order snapshots.
- Implement server-side totals, discounts, delivery fee and tax handling.
- Implement order creation and order status history.
- Implement inventory reservation and safe release/consumption lifecycle.
- Select and integrate a payment provider only after business/provider onboarding decisions.
- Implement verified, idempotent payment callbacks and reconciliation.
- Implement delivery records, status history and tracking references.
- Implement order cancellation, returns and refund handoffs according to policy.
- Implement customer order history/status and transactional notifications.

Exit criteria:
- Order totals are calculated on the server.
- Payment success is based on verified provider evidence.
- Duplicate callbacks/retries do not duplicate payments or stock effects.
- Inventory reservations and releases follow the approved lifecycle.
- Customer can follow the approved order status journey.
- Delivery and payment exceptions are traceable.

### Phase 7 — Administration and operational workflows

**Goal:** Give authorised staff safe control over the business.

Tasks:
- Implement permission-aware admin navigation and dashboard.
- Implement product, category, brand, media and price administration.
- Implement promotions and content management.
- Implement inventory views, adjustments, goods receiving and transfers where launch scope approves them.
- Implement online order and delivery queues.
- Implement customer support views with privacy controls.
- Implement payment, reconciliation, return and refund administration.
- Implement staff management, roles and audit log views.
- Implement reports with documented metric definitions and permission-controlled exports.

Exit criteria:
- Every privileged operation is server-authorised and audited.
- Staff see only the data/actions allowed by their permissions and location scope.
- Inventory, orders, payments and refunds reconcile to underlying records.
- Sensitive customer data is appropriately restricted.

### Phase 8 — Connected POS

**Goal:** Enable reliable walk-in sales using shared commerce and inventory services.

Tasks:
- Finalise POS tender types, transfer/card verification, split tender and cash-session policies.
- Confirm actual shop device/network requirements and select scanner/printer/terminal hardware.
- Implement cashier session open/close and cash reconciliation.
- Implement barcode, SKU and product search.
- Implement sale cart, server-side price/discount validation and stock checks.
- Implement payment tender records and sale completion.
- Implement unique receipts, printing/digital delivery and reprints.
- Implement controlled void/reversal, returns and refunds.
- Test concurrent online and in-store purchases.
- Test on the actual selected hardware in a non-production environment.

Exit criteria:
- POS sale, payment/tender, inventory movement and receipt records are consistent.
- Duplicate submissions cannot create duplicate sales.
- Cashier cannot sell in a closed/unauthorised session.
- Payment verification follows the approved method.
- Printer/network failures do not lose or duplicate completed sales.
- Actual hardware acceptance tests pass.

### Phase 9 — Quality assurance, staging and production readiness

**Goal:** Demonstrate that HoMart is secure, reliable and operationally supportable.

Tasks:
- Complete unit, integration, end-to-end, concurrency and permission tests.
- Complete accessibility, responsive, performance and security reviews.
- Validate migrations and test database restoration.
- Configure staging with isolated data and provider sandbox.
- Test webhook failures, delayed events and reconciliation.
- Complete staff acceptance testing and training.
- Finalise legal/customer policy pages and business details with appropriate review.
- Configure monitoring, alerting, backups and incident runbooks.
- Confirm production domain, secrets, object storage and environment separation.
- Prepare release candidate and known-issues register.

Exit criteria:
- No unresolved critical launch blocker.
- Backup restoration is proven.
- Payment, inventory, auth and POS risk suites pass.
- Operational ownership and support procedures are assigned.
- Owner signs off production readiness.

### Phase 10 — Controlled launch and stabilisation

**Goal:** Release safely and learn from real operations.

Tasks:
- Obtain explicit production launch approval.
- Promote the tested release commit.
- Activate only approved production payment/delivery methods.
- Reconcile initial stock and confirm product prices.
- Monitor errors, orders, payment events, fulfilment and inventory closely.
- Review support issues, delivery failures, refunds and POS variances.
- Pause affected functions safely if a critical incident occurs.
- Maintain a prioritised post-launch defect/improvement backlog.

Exit criteria:
- Core customer and staff journeys operate reliably.
- Payments, stock and POS records reconcile.
- No unresolved critical incident.
- Stabilisation review is completed and next priorities are approved.

## 5. Critical decision gates

The following decisions must be resolved before the affected feature is implemented or activated. They are not all prerequisites for the initial project foundation.

| Decision | Must be settled before |
|---|---|
| Guest checkout vs required account | Checkout implementation |
| Payment provider and provider onboarding | Payment integration / live activation |
| Delivery zones, rates, coverage and estimates | Customer-facing delivery quote |
| COD eligibility and failed-delivery rules | COD activation |
| Stock reservation timing and expiry | Checkout inventory reservation |
| Tax calculation and legal receipt requirements | Final order/POS totals and receipts |
| Promotion stacking and eligibility | Promotion engine |
| Staff role/permission matrix | Protected admin/POS operations |
| Refund thresholds and approval paths | Refund operations |
| POS tender types and verification | POS payment completion |
| Split tender and credit/partial-payment policy | POS payment workflow |
| Cash float, variance and session rules | Live POS operations |
| POS hardware and shop network | POS production acceptance |
| Domain, provider plans, backup RPO/RTO | Production setup |
| Privacy, returns, terms and consumer policy | Public launch |
| Delivery partner and operational ownership | Delivery activation |

The decision register should record: decision ID, question, options, selected outcome, rationale, approver, date, affected specification, implementation dependency and review trigger.

## 6. Build order and dependency rules

The build order is intentionally not identical to the order in which pages appear in the UI.

- Authentication and authorization must precede protected admin/POS features.
- Database constraints and transaction services must precede workflows that write financial or stock records.
- Catalogue and inventory services must precede storefront product availability and POS lookup.
- Checkout and order services must precede staff order processing.
- Payment provider integration must follow provider selection and sandbox setup.
- POS sale completion must use the same inventory and pricing services as online sales.
- Reports must derive from stable transaction records and documented metric definitions.
- Production launch must follow staging acceptance, backup restore validation and owner sign-off.

## 7. Scope control

### Initial launch baseline
- One retail business and one active physical shop.
- One public online storefront.
- Shared product catalogue and inventory.
- Packaged groceries and the approved non-perishable product departments from the requirements baseline.
- Online delivery, with serviceability governed by configured rules.
- Connected POS; offline POS excluded.
- Role-based staff access.
- Core order, payment, delivery, return/refund and operational reporting.
- NGN as initial operating currency.

### Not assumed for initial launch
- Multi-vendor marketplace.
- Active multi-branch operations.
- Offline POS.
- Fresh produce, meat or fish.
- Loyalty/rewards.
- Advanced BI/data warehouse.
- Automated WhatsApp/SMS campaigns.
- Supplier portal.
- Complex procurement/accounting suite.
- Native mobile apps.
- Unapproved credit/instalment or sales-on-account features.

A future capability may be added through an explicit scope change with impact assessment.

## 8. Definition of done for each implementation milestone

A milestone is not complete merely because the UI or API exists. It must include:
- Approved scope and acceptance criteria.
- Server-side validation and authorization.
- Database integrity and migration safety.
- Unit/integration tests for business rules.
- End-to-end tests for critical user journeys where applicable.
- Loading, empty, error and retry behaviour.
- Accessibility and responsive checks for user-facing interfaces.
- Audit/history coverage for sensitive business actions.
- Documentation and environment configuration.
- Typecheck, lint and production build passing.
- Reviewable commit/PR and evidence of verification.
- Known limitations recorded.
- Owner approval where the milestone is a formal approval gate.

## 9. Change control

If implementation requires a change to an approved plan:
1. Identify the requirement or technical constraint that necessitates the change.
2. Explain the alternatives and impact on cost, risk, scope and dependencies.
3. Update the relevant decision register entry.
4. Update the affected specification before implementing a material change.
5. Obtain owner approval for changes that alter business behaviour, launch scope, data handling, payment, inventory, security or user experience.
6. Keep the change traceable through a commit and test evidence.

Small implementation details that do not alter approved behaviour may be decided during development and documented in the relevant code/design notes.

## 10. Immediate next actions

1. Phase 2 owner review and formal sign-off are complete; retain the evidence and scope boundaries in `PHASE-2-DATABASE-VERIFICATION-REPORT.md`.
2. Phase 3 is active. D-013 is decided; use the owner-approved matrix and authentication/security plan as implementation baselines.
3. Implement Better Auth identity/session foundations and server-side RBAC in dependency order. Keep protected operations deny-by-default; do not enable privileged workflows until their separate bootstrap, MFA, session and operational approval gates are resolved and tested.
4. Keep all later phases behind their documented decision, testing and owner-approval gates. Do not activate production payments, public traffic or live POS operations before Phase 9/10 launch gates pass.
## 11. Approval record

**Approval record:** Approved by the project owner on 29 November 2026 following the instruction to continue. Version 1.0 is the approved execution baseline. This approval authorises the implementation-readiness and foundation phases, subject to the phase gates and decision controls in this document; it does not authorise production launch.
