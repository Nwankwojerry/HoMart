# HoMart — Implementation Decision Register

**Document:** HOMART-IMPLEMENTATION-DECISION-REGISTER.md  
**Version:** 0.2 — execution-status refresh; decision outcomes unchanged  
**Status:** Active; decisions pending at their implementation gates  
**Prepared:** 29 November 2026  
**Execution status last updated:** 15 December 2026  
**Authority:** Approved requirements, architecture and implementation plans. This register tracks unresolved decisions; it does not override those documents.

---

## 1. Purpose

This register prevents unresolved business, operational, provider and technical choices from being silently assumed during development. Each item must be decided before the affected feature is implemented or activated. Decisions may be made in stages; a choice that is not yet blocking the current phase can remain open.

**Status definitions**
- **OPEN:** No final choice recorded.
- **PROPOSED:** A recommendation exists but has not been approved.
- **DECIDED:** Owner-approved outcome recorded.
- **BLOCKED:** Work cannot safely proceed until this decision is made.
- **DEFERRED:** Explicitly moved beyond initial launch scope.
- **PARTIALLY DECIDED:** A decision has an approved component and an explicitly recorded remainder that is still open.

## 2. Decision register

| ID | Decision | Current status | Required before | Notes / options to evaluate |
|---|---|---|---|---|
| D-001 | Guest checkout or mandatory customer account | OPEN | Checkout implementation | Support guest checkout, account-required checkout, or guest purchase with optional account creation. |
| D-002 | Payment provider | OPEN | Payment integration | Evaluate Paystack and Flutterwave for onboarding, fees, settlement, APIs, refunds, webhook reliability and operational support. |
| D-003 | Payment methods for online checkout | OPEN | Checkout/payment integration | Card, bank transfer, USSD or other supported methods; confirm provider availability and business suitability. |
| D-004 | Pay on Delivery eligibility | OPEN | COD activation | Define geographic, order-value, customer-history and product restrictions; failed-delivery handling. |
| D-005 | Delivery coverage and serviceability | OPEN | Delivery quote implementation | Define launch states/cities/areas and rules for unavailable addresses. |
| D-006 | Delivery pricing and estimates | OPEN | Customer-facing delivery quote | Flat/zone/rate-based pricing, thresholds, express/scheduled options, delivery estimate language. |
| D-007 | Delivery partner and operational workflow | OPEN | Delivery activation | Own delivery, third-party partner or hybrid; assignment, tracking, failed delivery and proof of delivery. |
| D-008 | Inventory reservation trigger and expiry | OPEN | Checkout inventory reservation | Reserve at checkout start, order creation or another point; define expiry, payment delay and release rules. |
| D-009 | Promotion eligibility and stacking | OPEN | Promotion engine | Define stacking, exclusions, caps, start/end boundaries, coupon usage and sale price interaction. |
| D-010 | Tax treatment and receipt requirements | OPEN | Final checkout/POS financial totals | Obtain appropriate Nigerian tax/accounting guidance; define inclusive/exclusive display and record requirements. |
| D-011 | Return, cancellation and refund policy | OPEN | Customer-facing returns/refund operations | Time limits, eligible conditions, delivery-fee treatment, inspection and refund timing. |
| D-012 | Refund approval thresholds | OPEN | Refund operations | Define cashier, support, manager and finance authority; thresholds and segregation of duties. |
| D-013 | Final staff roles and permission matrix | DECIDED | Protected admin/POS actions | On 15 December 2026 the owner approved the eight canonical roles, complete proposed permission grants, location-scope semantics and cross-cutting separation-of-duties/authorization rules. Stage 1 labels map as Owner/Administrator → Super Admin, Sales Staff → Cashier, Accountant → Finance Staff. See the approved `HOMART-PHASE-3-AUTHORIZATION-MATRIX-PROPOSAL.md`. Super Admin bootstrap/recovery, MFA, session lifetime and operational thresholds remain separate security/feature decisions; they do not reopen D-013. |
| D-014 | POS tender methods and verification | OPEN | POS payment completion | Cash, bank transfer, card terminal and other accepted methods; define how staff verify each tender. |
| D-015 | POS split-tender policy | OPEN | POS payment workflow | Whether a single sale can be paid by multiple tenders; treatment of partial payment and failed tender. |
| D-016 | Cashier session and cash variance rules | OPEN | Live POS operations | Opening float, cash drops, closing count, variance limits, approvals and reconciliation. |
| D-017 | POS hardware and shop connectivity | OPEN | POS production acceptance | Barcode scanner, receipt printer, cash drawer, terminal, device/browser and network requirements. |
| D-018 | Physical shop address and operating details | OPEN | Store information and launch | Verify address, opening hours, contact details and any customer-facing collection information. |
| D-019 | Click-and-collect | OPEN | Fulfilment scope decision | Keep excluded from launch unless explicitly approved and operationally supported. |
| D-020 | Initial launch domain and DNS ownership | OPEN | Production setup | Confirm domain, registrar access, DNS control and TLS setup. |
| D-021 | Object storage provider | OPEN | Product media upload | Select provider, access model, image transformations, limits, backup/retention and cost. |
| D-022 | Email and SMS providers | OPEN | Transactional notifications | Select sender/domain, delivery provider, templates, retry policy and operational ownership. |
| D-023 | Monitoring and error reporting | OPEN | Staging/production readiness | Choose tools, alert channels, severity levels, retention and access controls. |
| D-024 | Backup retention, RPO and RTO | OPEN | Production setup | Verify provider capabilities and select business-appropriate recovery objectives; test restore. |
| D-025 | Expected launch traffic and performance targets | OPEN | Performance acceptance | Estimate catalogue, concurrent users/staff, promotion spikes and measurable response targets. |
| D-026 | Launch style and observation period | OPEN | Production launch | Internal pilot, limited release or public launch; define support coverage and stabilisation window. |
| D-027 | Legal, privacy, consumer and tax review | OPEN | Public launch | Obtain appropriate professional review and publish accurate policies and business details. |
| D-028 | Procurement and inventory costing scope | DEFERRED / OPEN | Procurement feature implementation | Supplier purchasing, goods receipt, landed cost and valuation policy require a separate scope and accounting decision. |
| D-029 | Multiple active branches/locations | DEFERRED | Multi-branch activation | Schema may allow future locations; launch operates one active physical shop. |
| D-030 | Offline POS | DEFERRED | Offline POS feature work | Excluded from initial release; would require conflict-safe sync and reconciliation design. |
| D-031 | Loyalty, rewards and customer credit | DEFERRED | Future scope decision | Not included in initial launch baseline. |
| D-032 | Advanced analytics / data warehouse | DEFERRED | Future scale decision | Initial reports use transactional records; introduce separate analytics only when justified. |

