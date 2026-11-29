# HoMart — Checkout, Orders, Payments & Delivery Implementation Plan

**Document:** HOMART-CHECKOUT-ORDERS-PAYMENTS-DELIVERY-PLAN.md  
**Project:** HoMart  
**Version:** 1.0  
**Status:** Approved by project owner  
**Stage:** Stage 3 — Implementation Planning  
**Milestone:** 3.6 — Checkout, Orders, Payments & Delivery Planning  
**Prepared:** 29 November 2026  
**Approved:** 29 November 2026  
**Approval:** Explicit project-owner approval received.  
**Depends on:** Approved Stage 1 Requirements Specification (Version 1.0), Stage 2 UI/UX & Technical Architecture Specification (Version 1.0), Stage 3.2 Database Design Specification (Version 1.0), Stage 3.3 Authentication & Security Plan (Version 1.0), Stage 3.4 Core Commerce Engine Plan (Version 1.0), and Stage 3.5 Storefront Plan (Version 1.0).

---

## 1. Purpose and status

This document plans the complete online purchase lifecycle after a customer chooses to check out: cart validation, customer and address capture, delivery serviceability, delivery pricing, stock reservation, order creation, payment processing, Pay on Delivery, order management, fulfilment, delivery tracking, cancellation, failure handling and customer communications.

It is a planning specification, not implementation. It does not create application code, payment-provider accounts, API credentials, database migrations, live delivery integrations or production settings. This document is the approved Stage 3.6 planning baseline.

This plan focuses on online orders and home delivery. Physical walk-in sales remain a separate POS transaction workflow in Stage 3.7. Online orders and POS sales share catalogue, pricing, inventory, payment, refund and reporting foundations where appropriate.

## 2. Business context and scope

HoMart is a single-business retailer in Nigeria, initially operating one physical shop and an online storefront. The initial currency is NGN. Nationwide delivery is intended, but only to destinations that HoMart can actually service.

### Included in this milestone

- Checkout entry and authoritative cart revalidation.
- Customer identity/contact and delivery-address capture.
- Guest and signed-in checkout pathways, subject to owner decision.
- Delivery-zone/serviceability lookup.
- Delivery method selection and fee calculation.
- Order totals and immutable transaction snapshots.
- Shared inventory reservation and safe order creation.
- Online payment provider integration boundary.
- Pay on Delivery workflow and controls.
- Order statuses, staff processing and customer-visible tracking.
- Dispatch, delivery outcomes and exception handling.
- Cancellation, payment failure, retry and refund handoffs.
- Notifications and audit events.
- Security, reconciliation, testing and operational acceptance criteria.

### Not included as full implementation here

- Physical POS sale/session workflow (Stage 3.7).
- Full returns and inspection workflow (to be designed with the relevant operations scope; database foundation exists).
- Supplier procurement and inventory costing.
- Advanced courier optimisation or route planning.
- A multi-carrier shipping marketplace.
- Click-and-collect unless explicitly approved.
- Offline checkout or offline payment capture.

## 3. End-to-end order lifecycle

The planned high-level journey is:

1. Customer reviews cart.
2. Server validates each product/variant, current price, promotion eligibility and requested quantity.
3. Customer provides or confirms contact details.
4. Customer provides delivery destination.
5. Server checks whether the destination is serviceable.
6. Server calculates available delivery methods, estimated delivery information and delivery charge using configured rules.
7. Customer selects an available method.
8. Server calculates the final payable amount and presents an order summary.
9. Customer chooses an available payment method.
10. Server creates an order using a safe, idempotent operation and reserves stock according to the approved reservation policy.
11. For online payment, the server initiates a payment attempt with the configured provider and the customer completes provider checkout.
12. The provider's verified server-to-server event is used to confirm payment; browser redirect alone is not proof.
13. For Pay on Delivery, the order enters the approved COD confirmation/processing path and remains unpaid until payment is collected and recorded.
14. Staff process and prepare the order.
15. Staff dispatch the order and record delivery progress.
16. Delivery completion or exception is recorded.
17. Customer receives status updates and can view the order through a secure account or approved guest lookup.

The exact status transitions, reservation trigger and COD controls must be finalised before implementation. A status label must have one clear business meaning and must not combine payment, order and delivery state.

## 4. Checkout validation and trusted calculations

### 4.1 Server-side cart revalidation

