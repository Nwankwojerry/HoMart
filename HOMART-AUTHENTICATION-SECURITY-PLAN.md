# HoMart — Authentication & Security Implementation Plan

**Document:** HOMART-AUTHENTICATION-SECURITY-PLAN.md  
**Version:** 1.0  
**Status:** Approved by project owner  
**Stage:** Stage 3 — Implementation Planning  
**Milestone:** 3.3 — Authentication and Security Planning  
**Prepared:** 29 November 2026  
**Approved:** 29 November 2026  
**Approval:** Explicit project-owner approval received.  
**Depends on:** Approved Stage 1 Requirements Specification (Version 1.0), approved Stage 2 UI/UX & Technical Architecture Specification (Version 1.0), and approved Stage 3.2 Database Design Specification (Version 1.0).

---

## 1. Purpose and status

This document plans the authentication, session management, authorisation and application-security foundation for HoMart. It defines proposed boundaries, workflows, controls, implementation order and acceptance evidence.

It is a planning document, not an implementation. No authentication configuration, middleware, schema migration, credentials, production settings or application code are changed by this document. This document is the approved Stage 3.3 planning baseline.

## 2. Security objectives

HoMart must:
1. Allow customers to register, sign in, sign out and recover access securely.
2. Provide staff with controlled access to administration and POS.
3. Keep customer and staff privileges separated.
4. Enforce permissions on the server for every protected page, route handler, server action and business operation.
5. Apply least privilege and support revocation of staff access.
6. Protect passwords, sessions, personal data, payment references and operational secrets.
7. Record sensitive staff actions in auditable form.
8. Resist common web attacks, automated abuse and accidental privilege escalation.
9. Preserve historical business records when an account is disabled or a staff member leaves.
10. Support safe testing, deployment, incident response and recovery.

## 3. Authentication architecture

### 3.1 Proposed provider

Use **Better Auth** as the proposed authentication framework, consistent with the Stage 2 architecture baseline. Validate its current stable version, supported adapters, security configuration and Next.js compatibility at implementation time; do not assume package versions in this planning document.

Authentication responsibilities include:
- User identity and credentials.
- Password hashing and verification through the library's supported secure implementation.
- Session creation, validation, renewal and revocation.
- Email verification and password recovery.
- Optional multi-factor authentication if selected and supported by the chosen configuration.
- Secure cookies and trusted-origin protections.

HoMart's business authorisation remains a separate application concern. A valid session proves identity; it does not automatically grant access to staff functions.

### 3.2 One identity system, distinct business profiles

The approved database design separates authentication identity from customer and staff business profiles.

- A customer may have an authentication identity linked to a customer profile.
- A staff member must have an authentication identity linked to an active staff profile.
- A user with no active staff profile must not gain admin or POS privileges.
- A customer account must not be treated as a staff account because a browser submits a role value.
- Staff access must be provisioned by an authorised process, never through public customer registration.

Whether a person may hold both a customer profile and a staff profile is structurally possible. The application must still evaluate the active identity context and permissions for each operation.

### 3.3 Public registration and staff provisioning

Customer registration is a public-facing workflow. It may create only a customer identity/profile and the least-privileged customer state.

Staff accounts are created or invited through an authorised owner/administrator workflow. Public registration must never accept a staff role, role ID, permission list, employee status or privileged flag.

Initial staff provisioning should be restricted to a controlled bootstrap procedure or an authorised owner action. The bootstrap process must be one-time or explicitly disabled after setup, must not be exposed as a public endpoint, and must be auditable.

## 4. Account lifecycle and workflows

### 4.1 Customer registration

Proposed flow:
1. Customer submits required registration details.
2. Server validates and normalises input.
3. Authentication provider creates the identity using its secure password handling.
4. Email verification is required before the account can use functions whose policy requires verified email.
5. Customer business profile is linked safely to the identity.
6. The account receives no staff permissions.
7. User receives a clear success, verification or recovery message without leaking whether another person's account exists.

