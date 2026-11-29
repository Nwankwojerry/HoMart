# HoMart — Testing, Deployment & Launch Plan

**Document:** HOMART-TESTING-DEPLOYMENT-LAUNCH-PLAN.md  
**Project:** HoMart  
**Version:** 1.0  
**Status:** Approved by project owner  
**Stage:** Stage 3 — Implementation Planning  
**Milestone:** 3.8 — Testing, Deployment & Launch Planning  
**Prepared:** 29 November 2026  
**Approved:** 29 November 2026  
**Approval:** Explicit project-owner approval received.  
**Depends on:** Approved Stage 1 Requirements Specification, Stage 2 UI/UX & Technical Architecture Specification, Stage 3.2 Database Design Specification, Stage 3.3 Authentication & Security Plan, Stage 3.4 Core Commerce Engine Plan, Stage 3.5 Storefront Plan, Stage 3.6 Checkout/Orders/Payments/Delivery Plan and Stage 3.7 Administration/POS Plan.

---

## 1. Purpose and status

This plan defines how HoMart will be validated, deployed, operated and released safely. It covers engineering quality gates, test environments, database migrations, security/privacy checks, payment and inventory verification, POS hardware validation, backups, monitoring, incident response, launch readiness and post-launch support.

This is a planning document only. It does not deploy an application, create production infrastructure, configure real payment credentials, send customer communications or declare the system ready for launch. This document is the approved Stage 3.8 planning baseline.

## 2. Release philosophy

HoMart should launch only when the core customer purchase journey and staff operational workflows are reliable, secure and supportable.

Release principles:
- No direct unreviewed production changes.
- No production deployment with failing critical tests.
- No production payment activation before provider onboarding, webhook verification and reconciliation tests are complete.
- No stock-sensitive feature release without concurrency and transaction-integrity tests.
- No POS launch before selected devices and payment workflows are tested in the actual shop environment.
- No migration that risks production data without a verified backup and recovery plan.
- No feature is considered complete solely because its page renders; its server-side permissions, data integrity, failure paths and operational behaviour must also be tested.
- Release in controlled increments, with a rollback or mitigation plan for every material change.

## 3. Environments and release channels

Proposed environments:

### 3.1 Local development
- Developer workstation or Codespaces.
- Local/test database or isolated Neon development branch.
- Test-only credentials and payment-provider sandbox.
- Seed data that contains no real customer information.
- Fast unit and integration test feedback.

### 3.2 Preview / pull-request environment
- Isolated preview deployment for code review and UI verification.
- Non-production database branch or safe test database.
- No production secrets or live payment credentials.
- Seeded synthetic users and products.
- Automated checks run before merge.
- Preview links shared only with authorised reviewers where sensitive operational functionality is present.

### 3.3 Staging
- Production-like configuration and infrastructure.
- Separate database and object-storage namespace.
- Payment-provider sandbox.
- Controlled test staff and customer accounts.
- Representative catalogue and operational test data, synthetic or appropriately anonymised.
- End-to-end testing of storefront, admin, checkout, payment callbacks, delivery workflows and POS.
- Explicit release candidate sign-off.

### 3.4 Production
- Real customer and business data.
- Production payment credentials and provider webhooks only after explicit activation approval.
- Least-privilege access and monitored operations.
- Backups and tested restore procedure.
- Controlled migrations and deployments.
- No test accounts, sample inventory or fake transactions mixed with live business records.

Environment separation must include database, credentials, object storage, webhook endpoints, email/SMS providers and analytics. A preview deployment must never accidentally point at production data or send real customer notifications.

## 4. Proposed deployment platform and architecture

Stage 2 identified Next.js, TypeScript, PostgreSQL/Neon, Prisma, Better Auth, Vercel and GitHub as the proposed stack. This plan assumes those remain the working architecture, subject to platform verification during foundation implementation.