At checkout, the server must reload the cart and validate every line against authoritative records:
- Product is active/published and purchasable.
- Variant belongs to the product and is active.
- Variant is valid for sale.
- Current selling price is available in NGN.
- Applicable promotion is valid for the selected item, quantity, customer and time.
- Requested quantity is a positive allowed integer and within policy limits.
- Stock can be reserved/allocated at the selected fulfilment location.
- Product/variant is not restricted from the selected fulfilment route.

Do not trust client-submitted product name, SKU, unit price, discount, tax, subtotal, delivery fee, stock status or grand total. Client values are display hints only. The server recalculates all financial values.

### 4.2 Price changes

If a price or promotion changes after the customer added an item:
- Recalculate using the current approved pricing rules.
- Clearly show the changed line price and updated total.
- Require customer review/confirmation before placing the order.
- Preserve the final applied amount in the order-item snapshot.
- Never silently charge a changed amount.

### 4.3 Invalid or unavailable cart items

If an item is unpublished, discontinued, no longer available or has insufficient stock:
- Identify the affected item and explain the issue.
- Do not silently substitute another product or variant.
- Allow the customer to update or remove the item.
- Recalculate the cart after the correction.
- Do not create an order with invalid lines.

### 4.4 Quantity and abuse controls

Apply reasonable server-side quantity limits, request validation, rate limits and abuse monitoring. Final maximum quantity per line/order is a business setting to decide. Do not rely on HTML input limits alone.

## 5. Customer identity and contact information

### 5.1 Signed-in customers

- Resolve customer identity from the validated server session and linked customer profile.
- Never accept a browser-supplied customer ID as proof of ownership.
- Allow the customer to choose a saved address or enter a new destination.
- Preserve the order-time contact and address snapshots even if the customer later edits their profile.

### 5.2 Guest checkout

Stage 1 records guest checkout as a proposed baseline pending owner approval. The system design should support guest checkout without requiring a redesign, but this plan does not treat it as approved until the owner confirms it.

If guest checkout is approved:
- Capture the minimum contact information needed for order communication and fulfilment.
- Verify control of the email or phone where required by the approved policy.
- Link a guest order to a customer profile only through a safe, verified account-claim or merge process.
- Do not reveal order details based only on an easily guessed order number.
- Use expiring, unguessable access tokens or an equivalent secure verification flow for guest order lookup.
- Do not expose private delivery address, payment data or recipient details to an unverified visitor.

### 5.3 Contact fields

Proposed checkout contact data includes customer/recipient name, email and phone. Required/optional fields, phone verification, email verification and whether recipient differs from purchaser must be finalised. Normalise phone numbers consistently and validate them server-side; do not assume a syntactically valid number is reachable.

## 6. Delivery destination and serviceability

### 6.1 Destination capture

The delivery address should capture sufficient information for a driver or delivery partner to locate the recipient:
- Recipient name.
- Recipient phone.
- State.
- City/town.
- Area/neighbourhood.
- Street/building/house details and address line(s).
- Landmark or delivery instruction where useful.
- Postal code where available/applicable.
- Country code, initially NG.

The exact required fields and address validation approach must suit real Nigerian delivery operations. Do not make postal code mandatory if it is not consistently available for the target destinations.

### 6.2 Serviceability

Use configurable delivery zones/rules rather than hardcoding a list of Nigerian cities into application code.

A destination may be serviceable only when an active rule matches the supplied state/city/area/postal-code criteria. Define precedence where broad and specific rules overlap. An inactive zone or rule must not be offered.

If no active service rule matches:
- Explain that delivery is currently unavailable to the destination.
- Do not accept payment or create a confirmed fulfilment promise.
- Allow the customer to edit the address or contact support.
- Do not claim nationwide coverage merely because nationwide delivery is the business intention.

### 6.3 Address confidence and manual review

The business may need manual review for incomplete, remote or ambiguous addresses. The system should support an order/delivery exception or review state rather than inventing geocoding certainty. Geolocation/map pin capture is optional and not a launch assumption.

## 7. Delivery methods, fees and estimates

### 7.1 Delivery methods

The database supports configurable methods. Potential examples include standard and express delivery, but these are not approved service promises. Only methods actually offered by HoMart should be enabled.

Each method may be available only for certain zones, order values, product types or time windows. The customer must see the method's description and any relevant conditions before placing the order.

### 7.2 Delivery charge calculation

