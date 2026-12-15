# HoMart Phase 3 — Staff Authorization Matrix Proposal

**Document:** `HOMART-PHASE-3-AUTHORIZATION-MATRIX-PROPOSAL.md`  
**Version:** 1.0 — owner-approved role and permission baseline  
**Status:** Approved by the project owner on 15 December 2026 for the Phase 3 authorization implementation baseline  
**Prepared:** 15 December 2026  
**Phase:** Phase 3 — Authentication, staff identity and authorization  
**Decision:** D-013 — Final staff roles and permission matrix  
**Depends on:** Approved `HOMART-AUTHENTICATION-SECURITY-PLAN.md`, `HOMART-ADMINISTRATION-POS-IMPLEMENTATION-PLAN.md`, `HOMART-REQUIREMENTS-SPECIFICATION.md`, and the Phase 2 database baseline.

---

## 1. Purpose and approval boundary

The project owner approved the canonical eight-role structure on 15 December 2026. This document turns that structure into a proposed permission-by-permission baseline for review.

**The eight-role structure, role-permission grants, location-scope semantics and cross-cutting authorization rules in this document were approved by the project owner on 15 December 2026.** This approval authorizes implementation of the documented authorization baseline on the Phase 3 work branch. It does not approve unresolved operational thresholds, the Super Admin bootstrap/recovery procedure, MFA policy, session timeouts, or production settings; those remain separate security decisions and must be resolved before the affected privileged operations are enabled.

The proposal is least-privilege by default. An unlisted permission is denied. A role title alone never grants authority.

## 2. Approved role structure

| Canonical role | Reconciled Stage 1 label | Primary responsibility |
|---|---|---|
| Super Admin | Owner / Administrator | Owner-controlled system and business administration |
| Store Manager | Store Manager | Day-to-day shop operations and operational oversight |
| Inventory Manager | Inventory Manager | Stock receipt, counts, adjustments and transfers |
| Order Manager | Order Manager | Online order processing and delivery workflow |
| Cashier | Sales Staff | Connected physical-shop POS sales |
| Customer Support | Customer Support | Customer enquiries and support workflows |
| Marketing Manager | — | Promotions, merchandising and content |
| Finance Staff | Accountant | Payment reconciliation, refunds and financial reporting |

The eight roles are templates, not a staffing requirement. Staff may hold multiple explicitly assigned roles. The exact permissions a person receives are the union of active assignments that apply to the requested resource and location, subject to the controls in Section 5.

## 3. Matrix notation and permission behaviour

- **Granted** means the role receives the named permission in the proposed role-permission mapping.
- **Not listed** means denied. There are no implicit permissions from seniority or department.
- **Scoped** means the permission is additionally constrained by the actor's active staff profile, the applicable role assignment, resource ownership and/or location.
- Super Admin is proposed to receive all application permission keys, but the role itself must be reserved for the owner-controlled bootstrap/recovery process. It does not expose database credentials, provider secrets, passwords, session tokens or raw payment credentials.
- Public customer registration never creates or assigns a staff role.
- Hiding a navigation item is not authorization. Every protected server page, route handler, server action, service and export must enforce the permission at the operation boundary.

## 4. Proposed permission catalogue and role grants

The existing seed catalogue contains 36 keys. Keys marked **Existing** are already seeded. Keys marked **Proposed** are gaps to add to the catalogue after approval. The matrix below intentionally separates operational capabilities that should not be bundled into a broad `manage everything` permission.

### 4.1 Dashboard and catalogue