The exact required registration fields and whether phone verification is needed remain product decisions. Email is the baseline communication channel; email-provider configuration is a later integration task.

### 4.2 Sign-in and sign-out

- Authenticate through the provider's supported flow.
- Apply rate limits and abuse controls to repeated failures.
- Use secure, HTTP-only cookies with appropriate Secure and SameSite settings in production.
- Never store session tokens in localStorage or expose them to client-side JavaScript.
- Sign-out must invalidate/revoke the active session using supported provider mechanisms.
- Sensitive account changes may require recent authentication or step-up verification.

### 4.3 Email verification

Email verification should use short-lived, single-use tokens managed by the authentication provider. Do not invent a parallel token system unless a documented requirement demands it.

Resending verification messages must be rate-limited. Verification status must be checked server-side before protected account actions. Do not expose verification tokens in logs or analytics.

### 4.4 Password recovery and change

- Recovery requests must return privacy-preserving responses that do not reveal whether an email address is registered.
- Recovery tokens must be single-use, expiring and securely validated.
- Password changes should invalidate other sessions or provide an explicit session-revocation choice; the selected behaviour must be documented and tested.
- Notify the account holder of successful password changes.
- Do not email or log passwords or recovery tokens.
- Avoid custom password storage or password hashing code.

Password policy should follow current security guidance and the authentication provider's supported controls. Do not impose arbitrary complexity rules that encourage weak user behaviour; use a suitable minimum length, breached-password protection where available, and rate limiting.

### 4.5 Staff invitation and activation

Proposed flow:
1. An authorised user with staff-management permission creates a staff profile or invitation.
2. The system records inviter, intended role assignments, expiry and invitation state.
3. The invited person verifies control of the intended email and completes authentication setup.
4. The system links the authentication identity to the pre-created staff profile.
5. An authorised approver activates staff access and role assignments.
6. All steps are auditable.

The invitation mechanism, approval requirement and initial Super Admin bootstrap procedure must be specified before staff onboarding is released. Do not allow an invitee to choose or elevate their own role.

### 4.6 Staff suspension, termination and recovery

- Deactivate the staff profile or revoke its role assignments.
- Revoke active sessions promptly using provider-supported mechanisms.
- Prevent new staff sessions and re-check active staff status on protected operations.
- Preserve orders, POS sales, approvals and audit history created by that staff member.
- Reassignment of responsibilities must be explicit and auditable.
- Do not delete the authentication identity if doing so would break required business history; define privacy/retention handling separately.

## 5. Authorisation model

### 5.1 Role-based access control

Use the database-backed RBAC model approved in Stage 3.2:
- roles
- permissions
- role_permissions
- staff_role_assignments
- staff_users

A staff member may hold multiple roles. Assignments may optionally be scoped to a location and may expire. Permission checks must combine active staff status, active role assignment, permission membership and applicable location scope.

Use stable permission keys, not display labels, in application logic. Example keys:
- `dashboard.view`
- `products.view`, `products.create`, `products.update`, `products.archive`
- `prices.view_cost`, `prices.update`
- `inventory.view`, `inventory.receive`, `inventory.adjust`, `inventory.transfer`
- `orders.view`, `orders.update_status`, `orders.cancel`
- `payments.view`, `refunds.request`, `refunds.approve`, `refunds.process`
- `pos.access`, `pos.sell`, `pos.discount`, `pos.void`, `pos.session.close`
- `customers.view`, `customers.update`
- `promotions.manage`
- `reports.sales.view`, `reports.financial.view`, `reports.export`
- `staff.view`, `staff.invite`, `staff.assign_roles`, `staff.deactivate`
- `settings.view`, `settings.manage`
- `audit.view`

These are candidate keys, not the final approved permission catalogue.

### 5.2 Proposed role boundaries

The following are suggested starting boundaries. They are not a final permission matrix.