The delivery-rate model supports configurable fees by zone and method, with optional order-value bounds and effective dates. The final pricing policy remains open.

Before implementation, decide:
- Flat fee by zone, distance-based, weight/size-based or hybrid.
- Whether rates differ by delivery method.
- Whether order value qualifies for free delivery.
- Whether bulky/heavy products have surcharges.
- Whether multiple parcels or split fulfilment affect the fee.
- How rate changes are scheduled and approved.
- Whether a staff override is allowed and who can authorise it.

The server calculates the delivery charge. Store the final fee and rate/method context as an immutable order/delivery snapshot. Later rate changes must not alter an existing order's agreed charge.

### 7.3 Delivery estimates

Show estimates only when operational data supports them. Decide whether estimates are:
- A range of business days by zone/method.
- A manually maintained estimate.
- A carrier-provided estimate.

Avoid guaranteed dates unless HoMart can meet them. Preserve the estimate shown at order time where it is material to the customer's purchase decision.

### 7.4 Delivery partner

A delivery partner may be managed manually at first or integrated later. Do not assume a courier API exists. The system should permit a delivery reference, provider/partner name and tracking URL/reference where available, without making an external carrier integration mandatory for launch.

## 8. Order totals, tax and financial snapshots

The server calculates:
- Items subtotal.
- Item-level discounts.
- Order-level discounts, if approved.
- Delivery fee.
- Tax, only according to confirmed tax treatment and configuration.
- Other explicitly approved charges.
- Grand total.

Use decimal arithmetic and a single documented rounding policy. The same calculation rules must be used consistently in order creation, payment initiation, payment verification and customer order display.

The order must snapshot:
- Customer/purchaser contact details.
- Recipient and delivery address.
- Product name, variant name, SKU and relevant option descriptions.
- Quantity.
- Unit price.
- Item discount and tax amounts.
- Delivery method and delivery charge.
- Applied promotion identifiers/descriptions as appropriate.
- Currency and final totals.
- Any relevant policy/terms version accepted by the customer, if required.

Do not silently recalculate historical order totals after catalogue, tax or delivery-rate changes.

### Tax decision

Tax obligations, inclusive/exclusive display, product-specific treatment, invoice requirements and rounding require appropriate business/accounting/legal confirmation. Do not invent a tax rate or add a tax line until the applicable policy is confirmed. The model should support tax fields even if a launch configuration has no separately calculated tax.

## 9. Inventory reservation and order creation

### 9.1 Shared inventory

Online checkout and physical POS use the same inventory source. A unit cannot be sold twice because two customers checked out concurrently.

### 9.2 Reservation lifecycle

The database design supports active, consumed, released and expired reservations. The trigger and timing are still a business decision.

Options to evaluate:
- Reserve when the customer begins checkout.
- Reserve when the customer submits the order and starts payment.
- Reserve only after successful online payment.
- Use different reservation treatment for Pay on Delivery.

A recommended technical baseline for online payment is a short-lived reservation created atomically with a pending-payment order, followed by consumption on verified payment success and release on definitive failure, cancellation or expiry. However, reservation duration, payment-window handling and COD stock commitment must be approved before implementation. Do not treat this recommendation as an adopted business rule.

### 9.3 Atomic order placement

Order placement must be a server-controlled, idempotent operation. Within an appropriate database transaction:
1. Revalidate cart, prices, promotions, delivery method and serviceability.
2. Lock or conditionally update inventory rows for requested variants.
3. Verify sufficient available quantities.
4. Create order and immutable order-item/address/fee snapshots.
5. Create reservation records if the approved policy requires them.
6. Create the initial order-status history event.
7. Mark or convert the cart according to the approved cart lifecycle.
8. Commit all database changes together.

If any step fails, roll back the transaction. Do not leave an order with partial items, a reservation without an order, or an order whose stock allocation was not secured.

Payment-provider network calls should not be held open inside a long-running database transaction. Commit the pending order/reservation safely, then initiate the provider request with idempotency and explicit recovery handling.

### 9.4 Idempotency and duplicate submissions

- Use a unique checkout idempotency key scoped to the authenticated customer or secure guest session.
- Repeated submissions with the same key must return the same logical order/payment attempt outcome, not create duplicate orders.
- Protect against double-clicks, mobile retries, network timeouts and browser refreshes.
- Define key expiry and recovery behaviour.
- Log safe correlation IDs without exposing secrets.