Responsibilities:
- **GitHub:** source control, pull requests, code review, issue tracking and release history.
- **Vercel:** application preview/staging/production deployment, build output and runtime observability as supported by the selected plan.
- **Neon/PostgreSQL:** relational application data, isolated branches/environments and database backup/recovery capabilities as configured.
- **Object storage:** product images and other uploaded assets; provider to be selected and configured.
- **Payment provider:** payment initiation, verified callbacks and refund operations; provider selection remains a gate.
- **Email/SMS provider:** transactional communications; providers remain to be selected.

Do not assume a platform feature, retention period, plan entitlement or price without checking current vendor terms at implementation time. Record provider-specific decisions and operational limits in the deployment runbook.

## 5. Source control and change management

Required workflow:
1. Work on a focused feature branch.
2. Keep changes scoped and reviewable.
3. Run local checks and tests.
4. Open a pull request with purpose, risk, test evidence and screenshots where useful.
5. Review schema changes, permissions, financial logic and inventory effects carefully.
6. Run CI checks.
7. Merge only after required checks pass.
8. Deploy to preview/staging.
9. Perform acceptance checks.
10. Promote a known commit to production under the release procedure.

Protect the main branch where supported. Require review for high-risk changes, especially authentication, authorization, payments, inventory, refunds, data migrations and secrets. Use meaningful commit messages and tags/releases to identify production versions.

Hotfixes must follow a documented expedited review and verification path; urgency does not justify untracked production edits.

## 6. Continuous integration quality gates

Every pull request should run, as applicable:
- Dependency installation using the committed lockfile.
- Formatting check.
- ESLint or configured lint checks.
- TypeScript typecheck.
- Unit tests.
- Integration tests.
- Database schema validation.
- Migration validation against an isolated database.
- Build.
- Security/dependency checks.
- Targeted end-to-end tests for affected critical workflows.

Required checks should be deterministic and should not depend on production services. Secrets must be provided through protected environment configuration, not committed files.

A failing critical check blocks merge unless an authorised, documented exception is approved and the risk is explicitly accepted. Skipped tests must be visible and justified.

## 7. Test strategy

Use a layered strategy:

### 7.1 Unit tests
Test isolated business rules:
- Money arithmetic, decimal precision and rounding.
- Promotion eligibility and discount limits.
- Delivery serviceability and fee calculation.
- Order status transition rules.
- Payment state transitions.
- Permission evaluation.
- Inventory availability and reservation calculations.
- Refund balance calculation.
- Receipt numbering and formatting.
- Validation and normalisation.

### 7.2 Integration tests
Test database-backed workflows:
- Product, variant, category and price persistence.
- Customer/address and cart lifecycle.
- Order placement and snapshots.
- Inventory reservation, consumption and release.
- Verified payment event processing and idempotency.
- POS sale, tender and stock movement.
- Return inspection, restocking and refund handoff.
- Role assignments and server-side authorization.
- Audit events and notification queue behaviour.

### 7.3 End-to-end tests
Exercise realistic journeys:
- Browse/search product and add to cart.
- Complete an approved signed-in or guest checkout path.
- Test sandbox payment success, failure and delayed callback.
- View order status and delivery updates.
- Staff processes an online order.
- Cashier opens a session, scans/adds product, accepts payment and issues receipt.
- Inventory changes made by POS are reflected in storefront availability.
- Staff with insufficient permissions is blocked.
- Customer cannot access another customer's order.
- Refund/return workflow follows approvals.

### 7.4 Manual exploratory tests
Use manual review for:
- Visual quality and responsive behaviour.
- Accessibility with keyboard and assistive technology.
- Nigerian address entry and real operational terminology.
- Actual scanner, printer, cash drawer and payment terminal behaviour.
- Staff usability and counter speed.
- Customer comprehension of fees, delivery estimates and payment choices.

Manual tests must have documented scenarios and outcomes, not informal “looks fine” sign-off.

## 8. Critical risk-based test suites