| Role | Intended responsibility | Sensitive restrictions |
|---|---|---|
| Super Admin | Full system administration and emergency recovery | Strongest authentication; tightly limited assignment |
| Store Manager | Overall shop operations | Financial and staff powers only where explicitly granted |
| Inventory Manager | Product stock, receiving, counts and transfers | No automatic refund, staff-admin or financial-report access |
| Order Manager | Online order processing and fulfilment | No automatic payment/refund approval |
| Cashier | POS sales and assigned cashier session | No role management, cost-price visibility or refund approval |
| Customer Support | Customer enquiries and permitted order support | Limited personal data; no price/cost or payment secrets |
| Marketing Manager | Promotions, banners and merchandising | No inventory adjustment or financial administration by default |
| Finance Staff | Payment reconciliation, supplier balances and approved financial workflows | No automatic staff-role administration |

The Stage 1 examples also include Owner, Administrator, Sales Staff and Accountant. The final role naming and mapping must reconcile those examples with Stage 2's proposed role set. Avoid granting broad permissions simply because a role title sounds senior.

### 5.3 High-risk actions and separation of duties

Require explicit permissions and audit events for:
- Granting or changing staff roles.
- Changing selling prices or applying exceptional overrides.
- Adjusting stock or writing off damaged goods.
- Approving and processing refunds.
- Voiding or reversing POS sales.
- Changing payment, delivery or tax settings.
- Viewing/exporting sensitive financial or customer data.
- Creating or disabling privileged staff accounts.

Where practical, separate request, approval and execution for high-value refunds, significant stock adjustments and sensitive configuration changes. Thresholds and approval policy are open decisions; do not invent numeric limits.

### 5.4 Enforcement points

Authorisation must be enforced in:
- Server-rendered admin and POS route entry.
- Route handlers and API endpoints.
- Server actions and application service methods.
- Data access functions for sensitive records.
- File/media access where content is private.
- Report and export generation.
- Background jobs and webhook-triggered operations where actor/system privileges apply.

UI navigation visibility is not a security control. Never rely only on middleware or client-side checks. Revalidate permissions at the operation boundary and use deny-by-default behaviour.

## 6. Session and cookie controls

- Use provider-managed sessions and cookies.
- Production cookies must be Secure, HTTP-only and appropriately SameSite.
- Use HTTPS for all production authentication and business traffic.
- Define idle and absolute session lifetimes appropriate to customer versus staff risk.
- Consider shorter idle timeouts for POS/admin sessions.
- Re-authenticate for high-risk actions where appropriate.
- Revoke sessions after password reset, staff deactivation, suspected compromise and relevant role changes.
- Do not log raw cookies, session tokens or authorization headers.
- Avoid shared staff logins; each cashier/staff member must be individually attributable.
- Define POS workstation locking and cashier handover behaviour before POS release.

Exact timeout values and remember-me behaviour remain to be selected and tested.

## 7. Additional security controls

### 7.1 Input, output and request protection

- Validate all input on the server with typed schemas.
- Enforce ownership and permission checks before reading or mutating records.
- Use parameterised database access through the ORM.
- Encode output and avoid unsafe HTML rendering.
- Apply CSRF/origin protections appropriate to cookie-authenticated requests and the selected framework.
- Configure trusted origins explicitly; do not allow arbitrary origins in production.
- Protect against open redirects and unsafe return URLs.
- Use secure response headers, including a considered Content Security Policy, frame protections, MIME sniffing protection and referrer policy.

### 7.2 Abuse prevention

Rate-limit sign-in, registration, password recovery, verification resend, invitation acceptance and other sensitive endpoints. Add bot/abuse controls if measured abuse warrants them. Rate limits must not enable trivial denial of service against legitimate users.

### 7.3 Secrets and configuration

- Keep auth secrets, database credentials, email-provider keys and integration secrets in environment variables or an approved secrets manager.
- Never commit secrets to GitHub or place them in client-exposed variables.
- Use separate credentials for development, staging and production.
- Rotate secrets after suspected exposure and document the process.
- Avoid printing environment values in logs or diagnostics.