| Permission key | Status | Proposed roles | Conditions |
|---|---|---|---|
| `dashboard.view` | Existing | All eight roles | Dashboard metrics must be filtered by the viewer's other permissions; this key does not grant access to every metric. |
| `products.view` | Existing | All roles except Finance Staff | Return only fields needed by the task; cost and internal supplier data require separate permission. |
| `products.create` | Existing | Super Admin, Store Manager | Draft creation only; publishing is separately controlled. |
| `products.update` | Existing | Super Admin, Store Manager, Marketing Manager | Marketing changes must be limited to approved merchandising fields; no price, cost or stock changes through this key. |
| `products.archive` | Existing | Super Admin, Store Manager | Must preserve transaction history; require confirmation and audit. |
| `catalogue.manage` | Proposed | Super Admin, Store Manager, Marketing Manager | Category and brand taxonomy only; does not grant product archive or price authority. |
| `products.media.manage` | Proposed | Super Admin, Store Manager, Marketing Manager | Upload/reorder media; enforce file validation and storage policy. |

### 4.2 Pricing, promotions and inventory

| Permission key | Status | Proposed roles | Conditions |
|---|---|---|---|
| `prices.view` | Proposed | Super Admin, Store Manager, Inventory Manager, Order Manager, Cashier, Marketing Manager | Sellable/current retail price only; not cost price or supplier terms. |
| `prices.view_cost` | Existing | Super Admin, Finance Staff | Cost data only where required; do not infer from another price permission. |
| `prices.update` | Existing | Super Admin, Store Manager | Record effective dates, actor and reason; approval thresholds remain a separate policy gate. |
| `promotions.manage` | Existing | Super Admin, Store Manager, Marketing Manager | Create/configure promotions; activation and discount rules must follow the approved promotion policy. |
| `inventory.view` | Existing | Super Admin, Store Manager, Inventory Manager, Order Manager, Cashier | Location and task scoped; Cashier sees sellable availability, not adjustment history or cost data unless separately granted. |
| `inventory.receive` | Existing | Super Admin, Inventory Manager | Receive against an approved receiving workflow; every accepted quantity creates a movement. |
| `inventory.count` | Proposed | Super Admin, Inventory Manager | Record stock-count observations; a count does not itself post an adjustment. |
| `inventory.adjust` | Existing | Super Admin, Inventory Manager | Record a reasoned adjustment request/entry; enforce any required separate approval before posting. |
| `inventory.adjust.approve` | Proposed | Super Admin, Store Manager | Approver must differ from requester where the workflow requires separation of duties. |
| `inventory.transfer` | Existing | Super Admin, Store Manager, Inventory Manager | Dispatch/receipt must preserve in-transit quantities and be location scoped. |

### 4.3 Online orders, delivery and customer data

| Permission key | Status | Proposed roles | Conditions |
|---|---|---|---|
| `orders.view` | Existing | Super Admin, Store Manager, Order Manager, Customer Support | Customer Support receives masked/minimised details; access is limited to permitted support context. |
| `orders.process` | Proposed | Super Admin, Store Manager, Order Manager | Packing, preparation and operational processing; server-side state transitions only. |
| `orders.update_status` | Existing | Super Admin, Store Manager, Order Manager | Only valid transitions; actor, timestamp and reason recorded. |
| `orders.cancel` | Existing | Super Admin, Store Manager, Order Manager | Apply cancellation policy and preserve history; must not imply refund approval. |
| `deliveries.view` | Proposed | Super Admin, Store Manager, Order Manager, Customer Support | Customer Support receives only information needed to answer the enquiry. |
| `deliveries.dispatch` | Proposed | Super Admin, Store Manager, Order Manager | Dispatch event and responsible actor recorded. |
| `deliveries.update_status` | Proposed | Super Admin, Store Manager, Order Manager | Valid transition only; no manual payment-success changes. |
| `deliveries.manage_exceptions` | Proposed | Super Admin, Store Manager, Order Manager | Failed delivery, reschedule and exception handling under approved policy. |
| `customers.view` | Existing | Super Admin, Store Manager, Customer Support | Field-level masking and purpose limitation; Order Manager sees contextual order data, not unrestricted customer profiles. |
| `customers.update` | Existing | Super Admin, Store Manager, Customer Support | Only approved, verified profile corrections and support fields; no credential changes or impersonation. |
| `customers.pos.lookup` | Proposed | Super Admin, Store Manager, Cashier | Narrow lookup for POS receipt/customer association; no unrestricted profile browsing. |