### 8.1 Inventory and concurrency
- Simultaneous online and POS attempts for the final unit.
- Multiple checkouts for limited stock.
- Reservation expiry while payment is delayed.
- Duplicate order placement and retries.
- Duplicate or out-of-order payment callbacks.
- Stock adjustment while an order is being placed.
- Return inspection and restock race conditions.
- Transfer dispatch/receipt and partial transfer handling.

Acceptance: no overselling beyond the explicitly approved policy; every quantity change is traceable; failed operations do not leave partial state.

### 8.2 Payments and financial correctness
- Tampered client totals.
- Amount/currency/provider reference mismatch.
- Invalid webhook signature.
- Duplicate webhook event.
- Provider timeout and delayed response.
- Payment successful at provider but local update failed.
- Refund retry and duplicate submission.
- Partial refunds and refundable-balance cap.
- COD amount due, collected and remitted.
- POS split-tender arithmetic if enabled.
- Reconciliation mismatch.

Acceptance: money is calculated server-side using decimal arithmetic; no browser-only success can confirm payment; all payment/refund outcomes are traceable and reconcilable.

### 8.3 Authentication and authorization
- Signed-out access to protected admin/POS routes.
- Customer attempting staff endpoints.
- Staff accessing another role's protected operation.
- User attempting to self-assign a role.
- Location-scoped staff accessing another location.
- Customer attempting to read or change another customer's order/address.
- Guest order lookup token expiry and guessing resistance.
- Session expiry and revocation.
- Rate limiting and abuse scenarios.

Acceptance: server-side authorization is enforced on every protected operation; default is deny; no privilege escalation through client input.

### 8.4 Data integrity and migration
- Fresh database migration.
- Upgrade from prior schema version.
- Migration rollback or forward-repair plan.
- Unique and check constraints.
- Referential integrity and deletion/archive behaviour.
- Snapshot preservation after product/address/price edits.
- Backup restoration into an isolated environment.
- Data reconciliation before/after migration.

Acceptance: migrations are repeatable and reviewed; no unverified destructive migration reaches production; restore is proven, not assumed.

### 8.5 Storefront quality
- Mobile, tablet and desktop layouts.
- Product images and variants.
- Search, filters, sorting and pagination.
- Empty, loading, error and unavailable states.
- Accessibility and keyboard navigation.
- SEO metadata and indexability of public pages.
- Page performance and image optimisation.
- Broken links and unavailable product paths.

### 8.6 POS and hardware
- Barcode scanner input and unknown codes.
- Receipt printer success, offline and paper-out conditions.
- Cash drawer operation if selected.
- External terminal or transfer verification process.
- Browser refresh and network interruption during payment.
- Session closure with pending transaction.
- Duplicate sale prevention.
- Cash count and variance calculation.

Acceptance: a printer or network failure must not create duplicate sales or lose a committed sale; device behaviour is verified on actual selected hardware.

## 9. Security and privacy validation

Before launch:
- Review authentication, session and account recovery flows.
- Verify password/session handling is delegated to the selected auth library correctly.
- Verify staff/customer role boundaries and object-level ownership.
- Review server actions, API routes and webhook endpoints.
- Validate CSRF/origin protection where applicable.
- Apply rate limits to sign-in, account recovery, guest order lookup, checkout and sensitive endpoints.
- Validate all input on the server.
- Protect secrets with environment/secret management and rotate exposed credentials.
- Ensure secrets are absent from client bundles, logs and Git history.
- Verify webhook signature checks and idempotency.
- Review dependency vulnerabilities and update policy.
- Review file upload restrictions, MIME validation, size limits and storage access.
- Review access to customer contact/address data and exports.
- Define retention/deletion/anonymisation processes.
- Ensure logs avoid passwords, tokens, payment secrets, card data and unnecessary personal data.
- Perform a focused threat model for checkout, staff administration, POS and payment processing.

Any critical/high security issue affecting authentication, authorization, payments, customer data or inventory must block launch until resolved or formally risk-accepted by the owner with a documented mitigation. Legal/privacy compliance must receive appropriate professional review; this technical plan is not legal advice.