### 7.4 Personal data and privacy

Collect only information needed for account, fulfilment, support and legal/business purposes. Restrict access by role and purpose. Define retention, correction, deletion and export processes consistent with applicable Nigerian requirements. Do not treat this plan as legal compliance advice.

### 7.5 Audit and security logging

Record security-relevant events such as:
- Successful and failed staff sign-in events, with careful minimisation.
- Staff invitation, activation, deactivation and role changes.
- Permission-denied events for sensitive actions where useful.
- Password/security setting changes.
- Refund approvals and processing.
- Price overrides, stock adjustments and POS voids.
- Sensitive report exports and settings changes.

Do not log passwords, session tokens, verification/reset tokens, card data, secrets or full sensitive payloads. Protect audit records from ordinary editing/deletion and restrict access.

## 8. Authentication context and route policy

Proposed route classes:

| Route class | Access |
|---|---|
| Public storefront, catalogue and policy content | Public |
| Customer account and order history | Authenticated customer, with ownership checks |
| Guest order lookup, if approved | Separate high-entropy verification mechanism and strict rate limits |
| Admin pages and APIs | Active staff identity plus required permission |
| POS pages and APIs | Active staff identity plus POS-specific permission and valid session context |
| Authentication callbacks | Provider-verified requests and strict origin/configuration checks |
| Payment webhooks | Provider signature/authenticity verification, idempotency and event validation; not ordinary user-session auth |
| Internal jobs | Explicit service identity/secret and least privilege |

A signed-in customer must receive 403/denial for staff-only functions, not be silently treated as staff. Unauthenticated access to protected resources should receive an authentication challenge/401 according to route type.

## 9. Initial security test plan

Automated tests must prove at least:

### Authentication
- Customer registration creates no staff permissions.
- Sign-in and sign-out work and sessions are invalidated appropriately.
- Unverified accounts are restricted according to policy.
- Password recovery is single-use and expires.
- Rate limiting and privacy-preserving recovery responses work.
- Staff invitation cannot be self-issued or self-elevated.

### Authorisation
- Anonymous users cannot access admin/POS operations.
- Authenticated customers cannot access admin/POS operations.
- Staff without the required permission are denied.
- Inactive staff are denied even if an old session cookie exists.
- A role assignment change takes effect within the defined revocation window.
- Location-scoped permissions cannot access another location's restricted records.
- Direct API/server-action calls are protected even if the UI is bypassed.
- Exports enforce the same permissions as on-screen reports.

### Privilege escalation and business actions
- Public registration cannot set role, permission, staff status or employee identity.
- A cashier cannot approve refunds or assign roles.
- Inventory roles cannot access cost or financial reports without explicit permission.
- Staff cannot approve their own high-risk action where separation of duties is required.
- A disabled staff member cannot open a new POS session or complete a sale.

### Security and regression
- Cookie flags and HTTPS behaviour are correct in production configuration.
- Trusted-origin/CSRF protections reject invalid requests.
- Sensitive tokens and secrets do not appear in logs or client bundles.
- Security headers are present and validated.
- Permission checks are tested at service/API boundaries.
- Existing public product browsing and checkout flows remain accessible according to approved policy.

## 10. Implementation sequence and dependencies

1. Validate Better Auth and Next.js compatibility and configuration choices.
2. Define identity-to-customer/staff linking rules and public registration defaults.
3. Define the permission catalogue and owner-approved role matrix.
4. Define staff bootstrap, invitation, activation and deactivation workflows.
5. Configure provider-managed sessions, cookies, verification and recovery.
6. Implement server-side authentication helpers and deny-by-default permission guards.
7. Protect admin and POS route groups and all underlying operations.
8. Add audit events for sensitive identity and permission operations.
9. Add rate limiting, trusted-origin/CSRF protections, headers and secret handling.
10. Implement automated authentication, authorisation and privilege-escalation tests.
11. Validate in isolated development/staging environments before production configuration.