### 4.4 Returns, payments and refunds

| Permission key | Status | Proposed roles | Conditions |
|---|---|---|---|
| `returns.view` | Proposed | Super Admin, Store Manager, Inventory Manager, Order Manager, Customer Support, Finance Staff | Each role sees only the fields needed for its workflow. |
| `returns.create` | Proposed | Super Admin, Store Manager, Order Manager, Cashier, Customer Support | Creates a request/intake record only; does not approve, restock or refund. |
| `returns.receive` | Proposed | Super Admin, Store Manager, Inventory Manager, Cashier | Receipt of goods is not approval or restocking. Cashier access is limited to intake at the shop. |
| `returns.inspect` | Proposed | Super Admin, Store Manager, Inventory Manager | Record condition and inspection evidence. |
| `returns.approve` | Proposed | Super Admin, Store Manager | Approval follows the returns policy; requester/approver separation applies where required. |
| `returns.reject` | Proposed | Super Admin, Store Manager | Reason required and decision audited. |
| `returns.restock` | Proposed | Super Admin, Store Manager, Inventory Manager | Only approved sellable quantities; must create a stock movement. |
| `payments.view` | Existing | Super Admin, Store Manager, Finance Staff | Store Manager gets operational status/summary; full reconciliation detail is restricted to Finance Staff and Super Admin. |
| `payments.reconcile` | Proposed | Super Admin, Finance Staff | Requires provider/source evidence, reason, idempotency and an audit event; no casual status override. |
| `refunds.request` | Existing | Super Admin, Store Manager, Order Manager, Customer Support | Submission only; no authority to approve or process the same request. |
| `refunds.approve` | Existing | Super Admin, Store Manager, Finance Staff | Requester cannot approve their own request. Amount thresholds and exceptional paths remain unresolved policy decisions. |
| `refunds.process` | Existing | Super Admin, Finance Staff | Only an approved request; provider result must be verified and reconciled. |

### 4.5 POS and cashier sessions

| Permission key | Status | Proposed roles | Conditions |
|---|---|---|---|
| `pos.access` | Existing | Super Admin, Store Manager, Cashier | Active staff profile and valid permitted location/session context required. |
| `pos.sell` | Existing | Super Admin, Store Manager, Cashier | Current price/stock revalidated server-side; duplicate completion prevented. |
| `pos.discount` | Existing | Super Admin, Store Manager | Exceptional discount authority; cashier discounts remain disabled until a discount threshold/approval policy is approved. |
| `pos.discount.request` | Proposed | Cashier | Request only; cannot apply the exceptional discount itself. |
| `pos.void` | Existing | Super Admin, Store Manager | Reason and audit required; completed sales should use controlled reversal/return records. |
| `pos.sales.view` | Proposed | Super Admin, Store Manager, Cashier, Finance Staff | Cashier is restricted to their own active/assigned sessions; Finance and management access follows reporting purpose. |
| `pos.session.open` | Proposed | Super Admin, Store Manager, Cashier | Cashier opens an individually attributable session; shared staff logins prohibited. |
| `pos.session.close` | Existing | Super Admin, Store Manager, Cashier | Cashier may close only their own session; Store Manager uses the separate oversight permission below. |
| `pos.session.manage` | Proposed | Super Admin, Store Manager | Supervisor oversight/exception handling; never silently transfer cashier attribution. |

### 4.6 Staff, roles, content and settings