## 10. Performance, reliability and accessibility

Define measurable targets during implementation using real hosting and expected traffic assumptions.

Measure:
- Core storefront page load and interaction.
- Search and category response time.
- Product image delivery.
- Checkout and order placement latency.
- Admin/POS response time under realistic use.
- Database query latency and connection utilisation.
- Error rate and availability.
- Background job/notification delay.
- Webhook processing delay.

Test:
- Representative catalogue size.
- Expected concurrent customers and staff.
- Traffic spikes from promotions.
- Database connection limits and pooling.
- Large product images and slow mobile connections.
- Retry behaviour when external providers are slow or unavailable.

Accessibility target should be a documented standard (recommended WCAG 2.2 AA as a target, subject to testing and scope). Validate keyboard navigation, focus order, labels, contrast, error identification, screen-reader announcements and touch target usability.

Do not claim performance or accessibility compliance without measured evidence.

## 11. Database operations, migrations and backups

### 11.1 Migration policy
- Use version-controlled Prisma migrations.
- Review generated SQL before applying it.
- Test migrations against a disposable/staging database.
- Prefer additive, backward-compatible changes where possible.
- For breaking changes, use expand-and-contract migration steps.
- Avoid destructive column/table removal in the same release that stops using them unless data preservation and recovery are proven.
- Record migration identifier, target environment, operator, time and outcome.
- Do not rely on manually editing production schema outside the migration process.

### 11.2 Backup policy
Before production:
- Confirm what database backup/PITR capabilities and retention are available on the chosen Neon plan.
- Set an explicit backup/restore objective appropriate to business risk.
- Determine recovery point objective (RPO) and recovery time objective (RTO).
- Identify who can initiate restore and who approves it.
- Keep independent exports/backups where required by risk and vendor capabilities.
- Protect backups with access control and encryption.
- Define retention and secure disposal.

### 11.3 Restore drills
- Restore into an isolated environment.
- Verify schema, critical records and referential integrity.
- Reconcile sample orders, payments, inventory and POS transactions.
- Record restore duration and data-loss window.
- Fix gaps and repeat until accepted.

A backup is not considered reliable until a restore has been successfully tested.

## 12. Monitoring, logging and alerting

Monitor application and business-critical systems:
- Application errors and failed deployments.
- API latency and error rates.
- Database availability, connections and slow queries.
- Authentication failures and suspicious access.
- Payment initiation/webhook failures.
- Provider/local payment reconciliation mismatches.
- Orders stuck in pending states.
- Inventory reservation expiry and mismatch.
- POS sale failures and session anomalies.
- Notification delivery failures.
- Storage upload failures.
- Backup status and restore readiness.

Use structured logs with correlation IDs. Restrict log access and avoid unnecessary personal/payment data. Alerts should have an owner and response procedure; alert fatigue should be controlled through severity and deduplication.

## 13. Incident response and operational ownership

Create a lightweight incident runbook covering:
1. Identify and classify incident severity.
2. Assign an incident owner.
3. Contain the issue and protect customers/business data.
4. Disable or limit affected functionality when needed (for example, temporarily disable checkout or a payment method).
5. Preserve logs and relevant evidence.
6. Communicate with affected customers/staff where appropriate.
7. Restore service safely.
8. Reconcile orders, payments and stock after recovery.
9. Document root cause and corrective actions.

Define who is responsible for:
- Application deployment and rollback.
- Database administration and recovery.
- Payment provider and settlement reconciliation.
- Inventory and POS operations.
- Customer support and delivery exceptions.
- Security incident response.
- Vendor escalation.

If one person holds multiple responsibilities at launch, record that explicitly and define backup contacts. Do not assume the hosting provider or payment provider handles HoMart's business reconciliation or customer support.

## 14. Deployment procedure

### 14.1 Pre-deployment
- Confirm approved change and target release commit.
- Review pull request and test evidence.
- Confirm environment variables and secret references.
- Verify target database and object-storage environment.
- Review migrations and backup status.
- Check provider mode (sandbox vs live).
- Confirm feature flags and operational settings.
- Prepare rollback/mitigation steps.
- Confirm no unresolved critical incident.