## 3. Implementation sequencing

### Needed for project foundation
- D-020 domain can remain open until production setup; it does not block local development.
- D-021 and D-022 can remain open until media upload and transactional notifications are implemented.
- D-023 and D-024 must be resolved before production readiness.
- D-025 must be resolved before performance acceptance.
- No live provider credentials should be needed for early local foundation work.

### Needed before protected operations
- D-013 staff permissions must be resolved before real staff administration and POS operations are enabled.

### Needed before commerce/checkout
- D-001, D-005 through D-012 must be resolved before their respective checkout, pricing, delivery, refund and inventory behaviours are activated.
- D-002 and D-003 must be resolved before payment integration.
- D-004 must be resolved before Pay on Delivery is offered.

### Needed before POS
- D-014 through D-017 must be resolved before live POS payment and hardware acceptance.
- D-010 and D-012 affect financial and refund controls.

### Needed before public launch
- D-018, D-020, D-023 through D-027 and all applicable customer policy decisions must be closed.
- Deferred features must not appear as enabled capabilities.

## 4. Decision record template

For each decision, record:

- **ID and title**
- **Decision date**
- **Status**
- **Selected outcome**
- **Alternatives considered**
- **Rationale**
- **Business/technical impact**
- **Affected specifications and code**
- **Approver**
- **Review trigger**

