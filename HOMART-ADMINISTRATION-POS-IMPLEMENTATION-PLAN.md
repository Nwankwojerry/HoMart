# HoMart — Administration & POS Implementation Plan

**Document:** HOMART-ADMINISTRATION-POS-IMPLEMENTATION-PLAN.md  
**Project:** HoMart  
**Version:** 1.0  
**Status:** Approved by project owner  
**Stage:** Stage 3 — Implementation Planning  
**Milestone:** 3.7 — Administration & POS Planning  
**Prepared:** 29 November 2026  
**Approved:** 29 November 2026  
**Approval:** Explicit project-owner approval received.  
**Depends on:** Approved Stage 1 Requirements Specification, Stage 2 UI/UX & Technical Architecture Specification, Stage 3.2 Database Design Specification, Stage 3.3 Authentication & Security Plan, Stage 3.4 Core Commerce Engine Plan, Stage 3.5 Storefront Plan and Stage 3.6 Checkout, Orders, Payments & Delivery Plan.

---

## 1. Purpose and status

This document defines the planned staff-facing administration system and the point-of-sale (POS) interface for HoMart's initial physical shop.

The administration system manages the online retail business: catalogue, inventory, online orders, customers, promotions, content, staff access, payments/refunds, reporting and store configuration. POS supports staff selling products to walk-in customers, taking payment, issuing receipts and handling approved sale corrections or returns.

This is a planning specification only. It does not create application code, database migrations, live payment integrations, hardware configuration or production staff accounts. This document is the approved Stage 3.7 planning baseline.

## 2. Operating context and boundaries

- HoMart is one retail business, not a multi-vendor marketplace.
- Initial operations assume one physical shop and one online storefront.
- Online orders and physical POS sales are distinct transaction types.
- Both channels use the shared catalogue, product variants, prices, inventory and central database.
- Initial POS is connected to the central application/database; offline POS is not included in the initial launch.
- Multi-location support may exist structurally in the data model, but active multi-branch operations are not assumed for launch.
- Staff access is governed by the approved Stage 3.3 authentication and security plan.
- Customer-facing account functions remain in the storefront; staff use the administration/POS interfaces.

## 3. Interface separation

### 3.1 Administration

Administration is the operational control centre for authorised staff. It should provide modules according to each staff member's permissions rather than exposing every feature to every user.

### 3.2 POS

POS is a focused checkout workspace optimised for quick, accurate counter sales. It should minimise navigation and unnecessary data entry while enforcing the same pricing, inventory and permission rules as the rest of HoMart.

### 3.3 Shared services

Neither interface may implement its own independent price or stock calculations. Both call shared server-side business services for:
- Product and variant lookup.
- Active price and promotion evaluation.
- Inventory availability and stock movements.
- Payment recording.
- Transaction creation and status history.
- Returns/refunds where authorised.
- Audit logging and reporting.

The UI is not a security boundary. Every privileged operation must be authorised and validated server-side.

## 4. Administration navigation and page inventory

Proposed navigation groups:

| Module | Main capabilities | Primary permissions |
|---|---|---|
| Dashboard | Operational overview and alerts | dashboard.view |
| Products | Create/edit/archive products and variants | products.view/create/update/archive |
| Categories & brands | Manage catalogue taxonomy and brands | catalogue.manage |
| Product media | Upload, reorder and manage product images | products.media.manage |
| Pricing & promotions | Prices, scheduled changes and promotions | pricing.view/manage, promotions.manage |
| Inventory | Stock levels, movements, adjustments and transfers | inventory.view/adjust/transfer |
| Online orders | Review, process, cancel and fulfil orders | orders.view/process/cancel |
| Deliveries | Dispatch, tracking and exception handling | deliveries.view/manage |
| POS sales | View physical sales and receipts | pos.sales.view |
| Customers | Customer profiles and support context | customers.view/manage |
| Payments & refunds | Payment history, refund requests/approvals and reconciliation | payments.view, refunds.request/approve |
| Returns | Return requests, receipt, inspection and disposition | returns.view/manage |
| Content & banners | Manage homepage content, help and policy content | content.manage |
| Staff & roles | Staff records, assignments and permission administration | staff.manage, roles.manage |
| Reports | Sales, inventory, payments and operational reports | reports.view |
| Store settings | Approved business configuration | settings.view/manage |
| Audit log | Review privileged actions and changes | audit.view |