### 14.2 Deploy
- Deploy the reviewed commit to staging.
- Apply migrations through the controlled process.
- Run smoke tests.
- Verify auth, storefront, catalogue, cart, order, payment sandbox, admin and POS critical flows.
- Obtain release sign-off.
- Promote the exact tested commit to production.
- Apply production migration only under the approved procedure.
- Verify health and critical journeys after deployment.

### 14.3 Post-deployment
- Monitor errors, payment events, order creation and inventory.
- Confirm background jobs/webhooks are functioning.
- Verify a safe test transaction only if the production test procedure and accounting treatment are explicitly approved.
- Keep the release owner available for the defined observation period.
- Document release outcome and any follow-up.

## 15. Rollback and recovery

Rollback plan must distinguish application code from database state:
- Application deployment may be rolled back to a prior known-good version if compatible.
- Database migrations are not automatically reversible; use tested forward fixes or restore only under a defined recovery plan.
- Never delete valid orders, payments or stock movements as a rollback shortcut.
- If a payment or inventory defect is found, stop the affected operation, preserve evidence and reconcile affected records.
- Disable a feature/payment method using a controlled configuration/feature flag where safe.
- Reconcile provider transactions and stock before re-enabling checkout.
- Document the rollback decision, operator and customer/business impact.

For a data corruption incident, do not restore over production blindly. Establish the point-in-time recovery plan, assess transactions after the recovery point and reconcile with payment-provider and POS evidence.

## 16. Launch scope and phased release

Recommended controlled release sequence:

### Phase A — Internal/staff validation
- Deploy to staging.
- Load synthetic catalogue and stock.
- Test admin and staff permissions.
- Test POS with chosen hardware in a non-production setup.
- Run online checkout against provider sandbox.
- Conduct staff training and operational rehearsals.

### Phase B — Limited production readiness
- Configure verified production domain, security settings, backups, monitoring and support channels.
- Confirm product catalogue, prices, stock and delivery zones.
- Confirm customer policies, terms, privacy and returns information.
- Complete provider onboarding and live credential handling.
- Validate operational ownership and reconciliation procedures.

### Phase C — Controlled public launch
- Enable production storefront and only approved payment/delivery methods.
- Start with manageable catalogue/operational scope.
- Monitor orders, stock, payments, fulfilment and support closely.
- Keep a documented process for pausing checkout or a method if an issue occurs.

### Phase D — Stabilisation
- Review incidents, customer feedback and conversion/fulfilment performance.
- Fix critical defects before adding major features.
- Expand delivery coverage, product range or operational capabilities only when supported by evidence.

Exact release dates, traffic scope and whether launch is invite-only/limited/public are owner decisions.

## 17. Launch readiness checklist

### Business and legal
- Business identity and contact details verified.
- Product descriptions, prices and availability checked.
- Delivery zones, charges, estimates and exceptions approved.
- Payment methods and COD policy approved.
- Returns, cancellations, refunds and customer support policy published.
- Privacy notice, terms and cookie/consent requirements reviewed.
- Applicable Nigerian tax, consumer, data-protection and e-commerce obligations reviewed with appropriate professionals.
- Required business/provider onboarding completed.

### Technology
- Production domain and TLS verified.
- Authentication and staff authorization tested.
- Production secrets securely configured.
- Database migrations reviewed and applied.
- Backup and restore drill passed.
- Object storage access and image delivery tested.
- Payment webhooks verified and idempotent.
- Monitoring and alerts active.
- Error handling and incident runbook available.
- Security and performance acceptance passed.
- Critical user journeys tested on mobile and desktop.