## 10. Online payments

### 10.1 Provider selection

Paystack and Flutterwave were identified as candidates in Stage 2, but neither is selected by this plan. Evaluate provider support for the required Nigerian payment methods, settlement/reconciliation, refunds, webhook verification, fees, reliability, documentation, business onboarding and operational support before choosing.

Keep provider-specific code behind a payment adapter/service so HoMart's order workflow is not tightly coupled to one provider. Provider selection and credentials are a separate approval/configuration gate.

### 10.2 Payment initiation

- Server creates a payment attempt linked to the order.
- Amount and currency come from the authoritative order total.
- Use a unique merchant reference/idempotency key.
- Send only required customer/payment metadata to the provider.
- Persist provider reference and safe attempt metadata.
- Return the provider's hosted checkout URL or supported client handoff.
- Do not expose secret API keys to the browser.
- Do not store raw card number, CVV, PIN or other prohibited payment credentials.

### 10.3 Payment confirmation

A browser redirect is not proof of payment. The server must verify the provider event using the provider's documented signature/authentication mechanism and, where required, independently query the provider transaction status.

Webhook processing must:
- Verify authenticity before trusting payload data.
- Enforce unique provider event IDs or equivalent idempotency.
- Validate merchant reference, order, amount and currency.
- Reject mismatched or unexpected events.
- Record the event and processing result.
- Process state transitions atomically.
- Be safe under retries and out-of-order events.
- Avoid duplicate payment, stock consumption, order confirmation or customer notifications.
- Preserve enough safe evidence for reconciliation and dispute investigation.

Do not mark an order paid solely because the customer returned to a success URL or submitted a client-side success message.

### 10.4 Payment states and reconciliation

Keep payment status separate from order and fulfilment status. Candidate payment states include pending, successful, failed, reversed and partially_refunded/refunded (exact representation to align with the payment/refund model).

Support:
- Pending provider response.
- Successful payment.
- Definitive failure.
- Abandoned/expired checkout.
- Delayed webhook.
- Duplicate or out-of-order webhook.
- Provider says paid but local update failed.
- Local state says pending while provider says successful.
- Reversal/chargeback where supported.
- Refund pending, partial and complete.

A reconciliation process must compare HoMart payment records with provider transaction/settlement records. Frequency, responsibility and reporting format are operational decisions. Do not silently force a mismatch into success/failure without recording the discrepancy.

### 10.5 Payment retries

A failed or expired attempt may allow a new attempt if the order remains valid and stock is still secured under policy. Each attempt must be separately traceable. Do not create multiple successful captures for one order unless an explicitly supported split/extra-payment policy is approved. If a late success arrives after reservation release or order cancellation, route it to an exception/refund/reconciliation workflow; do not automatically fulfil without stock and policy checks.

## 11. Pay on Delivery (COD)

Pay on Delivery is an intended business capability in Stage 1, but eligibility and operational controls are unresolved.

Before implementation, decide:
- Eligible zones, order values and product categories.
- Whether COD is available to all customers or subject to account/order history.
- Whether phone confirmation or staff confirmation is required.
- Whether a deposit/prepayment is required for selected orders.
- Whether delivery fees are paid online or collected with the order.
- Cash handling and remittance/reconciliation process.
- Failed delivery, customer refusal and repeated failed-attempt policy.
- Whether COD orders require manual review.
- Whether the business may disable COD temporarily by zone or risk conditions.

Technical requirements:
- COD order payment status remains unpaid until collection is confirmed and recorded.
- Do not mark an order paid when it is merely placed or dispatched.
- Record amount due, amount collected, collection method, collector/driver or responsible staff, time and reconciliation status.
- Permit only authorised staff/system workflows to record collection.
- Prevent duplicate collection records.
- Handle partial collection only if explicitly allowed.
- A failed or refused COD delivery must trigger the approved cancellation/return-to-stock workflow.
- Do not treat a COD order as a successful online payment.

## 12. Order status and state transitions

Use separate state domains:

### 12.1 Order status

Candidate values:
- pending_payment
- placed/confirmed
- under_review (if manual review is enabled)
- processing
- ready_for_dispatch
- completed
- cancelled
- exception

The exact final enum and meanings must be agreed before schema/code implementation. Avoid ambiguous values such as “success” that conflate payment with order state.

### 12.2 Payment status