Exact route names and component structure are implementation details to settle during foundation planning. Navigation items must be generated from effective permissions; hidden navigation alone is not sufficient protection.

## 5. Dashboard

The dashboard should help each authorised role understand the operational work requiring attention.

Potential dashboard cards:
- Today's online orders and physical POS sales.
- Orders awaiting review or processing.
- Orders ready for dispatch.
- Delivery exceptions.
- Low-stock items.
- Recent stock adjustments.
- Payment exceptions or unreconciled transactions.
- Refunds awaiting approval or completion.
- POS sessions currently open.
- Recent sales summaries.

Dashboard data must respect permissions and scope. For example, a cashier should not automatically see finance-wide reports or staff administration. Avoid presenting a metric if its definition is unclear or the underlying data is incomplete. Display reporting time zone and date range clearly.

## 6. Product and catalogue administration

Authorised staff should be able to:
- Create and edit product records.
- Assign products to one or more active categories.
- Assign a brand where relevant.
- Create and manage variants, SKU and barcodes.
- Maintain structured product attributes/specifications.
- Upload, reorder and designate product images.
- Save products as draft or publish them.
- Archive discontinued products without deleting historical transaction references.
- Preview customer-facing product presentation where practical.

Controls:
- Validate unique slugs, SKUs and barcodes.
- Prevent publishing a product that lacks required launch fields.
- Validate variant-specific information.
- Do not expose unpublished products to public storefront APIs.
- Confirm destructive-looking actions such as archive or unpublish.
- Record actor, timestamp and meaningful before/after values for important changes.
- Do not allow catalogue edits to rewrite historical order/POS item snapshots.

Product creation, publishing and media permissions should be separable if operational roles require it.

## 7. Pricing and promotions administration

Capabilities:
- View current and scheduled variant prices.
- Create a future-dated price change.
- Review price history.
- Create, schedule, activate, pause and end promotions.
- Assign eligible products/variants and configure approved conditions.
- Preview customer-facing prices before activation.

Controls:
- Store money as decimal values in NGN for launch.
- Validate promotion dates, discount bounds and eligibility.
- Prevent invalid or conflicting promotions according to the approved promotion rules.
- Record who created, approved and activated price/promotion changes.
- Restrict price overrides and exceptional discounts to authorised roles.
- Preserve the actual unit price/discount applied to each historical sale.

The precise approval threshold for price changes, maximum discount, stacking rules and promotion eligibility are open policy decisions. Do not invent these values in code.

## 8. Inventory administration

Inventory views should show, by product variant and location:
- Quantity on hand.
- Quantity reserved.
- Available quantity, calculated from on-hand less reserved.
- Recent stock movements.
- Low-stock state where a threshold is configured.
- Relevant purchase/receipt or transfer references where supported.

Permitted operations, according to role:
- Receive stock against an approved purchase order/goods receipt.
- Record a stock adjustment with a required reason.
- Perform a stock count and reconcile discrepancies.
- Initiate/receive/dispatch a stock transfer if multiple locations are enabled.
- View movement history.

Controls:
- Do not directly overwrite inventory quantities without a corresponding movement record.
- Stock adjustments require a reason and actor.
- Large or sensitive adjustments may require separate approval; threshold remains open.
- Use transaction-safe updates and prevent negative available stock.
- Distinguish quantity on hand, reserved, available, damaged and quarantined quantities where the final inventory policy requires it.
- Do not restock returned items until inspection and approval.
- Keep an append-only stock movement history with reference to the source transaction.

## 9. Online order and delivery administration

Order queue capabilities:
- Search by order number and permitted customer/contact fields.
- Filter by order, payment and fulfilment status independently.
- View order item and address snapshots.
- View payment attempts and verified payment status.
- Identify COD amount due and collection state.
- Review delivery zone, method, fee and tracking details.
- Add internal notes that are not exposed to customers.
- Process, pack, mark ready for dispatch and record dispatch/delivery events.
- Handle cancellation and exceptions using approved transition rules.