### Operations
- Staff accounts and least-privilege roles provisioned.
- Staff trained on orders, POS, inventory, refunds and customer support.
- Initial inventory physically reconciled with system records.
- POS devices and payment terminals tested.
- Receipt format and business details verified.
- Delivery process and partner contacts confirmed.
- Payment and COD reconciliation ownership assigned.
- Customer support channel staffed.
- Stock-out, failed delivery, payment mismatch and refund scenarios rehearsed.

### Release approval
- All critical/high launch-blocking defects resolved or explicitly risk-accepted with mitigation.
- Release candidate commit identified.
- Test report and known limitations documented.
- Rollback/recovery steps ready.
- Owner gives explicit production launch approval.

## 18. Post-launch support and improvement

For the initial stabilisation period:
- Review critical errors and failed transactions daily.
- Reconcile payment provider records and POS tender totals.
- Review orders stuck in processing/delivery.
- Review inventory discrepancies and reservation anomalies.
- Review customer complaints, failed deliveries and refunds.
- Monitor site performance and mobile usability.
- Track only metrics with clear definitions and responsible owners.
- Prioritise security, data integrity and purchase-blocking defects above cosmetic enhancements.

Maintain a backlog that separates:
- Critical defect.
- Operational improvement.
- Customer experience improvement.
- Future capability.
- Technical debt.

Do not add features simply because they are technically possible; use operational evidence and customer needs.

## 19. Launch-blocking risks

Examples of blockers:
- Customer can view another customer's order or personal data.
- Staff can access unauthorised admin/POS actions.
- Payment can be falsely marked successful.
- Duplicate payment or order creation is possible.
- Concurrent purchases can oversell stock outside approved policy.
- POS sale can complete without correct payment/stock records.
- Refund exceeds captured refundable amount.
- Production database has no tested recovery path.
- Payment webhook secrets or provider keys are exposed.
- Checkout or core POS flow is unreliable.
- Delivery prices or policies shown to customers are incorrect.
- Legal/customer policy pages are missing or materially inaccurate.
- Staff cannot reconcile payments, cash or inventory.

A risk accepted by the owner must include the rationale, mitigation, owner and review date. Security, privacy or financial risks should not be casually waived.

## 20. Open decisions and implementation gates

1. Confirm production domain and DNS ownership.
2. Confirm hosting/database/storage provider plans and operational limits.
3. Confirm local, preview, staging and production environment structure.
4. Select object storage and define upload access/retention.
5. Define CI required checks and branch protections.
6. Define release approvers and production deployment authority.
7. Set backup retention, RPO and RTO.
8. Define incident severity and support contacts.
9. Select monitoring/error reporting tools and alert channels.
10. Define performance targets and expected launch load.
11. Confirm accessibility acceptance target and audit approach.
12. Confirm production payment provider, live onboarding and reconciliation owner.
13. Confirm email/SMS provider and sender/domain verification.
14. Confirm actual POS devices, printers, scanners, terminal and shop network.
15. Confirm staff training and operating procedures.
16. Confirm legal, tax, privacy and consumer-policy review.
17. Decide limited versus public launch approach and launch observation period.
18. Define post-launch support ownership and escalation.
19. Define how test transactions, refunds and operational test records are treated in production.
20. Confirm how future feature flags and emergency checkout disablement are controlled.

## 21. Acceptance criteria for Stage 3.8

Stage 3.8 planning is complete when:
- Environment separation and deployment workflow are documented.
- CI quality gates and test strategy cover all critical business flows.
- Inventory/payment/authentication/POS risk-based testing is specified.
- Security and privacy validation is planned.
- Migration, backup and restore procedures are defined.
- Monitoring, alerting and incident response are covered.
- Deployment, rollback and reconciliation procedures are clear.
- Launch scope and readiness checklist are explicit.
- Operational ownership and post-launch support are assigned.
- Remaining platform/vendor/legal decisions are visible and have owners/gates.
- The project owner explicitly approves this plan.

**Approval record:** Approved by the project owner on 29 November 2026. Version 1.0 is the approved Stage 3.8 planning baseline. This approval completes Stage 3 planning; it does not declare HoMart implemented, deployed or launch-ready.