Managed by the payment domain and kept separate from order status. A paid order can still be processing or undelivered; an order may be accepted as COD while payment remains due.

### 12.3 Fulfilment/delivery status

Candidate values:
- pending
- preparing
- ready_for_dispatch
- dispatched
- in_transit
- delivered
- delivery_failed
- rescheduled
- returned_to_store
- cancelled

Not every transition is valid from every state. Define a transition map and authorised actors. Record every meaningful transition with previous state, new state, actor/system, timestamp and reason. Do not permit a browser to submit arbitrary next-state values.

### 12.4 Customer-visible status

Map internal workflow states to clear customer-facing messages. Avoid exposing internal staff notes, fraud signals, driver personal information or operational details not intended for the customer.

## 13. Order processing and fulfilment operations

Proposed staff workflow:
1. New order appears in the authorised order queue.
2. Staff review payment/COD state, customer details, serviceability and any flagged exceptions.
3. Staff pick products from the fulfilment location.
4. Staff verify variant, quantity and product condition.
5. Packing is recorded; substitutions are not permitted without explicit customer consent and an approved substitution policy.
6. Order is marked ready for dispatch.
7. Delivery assignment/partner and tracking reference are recorded if available.
8. Dispatch is recorded with actor and timestamp.
9. Delivery progress is updated.
10. Delivery completion is recorded with approved proof-of-delivery evidence.
11. COD collection is reconciled where applicable.
12. Exceptions are escalated and resolved through controlled workflows.

The system should support partial fulfilment only if the business explicitly approves it. If partial fulfilment is not supported at launch, an order with an unavailable line should be held for resolution rather than silently split.

### Proof of delivery

Possible evidence includes recipient confirmation, delivery timestamp, staff/driver confirmation, OTP or image/signature where lawful and operationally appropriate. The proof method and personal-data retention require a separate decision. Do not collect sensitive proof data without a defined purpose, access control and retention policy.

## 14. Delivery exceptions and failed attempts

Support structured exception reasons, such as:
- Recipient unavailable.
- Incorrect/incomplete address.
- Recipient refused delivery.
- Destination inaccessible.
- Delivery partner unable to complete.
- Item damaged before handoff.
- Customer requested reschedule.
- Other with controlled explanatory note.

For each exception, record actor, time, reason, notes and next action. The next action may be retry, reschedule, contact customer, return to store, cancel or manual review, according to approved policy.

Do not automatically cancel or refund an order solely because a delivery status update failed. Distinguish operational failure from payment failure.

## 15. Cancellation, refunds and returns boundary

### 15.1 Cancellation

Define who may cancel and at what stage:
- Customer request before processing.
- Staff cancellation before dispatch.
- Cancellation after dispatch.
- Cancellation after successful payment.
- COD cancellation/refusal.

Cancellation must coordinate order status, reservation release, payment/refund state and delivery status. A cancelled paid order may require a refund; a pending payment attempt may need to be closed or reconciled. Do not delete the order.

### 15.2 Refunds

Refunds reference the original successful payment and use the approved refund workflow. The payment provider may support full or partial refunds. A refund request, approval, provider submission and completion are distinct states.

- Cashier/ordinary staff must not approve their own privileged refund unless explicitly authorised by policy.
- Refund amount must not exceed refundable captured balance after previous refunds.
- Refund submission must be idempotent.
- Record requester, approver, reason, amount, provider reference and timestamps.
- A provider refund response must be verified/reconciled.
- A refund does not automatically restock an item.

### 15.3 Returns

Returns are a separate physical-item process. A return request does not itself mean the customer has returned the goods, the refund is due or inventory can be increased. Inspection and restocking follow the approved returns policy and Stage 3.2 data model.

Return windows, exclusions, exchange policy, item-condition criteria and refund timeline remain open business policy decisions.

## 16. Customer notifications

Potential event-driven notifications:
- Order placed/received.
- Payment pending or successful.
- Payment failed or action required.
- Order accepted/under review.
- Processing/packing.
- Ready for dispatch.
- Dispatched with tracking information.
- Delivery exception/reschedule.
- Delivered.
- Cancellation.
- Refund status update.

Channels may include email, SMS and in-app notification. Channel/provider selection, message templates, consent, cost controls and retry policy are not yet approved.