| Permission key | Status | Proposed roles | Conditions |
|---|---|---|---|
| `staff.view` | Existing | Super Admin, Store Manager | Store Manager sees a limited operational directory; sensitive identity/assignment details remain restricted. |
| `staff.invite` | Existing | Super Admin | Controlled invitation flow; no public staff registration. |
| `staff.assign_roles` | Existing | Super Admin | Cannot assign Super Admin through ordinary self-service role management; privileged bootstrap is separate. |
| `staff.deactivate` | Existing | Super Admin | Revoke sessions and access; preserve historical records. |
| `staff.update` | Proposed | Super Admin | Update staff business profile only; role changes remain separately permissioned. |
| `roles.view` | Proposed | Super Admin | View role definitions and permission mappings. |
| `roles.manage` | Proposed | Super Admin | Modify role definitions/mappings; high-risk changes audited and protected. |
| `content.view` | Proposed | Super Admin, Store Manager, Marketing Manager | View draft/published store content. |
| `content.manage` | Proposed | Super Admin, Marketing Manager | Create and edit content/banners; does not publish automatically. |
| `content.publish` | Proposed | Super Admin, Store Manager, Marketing Manager | Publish/unpublish with audit and preview/validation. |
| `settings.view` | Existing | Super Admin, Store Manager | Secrets must never be shown as ordinary settings values. |
| `settings.manage` | Existing | Super Admin | Approved business settings only; secrets remain in environment/secrets manager. |

### 4.7 Reporting and audit

| Permission key | Status | Proposed roles | Conditions |
|---|---|---|---|
| `reports.sales.view` | Existing | Super Admin, Store Manager, Finance Staff | Define metric access and date/location scope. |
| `reports.inventory.view` | Proposed | Super Admin, Store Manager, Inventory Manager | No cost or valuation details without separate financial permission. |
| `reports.operations.view` | Proposed | Super Admin, Store Manager, Order Manager | Operational fulfilment measures only. |
| `reports.financial.view` | Existing | Super Admin, Finance Staff | Restricted financial data; not granted to Store Manager by default. |
| `reports.sales.export` | Proposed | Super Admin, Store Manager, Finance Staff | Export only the permitted sales dataset; log export actor, filters and time. |
| `reports.inventory.export` | Proposed | Super Admin, Store Manager, Inventory Manager | No supplier cost data unless separately authorised. |
| `reports.operations.export` | Proposed | Super Admin, Store Manager, Order Manager | Export only permitted operational fields. |
| `reports.financial.export` | Proposed | Super Admin, Finance Staff | High-sensitivity export; audit and consider step-up authentication. |
| `reports.export` | Existing — legacy | Super Admin only | Broad legacy key; do not use for new route checks. Replace with dataset-specific export permissions after a reviewed migration. |
| `audit.view` | Existing | Super Admin | Full audit access is restricted; any later limited audit view requires a separately scoped permission. |

## 5. Cross-cutting authorization rules

These rules are part of the proposal and require owner approval alongside the grants.

### 5.1 Active identity and staff state

Every staff permission check must confirm:
1. The request has a valid Better Auth session.
2. The authenticated identity is linked to exactly the active staff profile used for the operation.
3. The staff profile is active.
4. At least one unexpired role assignment grants the requested permission.
5. The applicable location and resource ownership checks pass.

A customer identity without an active staff profile is never staff. A disabled/invited staff profile must not pass an old session cookie.

### 5.2 Location semantics

The Prisma schema has an optional `StaffRoleAssignment.locationId`. Proposed semantics:

- A location-sensitive operation must match an active role assignment for the resource's location.
- A null `locationId` must **not** mean access to every location by accident.
- Global access must be an explicit, separately protected authorization path. Super Admin is proposed to have global scope; other roles receive only the locations explicitly assigned to them.
- When only one shop is active, use that shop's explicit assignment rather than weakening the checks. Future multi-location activation requires additional owner approval and tests.

### 5.3 Multiple roles and assignment

Active role grants combine only within the applicable location/resource context. Role assignments must be created, changed and removed by an authorized actor, recorded with `assignedByUserId`, and audited. No user can assign roles to themselves or grant permissions beyond their own controlled administrative authority.

### 5.4 Separation of duties and high-risk actions

- Refund requester and approver must be different people. Processing is possible only after approval.
- A cashier cannot approve refunds, void completed sales or apply exceptional discounts under the proposed baseline.
- Inventory adjustment approval must be separate from the requestor where the configured policy requires it.
- Stock receipt, adjustment, transfer and return restock must write the required immutable stock movement records.
- Sensitive actions require reason/evidence fields and audit events.
- No amount thresholds, discount limits or stock-adjustment thresholds are invented here. Those remain separate owner decisions before the affected workflow is activated.