Controls:
- Staff actions must be authorised by role and any location scope.
- State changes must use server-side transition services.
- Every meaningful state change records actor, time and reason.
- Staff cannot manually mark an online payment successful without verified provider evidence or a controlled reconciliation process.
- Changes to address, order lines or total after placement must follow an explicit correction policy and retain history.
- Do not permit silent product substitutions; require customer consent and an auditable workflow if substitutions are later approved.
- Customer support views should mask or limit sensitive fields not needed for their task.

## 10. Customer administration and support

Authorised staff may need to:
- Search a customer using permitted identifiers.
- View contact details and relevant order history.
- Assist with address corrections through a verified process.
- Record internal support notes.
- Help customers understand order, delivery, return or refund status.

Controls:
- Do not allow staff to impersonate customers or access credentials.
- Do not expose passwords, session tokens or authentication secrets.
- Restrict export of customer information.
- Log access to sensitive customer records where appropriate.
- Apply least-privilege visibility and retention policy.
- Customer account ownership and profile changes remain governed by Stage 3.3.

## 11. Returns, refunds and payment administration

### 11.1 Returns

The admin workflow should support:
1. Find the original online order or POS sale.
2. Create or review a return request.
3. Validate eligible original line items and quantities.
4. Record receipt of returned goods.
5. Inspect condition and record sellable/damaged/defective disposition.
6. Approve or reject the return according to policy.
7. Create stock movements only for approved restock quantities.
8. Link any refund or exchange to the original transaction.

A return request does not itself create a refund or increase stock.

### 11.2 Refunds

Proposed workflow:
- Customer support or authorised staff submits a refund request with reason and amount.
- A separately authorised manager/finance role approves or rejects it.
- Approved refund is submitted through the original payment method/provider where supported.
- Provider response is verified and reconciled.
- Refund status and customer notification are updated.

The previously established planning baseline requires manager/finance approval for refunds rather than cashier self-approval. Exact amount thresholds and exceptional approval paths remain open.

### 11.3 Payment administration

Show payment attempts, references, amounts, currencies, statuses, provider events and reconciliation exceptions. Never expose provider secret keys or raw card credentials. A manual reconciliation action must require permission, evidence, reason and audit history; it must not be a casual status dropdown.

## 12. Staff roles and permission model

Stage 2 proposed the following role set as a starting point:

| Role | Typical responsibility | Example access |
|---|---|---|
| Super Admin | Full platform/business configuration | All explicitly granted system permissions |
| Store Manager | Day-to-day store operations | Orders, inventory oversight, POS oversight, operational reports |
| Inventory Manager | Catalogue stock and receiving | Inventory, stock movements, goods receipts, transfers |
| Order Manager | Online order processing | Orders, delivery workflow, customer order context |
| Cashier | Counter sales | POS session, product lookup, sale, receipt, permitted cash operations |
| Customer Support | Customer assistance | Limited customer/order/return views and support notes |
| Marketing Manager | Promotions and merchandising | Promotions, banners and approved content |
| Finance Staff | Financial oversight | Payments, reconciliation, refund approval and finance reports |

These are role templates, not a claim that every role must be staffed at launch. Effective permissions should be assigned through role-permission mappings, with optional location scope. A staff member may hold multiple roles only where authorised.

### Permission design rules

- Deny by default.
- Grant only permissions required for the role.
- Separate view, create, update, approve, publish, export and delete/archive actions where meaningful.
- Enforce permissions in server-side services and routes.
- Scope location-sensitive permissions to the applicable shop/location.
- Log role assignments, removals and sensitive permission changes.
- Require re-authentication or additional verification for especially sensitive actions where appropriate.
- Do not allow users to grant themselves higher privileges.
- Protect Super Admin assignment and recovery through a tightly controlled process.

A complete permission matrix must be reviewed before implementation. The role names alone are not sufficient authorization logic.

## 13. POS operating workflow

### 13.1 Cashier sign-in and session

- Staff signs in through the approved staff authentication flow.
- Cashier opens a POS session for the correct location/register.
- Opening cash float is recorded if cash is accepted.
- Only an authorised staff member can open or take over a session according to policy.
- A cashier cannot process sales in a closed session.

### 13.2 Product lookup

Support:
- Barcode scan input.
- SKU lookup.
- Product/variant name search.
- Clear variant selection where a product has multiple sellable variants.