Requirements:
- Send notifications from server-side business events, not from untrusted client events.
- Do not send duplicate messages when webhooks retry.
- Do not include passwords, full payment credentials or unnecessary sensitive data.
- Use neutral wording that does not expose another person's order details.
- Record delivery attempts and provider outcomes.
- A notification failure must not reverse a valid order/payment state.
- Provide a way to correct contact details through an authenticated/verified process.

## 17. Security, privacy and fraud/abuse controls

- Enforce authentication and object-level ownership checks for customer order views.
- Guest order lookup must use secure, expiring verification.
- Staff order operations require explicit permissions and location scope.
- Price, fee, tax, payment state, COD collection and order state are server-authoritative.
- Protect checkout and payment endpoints with rate limits, CSRF/origin protections as appropriate, input validation and abuse monitoring.
- Verify provider webhooks and protect secrets in environment/secret management.
- Do not log full address/contact details, payment secrets, card data or authentication tokens unnecessarily.
- Avoid order references that are easily enumerable as the only access control.
- Apply least privilege to customer support and delivery staff; show only the customer information needed for their tasks.
- Maintain audit events for sensitive actions, manual overrides, cancellation, COD collection, refund approval and fulfilment status changes.
- Define retention and deletion/anonymisation policy for customer and delivery personal data with appropriate legal review.

Fraud controls such as velocity limits, manual review, COD restrictions or deposits may be introduced after the owner defines acceptable operational policy. Do not silently reject customers based on opaque, unreviewable criteria.

## 18. Operational monitoring and reconciliation

Monitor:
- Orders stuck pending payment.
- Payment attempts without final outcomes.
- Provider webhook failures or signature failures.
- Amount/currency/reference mismatches.
- Successful provider payments not reflected in HoMart.
- Reservations nearing expiry.
- Reservations not consumed or released.
- Orders awaiting processing beyond expected thresholds.
- Deliveries with no progress or repeated failed attempts.
- COD amounts due versus collected/remitted.
- Refunds pending beyond provider expectations.
- Notification delivery failures.

Provide staff with exception queues and safe retry/reconciliation actions. Manual repair must be permission-controlled, reasoned and audited. Do not allow a support user to directly edit payment status to “paid” as a workaround.

## 19. Testing and acceptance evidence

### Checkout and totals
- Server ignores tampered client price, discount, delivery fee, tax and grand total.
- Current price/promotion changes are shown before order placement.
- Invalid/inactive variants and insufficient stock block checkout.
- Decimal rounding is consistent across order, payment and display.
- Delivery fee and tax snapshots do not change after placement.

### Serviceability and delivery
- Active zone/rule permits a valid destination.
- Inactive/unmatched destination is rejected without payment capture.
- Overlapping rule precedence is deterministic.
- Delivery method eligibility is correctly applied.
- Delivery fee boundaries/effective dates are tested.
- Failed, rescheduled, delivered and returned-to-store transitions are authorised and audited.

### Inventory and order creation
- Concurrent checkout for the final unit cannot create two valid allocations.
- Order, items, snapshots, reservation and cart conversion commit atomically.
- Failed transaction leaves no partial order or reservation.
- Duplicate checkout request returns the same logical result.
- Reservation expiry/release/consumption follows approved policy and is idempotent.
- Late payment success after cancellation/release enters safe exception handling.

### Payments
- Webhook signature/authenticity is verified.
- Duplicate webhook does not duplicate payment or state transitions.
- Out-of-order events do not regress a terminal payment state incorrectly.
- Amount, currency, merchant reference and order are cross-checked.
- Browser redirect alone cannot mark an order paid.
- Provider timeout, failed request, delayed event and local persistence failure are recoverable.
- Partial/full refunds cannot exceed refundable balance.
- Reconciliation identifies mismatches.

### Pay on Delivery
- COD order remains unpaid until authorised collection record.
- Duplicate collection is rejected.
- Failed/refused delivery follows approved exception path.
- COD collected amount reconciles with amount due and any approved adjustments.

### Security and privacy
- Customers cannot view or alter another customer's order.
- Guessing order numbers does not expose guest order data.
- Staff permissions are enforced on APIs/server actions, not just UI.
- Payment secrets and sensitive personal data are not exposed in logs/client bundles.
- Manual state overrides require permission, reason and audit evidence.