### 5.5 Super Admin safeguards

Super Admin is an owner-controlled, tightly limited role:
- No public registration or staff invitation may assign it.
- Initial bootstrap and recovery must be documented, one-time or tightly controlled, and audited.
- Ordinary role-management UI must not permit self-elevation or casual creation of another Super Admin.
- Stronger authentication/MFA and step-up verification should be required; exact MFA policy remains an open security decision.
- Use Super Admin for exceptional administration, not as the routine account for every operational task.

## 6. Existing catalogue gaps and migration implications

The 36 existing keys remain a useful base. This proposal adds explicit coverage for categories/brands, media, delivery, returns, payment reconciliation, POS session supervision, role definitions, content publishing, and dataset-specific reporting exports.

Implementation must:
1. Compare the approved catalogue with `prisma/seed.sql` and the live migration baseline.
2. Add new keys through a reviewed, idempotent seed/migration strategy.
3. Avoid deleting existing keys until references and deployments are checked.
4. Mark `reports.export` as legacy for new checks and migrate to dataset-specific grants.
5. Add no `role_permissions` rows until the owner approves the matrix.
6. Keep role assignments and staff fixtures out of production seed data.
7. Add tests proving unlisted permissions are denied and every route/service/export checks the relevant permission.

## 7. Required security tests before acceptance

- Customer registration cannot set staff identity, role, permission or active staff status.
- No staff profile or role assignment means no staff access.
- Inactive staff and expired role assignments are denied.
- Each of the eight roles receives only the approved keys.
- A cashier cannot approve a refund, void a sale or apply an exceptional discount.
- A refund requester cannot approve their own request.
- Store Manager cannot manage roles or view financial reports by default.
- Inventory Manager cannot view cost prices, approve their own adjustment or access refunds.
- Customer Support cannot view unmasked customer/payment information outside its purpose.
- Location-scoped staff cannot read, export or mutate another location's records.
- Null location scope never becomes implicit all-location access.
- Direct route, server-action, service and export requests are denied when permissions are missing.
- Role changes/revocation take effect within the approved session/revalidation window.
- Sensitive permission, staff, refund, stock and POS actions produce audit events.

## 8. Decisions still required

This proposal does not resolve:
- Exact refund amount thresholds, exceptional paths and whether a separate approver is always required.
- POS discount limits and whether any cashier discount allowance will exist.
- Stock adjustment approval thresholds and cycle-count process.
- Which staff roles are actually staffed at launch.
- Whether location-scoped role assignments are mandatory from day one for the single shop.
- The first Super Admin bootstrap/recovery procedure.
- MFA requirement by role.
- Session idle/absolute lifetimes and POS workstation lock/handover.
- Invitation approval/expiry and staff onboarding details.
- Customer Support's exact field-level visibility and retention rules.
- Whether Finance Staff needs additional supplier/procurement permissions in a later phase.

These choices must be resolved before the affected high-risk workflows are implemented or enabled. They do not alter the approved eight-role structure.

## 9. Owner review checklist

- [x] Eight canonical role names and Stage 1 mappings approved by the project owner on 15 December 2026.
- [x] Permission grants for all eight roles approved on 15 December 2026.
- [x] Location-scope semantics approved on 15 December 2026.
- [x] Separation-of-duties rules approved on 15 December 2026.
- [ ] Super Admin bootstrap/recovery procedure and MFA policy resolved separately.
- [ ] Open operational thresholds retained for their appropriate later feature gates.

**Approval record:** The project owner approved the eight-role structure, complete permission grants, location-scope semantics and cross-cutting authorization rules on 15 December 2026. This version is the approved Phase 3 authorization baseline and authorizes implementation of those approved rules in the Phase 3 branch. Separate security and operational decisions listed in Section 8 remain open; no production access or live business operation is authorized.