The POS must resolve the scanned code to an active variant and retrieve current server-side price and availability. Unknown or inactive barcodes should produce a clear error rather than a guessed product match.

Hardware selection (scanner model, keyboard-wedge compatibility, touchscreen, receipt printer, cash drawer) remains pending. The initial UI should work with standard keyboard input and be tested against chosen hardware before launch.

### 13.3 Sale cart

Cashier can:
- Add variants to a sale.
- Increase/decrease quantity.
- Remove a line before completion.
- Review line price, quantity, discount if permitted, subtotal and total.
- Associate a customer when needed, while supporting walk-in customers without accounts.

Controls:
- Price and totals are recalculated on the server.
- Stock availability is checked at completion and updated atomically.
- A product cannot be sold if inactive or unavailable.
- Cashier cannot arbitrarily edit unit price.
- Discount/price override requires the relevant permission and reason.
- The sale must not be completed twice by repeated submission.

### 13.4 Payment and split tender

The POS should support recording one or more payment tenders for a sale, allowing split tender such as cash plus bank transfer if the business confirms the supported methods.

Potential tender types:
- Cash.
- Bank transfer.
- Card/POS terminal.
- Other explicitly approved tender.

These are candidate methods, not a final launch list. Card terminal integration may initially be external/manual confirmation; never record a card payment as successful merely because a cashier selected “card.” The method of verifying transfers and terminal outcomes must be documented.

Controls:
- Total collected must reconcile with the sale total before completion, unless an approved credit/partial-payment policy exists.
- Record each tender amount, method, reference and responsible cashier.
- Prevent duplicate tender submissions.
- For external transfers, require an approved verification procedure and record the evidence/reference.
- Never store card number, PIN or CVV.
- Refunds are separate transactions and must follow approval rules.

### 13.5 Sale completion and receipt

On successful sale completion:
- Persist the POS sale and line snapshots.
- Persist each tender/payment record.
- Create corresponding stock movements atomically.
- Mark sale completed only when the required payment condition is met.
- Generate a unique, non-guessable or suitably structured receipt reference.
- Offer receipt print and/or digital delivery according to configured options.
- Preserve the sale record if printer hardware fails; printing failure must not create a second sale.

Receipt content may include:
- HoMart name and verified business contact details.
- Receipt number and date/time.
- Items, variant/description, quantity, unit price and line totals.
- Discounts and final total.
- Tender methods and amounts, with safe references.
- Cashier/register reference where appropriate.
- Approved return/exchange policy summary.

Do not invent tax registration details, business address or legal receipt wording. Final receipt fields require finance/legal confirmation.

### 13.6 Sale cancellation and correction

Before completion, cashier may edit the draft cart within permissions. After completion, do not delete or rewrite the sale. Corrections must use controlled void/reversal, return and refund processes with reason, approval where required and linked stock/financial movements.

## 14. POS session management and cash reconciliation

Session workflow:
1. Cashier opens session and records opening float.
2. Sales and tender transactions are linked to that session.
3. Cash movements such as paid-in/paid-out may be supported only with a defined reason and permission.
4. Cashier requests session closure.
5. System calculates expected cash based on opening float, cash sales, cash refunds and approved cash movements.
6. Cashier enters counted cash.
7. System records variance.
8. Supervisor reviews and closes or flags the session according to policy.

Controls:
- A session cannot be closed while a sale/payment operation is still processing.
- Session closure should not rewrite completed sales.
- Expected cash is calculated from recorded transactions, not manually entered.
- Cash variance requires explanation and may require supervisor review.
- Non-cash tender reconciliation is separate from physical cash count.
- Reopening a closed session must be a privileged, audited exception.

Opening float, paid-in/out permissions, variance thresholds, supervisor sign-off and multiple tills/registers are open operational decisions.

## 15. Receipt and document management

- Use a unique receipt identifier and protect against duplicates.
- Preserve receipt/sale association for reprints.
- Mark reprints as copies where required by policy.
- Refund/return documents must reference the original receipt and sale.
- Receipt generation should be reproducible from immutable sale snapshots.
- Printer failure must not roll back a valid completed sale.
- Digital receipts must be sent only to a verified or customer-confirmed destination.
- Avoid exposing personal information unnecessarily on receipts.