### End-to-end quality
- Signed-in and (if approved) guest journeys work on mobile and desktop.
- Email/SMS failures do not corrupt order state.
- Order confirmation is shown only for the correct persisted state.
- Critical flows are tested under network interruption and retry.
- Typecheck, lint, unit, integration and end-to-end tests pass.

## 20. Implementation sequence

1. Finalise checkout policy decisions and state-transition diagrams.
2. Implement server-side cart validation and shared total-calculation service.
3. Implement customer/contact/address capture and secure ownership checks.
4. Implement configurable serviceability lookup and delivery method/rate calculation.
5. Implement idempotent order placement and atomic stock reservation according to approved policy.
6. Implement payment adapter interface and select/configure provider after owner approval.
7. Implement payment attempt initiation, verified webhook processing and reconciliation primitives.
8. Implement Pay on Delivery controls and collection records if COD is enabled at launch.
9. Implement staff order queue, processing and status-transition services.
10. Implement delivery assignment/reference, dispatch and delivery status history.
11. Implement cancellation, refund handoff and exception workflows.
12. Implement event-driven notifications.
13. Add operational monitoring, reconciliation queues and audit reporting.
14. Add comprehensive concurrency, security, integration and end-to-end tests.

The implementation sequence may be refined after provider and operational decisions. Approval of this plan does not itself authorise coding, provider onboarding or production payment activation.

## 21. Open business and implementation decisions

### Checkout and customer policy
1. Confirm guest checkout or require customer account.
2. Required checkout contact fields and whether email/phone verification is mandatory.
3. Whether recipient details can differ from purchaser details.
4. Maximum quantity per item/order and any product-specific limits.
5. Whether partial fulfilment is supported at launch.

### Delivery operations
6. Physical shop/dispatch origin and whether all orders dispatch from that location.
7. Initial serviceable states, cities and areas; nationwide intent is not proof of universal coverage.
8. Delivery-zone rule granularity and who maintains it.
9. Delivery methods offered at launch.
10. Delivery pricing model and free-delivery thresholds.
11. Delivery estimates and whether they are guaranteed or indicative.
12. Delivery partner/manual fulfilment model at launch.
13. Proof-of-delivery method and retention.
14. Failed-attempt, reschedule, refusal and return-to-store policy.
15. Click-and-collect launch decision.

### Payment and finance
16. Select payment provider after capability/fee/onboarding evaluation.
17. Confirm online methods (card, bank transfer and any others).
18. Confirm physical delivery/COD collection method.
19. COD eligibility, limits, confirmation, deposits and failed-delivery policy.
20. Tax treatment, invoice requirements and rounding.
21. Payment retry window and order expiry behaviour.
22. Refund authority, approval thresholds and expected processing timelines.
23. Reconciliation responsibility and cadence.

### Inventory and order lifecycle
24. Reservation trigger and duration for online payments.
25. Reservation treatment for COD.
26. Handling late payment success after stock reservation expiry.
27. Exact order/payment/fulfilment status transition map.
28. Cancellation rules at each order/delivery stage.
29. Whether stock is consumed at payment confirmation, picking, dispatch or another defined point; align movement semantics with the inventory model.

### Notifications and privacy
30. Notification channels and providers.
31. Which events require immediate customer notification.
32. Marketing versus transactional consent separation.
33. Personal-data retention and guest order access duration.
34. Customer support access boundaries and escalation process.

## 22. Acceptance criteria for Stage 3.6

Stage 3.6 planning can be marked complete when:
- Checkout sequence and trusted calculation boundaries are explicit.
- Guest/account checkout policy is decided.
- Serviceability and delivery charge/estimate rules are defined sufficiently for launch.
- Reservation lifecycle and concurrent order safety are resolved.
- Order, payment and fulfilment status models and transitions are clear.
- Payment provider and supported payment methods are selected or explicitly gated with an implementation-ready adapter contract.
- COD eligibility and collection/reconciliation policy are defined if COD is in launch scope.
- Cancellation, refund, failed delivery and exception handling are specified.
- Customer notification events and channels are defined sufficiently for launch.
- Security, privacy, reconciliation and operational monitoring are covered.
- Tests and acceptance evidence are defined.
- Launch scope is separated from future enhancements.
- The project owner explicitly approves this plan.

**Approval record:** Approved by the project owner on 29 November 2026. Version 1.0 is the approved Stage 3.6 planning baseline. This approval authorises progression to the next planning milestone; it does not authorise application coding, payment-provider onboarding or production payment activation.