This is a dependency order, not permission to start implementation. Detailed acceptance criteria and migration requirements will be included in the approved implementation plan.

## 11. Open decisions and gates

1. **RESOLVED 15 December 2026:** The eight canonical role names, complete permission grants, location-scope semantics and cross-cutting authorization rules are approved and recorded in `HOMART-PHASE-3-AUTHORIZATION-MATRIX-PROPOSAL.md` (D-013).
2. Whether MFA is mandatory for all staff, privileged staff only, or deferred; recommendation is to require stronger authentication for privileged access.
3. Exact staff invitation and first Super Admin bootstrap procedure.
4. Customer email verification policy and any phone verification requirement.
5. Session idle/absolute lifetimes for customer, admin and POS contexts.
6. Whether staff may also use customer accounts and how account contexts are selected.
7. Password recovery and session invalidation behaviour.
8. Whether high-risk operations require re-authentication or MFA step-up.
9. Rate-limit thresholds and abuse-control provider, based on testing and hosting constraints.
10. Guest order lookup mechanism, if guest checkout is approved.
11. Audit retention and access policy.
12. Applicable privacy and data-retention obligations.
13. Staff device/POS workstation lock and cashier handover policy.

Recommendations in this document do not silently resolve these owner decisions.

## 12. Acceptance criteria for Stage 3.3

Stage 3.3 planning can be marked complete when:
- Authentication provider responsibilities and business identity boundaries are documented.
- Customer and staff lifecycle flows are documented.
- The permission catalogue and role matrix are reviewed and approved.
- Admin/POS route and operation protection rules are explicit.
- Session, recovery, verification and revocation expectations are defined.
- Security controls and secrets handling are specified.
- High-risk action/audit requirements are defined.
- Automated negative and privilege-escalation tests are specified.
- Open decisions have owners/checkpoints and do not block unrelated planning.
- The owner explicitly approves the Stage 3.3 plan.

**Original planning approval:** Approved by the project owner on 29 November 2026 as the Stage 3.3 planning baseline. **Execution authorization update (15 December 2026):** The owner subsequently approved D-013 and explicitly authorized Phase 3 implementation on `phase-3/authentication-foundation`. This execution authorization supersedes the original no-coding limitation for the approved Phase 3 scope only. It does not authorize production security changes, live staff onboarding, or enabling privileged workflows whose separate bootstrap, MFA, session and operational policy gates remain open. See Section 13 and the owner-approved authorization matrix.


## 13. Execution decision addendum — 15 December 2026

The project owner approved the complete staff authorization baseline on 15 December 2026. The approved matrix is maintained in `HOMART-PHASE-3-AUTHORIZATION-MATRIX-PROPOSAL.md` and covers:

- Eight canonical roles and reconciliation with Stage 1 role examples.
- Permission-by-permission grants for the planned administration and POS modules.
- Deny-by-default enforcement and server-side permission checks.
- Explicit location-scope semantics; a null location assignment does not grant global access.
- Multiple-role aggregation within the applicable scope.
- Separation of duties for refunds and other high-risk actions.
- Restricted Super Admin authority and owner-controlled provisioning.

D-013 is therefore **DECIDED**. The approved matrix is the baseline for Phase 3 implementation. The following remain separate open decisions: first Super Admin bootstrap/recovery, MFA requirements, customer/staff/POS session lifetimes and revocation policy, invitation lifecycle details, rate-limit thresholds, audit retention, and business thresholds for refunds, discounts and stock adjustments. They must be resolved before the affected privileged workflows are enabled. They do not authorize bypassing any security gate.

The Phase 3 implementation branch is `phase-3/authentication-foundation`. All schema changes must be made through reviewed Prisma migrations and tested on a new isolated Neon branch; do not migrate the parent development branch or production as part of this work.