The data model should have one canonical source for the receipt number; do not maintain conflicting independent receipt numbers in both the sale and receipt records. The final schema review must decide whether the POS sale owns the canonical number and receipt records represent issuance/reprint events, or whether a receipt record owns it.

## 16. Reporting and operational views

Potential reports:
- Online sales versus POS sales.
- Gross sales, discounts, refunds and net sales with clear definitions.
- Sales by product, variant, category, date and channel.
- Payment method and provider breakdown.
- Cashier/session totals and cash variances.
- Stock on hand, reserved and available.
- Stock movement and adjustment history.
- Low-stock and out-of-stock catalogue.
- Order processing and delivery performance.
- Returns/refunds and reason breakdown.
- Promotion performance.
- Reconciliation exceptions.

Requirements:
- Apply permission checks to every report and export.
- Clearly define gross/net sales, tax, refunds, cancellations and date basis.
- Use consistent time zone and currency display.
- Exports should be limited, audited and avoid unnecessary personal data.
- Start with transactional database queries and indexes; consider materialized views or a separate analytics system only when measured workload justifies it.
- Do not present estimates as audited accounting figures.

## 17. Audit, security and operational safeguards

Audit important actions:
- Product publish/archive and price/promotion changes.
- Stock adjustments, receipts and transfers.
- Order cancellation, manual status changes and delivery exceptions.
- Payment reconciliation and refund request/approval.
- POS session open/close, cash variance and sale void/reversal.
- Staff role and permission changes.
- Store setting and policy changes.
- Customer record access or export where appropriate.

Audit records should identify actor, action, entity, timestamp, reason and safe before/after values. Never log passwords, session tokens, provider secrets, CVV or full card details.

Other controls:
- Enforce staff authorization on the server.
- Require explicit location scope where applicable.
- Use transaction-safe stock and payment operations.
- Protect against duplicate POS submissions and repeated barcode/checkout actions.
- Lock or safely coordinate concurrent sales of the same final stock unit.
- Require reasons and appropriate approvals for sensitive overrides.
- Monitor failed sign-ins and suspicious privileged operations.
- Back up data and test restoration under the platform operations plan.

## 18. UX, accessibility and device requirements

Administration:
- Clear data tables with search, filters, pagination and meaningful empty/error states.
- Confirm high-impact actions and distinguish reversible from irreversible operations.
- Display status labels consistently.
- Make permission denials understandable without leaking protected information.
- Support desktop and tablet layouts for operational workflows.

POS:
- Optimise for fast counter use and large touch targets.
- Keep product search, cart, total and payment action prominent.
- Support keyboard operation and scanner input.
- Avoid modal-heavy flows that slow down routine sales.
- Provide clear feedback for out-of-stock, unknown barcode, payment pending and printer failure.
- Prevent accidental duplicate completion.

Both interfaces:
- Keyboard accessibility, visible focus and labelled controls.
- Accessible validation and status announcements.
- Responsive layouts and readable contrast.
- No essential action communicated by colour alone.

## 19. Testing and acceptance evidence

### Administration and permissions
- Every page/API/action enforces the correct permission server-side.
- A user cannot gain privileges by editing browser requests or role fields.
- Location-scoped users cannot act outside their assigned location.
- Product create/edit/publish/archive preserves historical transactions.
- Price and promotion changes are validated, effective-dated and audited.
- Inventory adjustments always create movement records.
- Staff/customer sensitive data is restricted by role.

### Online order operations
- Order filters use distinct order/payment/fulfilment states.
- Staff transitions follow the approved state machine.
- Payment state cannot be manually forged through UI/API.
- Cancellation, delivery exceptions and refund handoffs are audited.
- Customer support cannot access unrelated private data.

### POS sales
- Barcode, SKU and name lookup resolve the correct active variant.
- Current price and stock are fetched server-side.
- Concurrent POS and online purchase of final stock cannot oversell.
- Completed sale, tender records and stock movements are atomic.
- Duplicate submission does not create a second sale or stock deduction.
- Walk-in sale works without a customer account.
- Split tenders reconcile exactly to sale total if enabled.
- Unsupported/unverified payment tender cannot be marked collected.
- Completed sales are corrected through linked reversal/return records, not deletion.