Update this register and the relevant specification whenever an approved decision changes system behaviour.

## 5. Initial repository and implementation readiness findings

> **Historical snapshot — 29 November 2026.** The findings below are retained as an audit of the repository at that date. Statements that application files were absent and application coding had not started are no longer current. See Sections 6–7 for the current execution gate and status.

Based on the GitHub repository review on 29 November 2026:

- Repository: `Nwankwojerry/HoMart`
- Default branch: `main`
- Visibility: public
- Repository is not archived.
- Linked GitHub permissions include admin, maintain, push and pull.
- Project planning documents and README are present.
- Root `package.json`, Next.js configuration, TypeScript configuration, Prisma schema, and `.gitignore` were not found at the inspected paths.
- Therefore the repository currently appears to be a planning/documentation repository rather than an initialized application codebase.
- No application code, database schema or deployment configuration should be presumed to exist until verified in the user's local working copy and the repository tree.

This is a limited path-based audit, not a full recursive file-tree inspection. The next setup step should confirm the local clone state and any untracked/unpushed work before initializing the application.

## 6. Current gate

- **Phase 0 — Implementation readiness:** Complete.
- **Phase 1 — Project foundation:** Complete.
- **Phase 2 — Database schema and migration foundation:** Technical verification and dependency-security/reproducible-installation remediation complete; formally approved by the project owner on 15 December 2026 within the documented initial database scope.
- **Phase 3 — Authentication, staff identity and authorization:** Phase 2 sign-off and D-013 are complete. The owner approved the eight-role structure and its permission matrix on 15 December 2026. Phase 3 implementation is active on `phase-3/authentication-foundation`.
- **Current decision gates:** Super Admin bootstrap/recovery, MFA, session lifetimes/revocation expectations and operation-specific approval thresholds remain separate open items. They must be resolved before enabling the relevant privileged staff workflows; they do not block work on the general authentication foundation.

The Phase 2 approval and D-013 decision do not silently approve any other decision in Section 2.

## 7. Current repository and execution snapshot — 15 December 2026

- Repository: `Nwankwojerry/HoMart`.
- Current verification branch: `phase-2/dependency-security-remediation`.
- Dependency lockfile commit: `4cef93f1a6e3d112775d887a226209f2144001d6` (`chore: add reproducible dependency lockfile`).
- GitHub Actions CI run #68 passed on that commit: [view run](https://github.com/Nwankwojerry/HoMart/actions/runs/49497804741).
- The committed dependency lockfile records Prisma 7.10.1 and the approved `effect@3.22.1` override under `@prisma/config`. Version-pinned install-script approvals are retained for `prisma@7.10.1` and `@prisma/engines@7.10.1`.
- A clean Codespaces install using `npm ci --strict-allow-scripts --foreground-scripts` passed locally; only the two explicitly version-pinned Prisma install scripts ran. `npm audit` reported zero vulnerabilities and `npm install-scripts ls` reported no unreviewed scripts.
- Local verification passed Prisma validation/generation, typecheck, lint, 9/9 unit tests, 7/7 seed-safety tests and production build. The GitHub Actions workflow independently passed its standard locked install, audit and full quality/build checks.
- Phase 2 database evidence is consolidated in `PHASE-2-DATABASE-VERIFICATION-REPORT.md`. It documents the separate isolated Neon CLI-deployment branch and SQL-integrity/seed-verification branch. The parent development branch and production were not migrated.
- The project owner formally signed off Phase 2 on 15 December 2026; the approval and scope boundary are recorded in `PHASE-2-DATABASE-VERIFICATION-REPORT.md`.
- Phase 3 implementation is active on `phase-3/authentication-foundation`. D-013 was decided on 15 December 2026; the owner-approved role and permission baseline is in `HOMART-PHASE-3-AUTHORIZATION-MATRIX-PROPOSAL.md`.

The 29 November path-based repository audit in Section 5 is historical and must not be used as the current repository inventory.