### POS sessions and receipts
- Cashier cannot sell without an open authorised session.
- Session close calculates expected cash accurately.
- Cash variance is recorded and reviewed according to policy.
- Receipt number is unique and reprint does not create a new sale.
- Printer failure does not duplicate or lose the completed sale.

### Returns, refunds and reporting
- Returned quantity cannot exceed eligible original quantity.
- Stock is restocked only after approved inspection.
- Refunds cannot exceed refundable captured balance.
- Cashier cannot self-approve restricted refunds.
- Reports reconcile to underlying transactions and clearly define metrics.
- Exports enforce permissions and are audited.

### Quality and resilience
- Unit, integration, permission, concurrency and end-to-end tests pass.
- POS critical flows are tested on chosen devices/hardware.
- Network interruptions do not duplicate sales or tenders.
- Backup/restore and audit-log integrity are validated.
- Typecheck, lint and production build pass.

## 20. Implementation sequence

1. Finalise staff role/permission matrix and location scope.
2. Implement protected administration layout and server-side authorization.
3. Implement dashboard and navigation based on effective permissions.
4. Implement catalogue, pricing and promotion administration.
5. Implement inventory views, adjustments, receiving and transfer operations.
6. Implement online order, delivery, payment and refund administration.
7. Implement customer support views with privacy controls.
8. Implement POS session lifecycle and cashier workspace.
9. Implement product lookup and sale cart.
10. Implement payment tender recording, split tender if approved, and sale completion.
11. Implement receipt generation/reprint and printer integration after hardware selection.
12. Implement returns/void/reversal workflows.
13. Implement reports, audit views and reconciliation queues.
14. Add hardware, concurrency, security, accessibility and end-to-end tests.

This order may be refined as operational decisions are resolved. Approval of this plan does not authorise coding or live payment/hardware activation.

## 21. Open decisions

1. Final staff role/permission matrix and which roles are staffed at launch.
2. Whether Super Admin is a separate system role and how it is provisioned/recovered.
3. Whether roles are scoped to locations from launch.
4. Price change and promotion approval thresholds.
5. Maximum discount and who may override a price at POS.
6. Low-stock threshold ownership and alerting.
7. Stock adjustment approval threshold and cycle-count process.
8. Whether purchase order/goods receipt administration is part of initial admin release.
9. Whether returns are handled at POS, admin, or both.
10. Refund approval thresholds and exceptional paths.
11. POS tender methods at launch (cash, bank transfer, card terminal or others).
12. How bank transfers and external card terminal payments are verified.
13. Whether split tender is enabled at launch.
14. Whether sales on account/credit or partial payment are excluded (recommended to exclude unless explicitly approved).
15. Opening float, paid-in/out, cash variance and session closure policy.
16. Number of registers/tills and cashier session takeover rules.
17. Barcode scanner, receipt printer, cash drawer and device choices.
18. Receipt format, legal/tax fields and digital receipt policy.
19. Whether multiple physical locations become active in the first release.
20. Which reports are required at launch and who can export them.
21. Staff access to customer personal data and audit visibility.
22. Whether offline POS remains excluded from initial launch (current baseline: excluded).
23. How long POS/receipt records and audit logs are retained under legal/business policy.

## 22. Acceptance criteria for Stage 3.7

Stage 3.7 planning can be marked complete when:
- Administration modules and navigation are agreed.
- Staff roles and permission matrix are explicit and enforceable.
- Catalogue, pricing, promotions and inventory workflows are defined.
- Online order, delivery, customer support, payment and refund administration are specified.
- POS session, product lookup, cart, payment, sale completion and receipt workflows are explicit.
- Cash reconciliation and correction/return processes are defined.
- Shared inventory and transaction safety between online and POS are clear.
- Reporting, audit, privacy and export controls are documented.
- Hardware assumptions and dependencies are identified.
- Launch scope is separated from future capabilities.
- Test and operational acceptance evidence is defined.
- The project owner explicitly approves this plan.

**Approval record:** Approved by the project owner on 29 November 2026. Version 1.0 is the approved Stage 3.7 planning baseline. This approval authorises progression to the next planning milestone; it does not authorise application coding or production operations.
