# HoMart — Requirements Specification

**Document:** HOMART-REQUIREMENTS-SPECIFICATION.md  
**Project:** HoMart  
**Version:** 1.0 — Approved requirements baseline  
**Status:** Approved by project owner  
**Approval date:** 28 November 2026

## 1. Purpose

This document records the business and system requirements discovered for HoMart. It is the baseline for the next project stages: UI/UX design, solution architecture, implementation planning, development, testing and deployment.

Requirements are deliberately separated from technical implementation choices. A proposed feature or recommendation is not considered an approved business rule until the owner confirms it.

## 2. Product and business overview

HoMart is planned as a single-business, multi-category retail operation serving customers in Nigeria through:

- An online storefront for browsing and placing orders.
- A physical shop where customers can walk in and purchase directly.
- Home delivery for online orders across Nigeria, subject to delivery serviceability.

HoMart is not initially a third-party or multi-vendor marketplace. The initial currency is Nigerian Naira (NGN / ₦).

The system must support both online commerce and physical retail operations, with appropriate shared business records and inventory controls.

## 3. Scope and established direction

### Established during discovery

- The business is a single retailer with multiple product departments.
- The target market is Nigeria.
- Nationwide delivery is intended.
- Customers can also visit the physical shop and buy in person.
- Home delivery is required.
- Online payments and Pay on Delivery are intended.
- The initial grocery catalogue is limited to packaged groceries; fresh produce, meat and fish are excluded.
- The product and business identity should be configurable to support future rebranding.

### Purchase and fulfilment channels

The system must account for:
1. Online orders for home delivery.
2. Walk-in purchases processed through the physical shop POS.

Online order collection at the shop (click and collect) has been discussed as a possible capability, but its launch requirement remains to be confirmed.

## 4. Product departments

The initial catalogue departments are:

1. **Groceries** — packaged foodstuff, beverages, snacks and cooking ingredients.
2. **Home & Living** — furniture, lighting and home décor.
3. **Kitchen & Dining** — cookware, utensils and kitchen accessories.
4. **Home Appliances** — fans, blenders, irons, microwaves and related appliances.
5. **Electronics & Gadgets** — smartphones, speakers, headphones, chargers, smartwatches and accessories.
6. **Personal Lifestyle** — watches, bags and personal accessories.
7. **Storage & Organisation** — shelves, organisers and storage boxes.
8. **Everyday Essentials** — cleaning supplies, toiletries and household essentials.

Categories and products should be manageable by authorised staff. The catalogue may be refined as the business assortment is confirmed.

## 5. Functional requirements

### FR-01 — Delivery coverage and fulfilment

- Support delivery destinations across Nigeria.
- Capture sufficient destination information for fulfilment, including state, city/town and detailed address.
- Support delivery availability checks and configurable delivery charges.
- Allow delivery charges and estimates to vary by destination and applicable fulfilment rules.
- Allow authorised staff to manage dispatch and delivery progress.
- Do not promise delivery to a location unless the business can service it.

### FR-02 — Inventory management

- Maintain product and variant stock quantities.
- Record stock receipts, sales, returns, damage, corrections and other adjustments.
- Maintain a traceable stock movement history.
- Identify low-stock and out-of-stock products.
- Prevent overselling across sales channels.

**Proposed design baseline, pending owner approval:** one shared inventory pool for online and physical sales, with controlled stock reservation for online checkout/orders. Reservation timing, expiry and release rules must be defined before implementation.

### FR-03 — Purchase channels

- Provide an online shopping channel.
- Provide a physical-shop sales channel through POS.
- Record the channel associated with each transaction.
- Support home delivery for eligible online orders.
- Treat click-and-collect as a pending launch-scope decision.

### FR-04 — Customer accounts and guest checkout

- Allow customers to browse without signing in.
- Provide customer registration, sign-in, sign-out and account recovery.
- Provide customer order history and relevant account details.
- Support saved delivery addresses where an account is used.

**Proposed baseline, pending owner approval:** allow guest checkout so account creation is not compulsory. Define how guest customers securely retrieve order information.

### FR-05 — Checkout and payments

- Provide a clear checkout flow with order summary, customer details, delivery details and payment selection.
- Support online payment through a selected payment provider.
- Support Pay on Delivery where the business permits it.
- Record physical-shop payment methods and transactions through POS.
- Verify online payments server-side before marking them paid.
- Keep order status separate from payment status.
- Record payment references, amounts, timestamps and reconciliation information.
- Handle failed, pending, successful, refunded and partially refunded payments appropriately.

Payment methods under consideration include card and bank transfer online, and cash, transfer or card at the physical shop. The final provider and exact methods remain to be selected.

### FR-06 — Order management

- Create a traceable order record for each accepted online purchase.
- Provide unique order references.
- Allow authorised staff to review and process orders.
- Record status changes and the staff member responsible.
- Maintain order history and status visibility for customers.
- Support cancellation and exception handling under defined rules.

Proposed order lifecycle values include Pending, Confirmed, Processing, Shipped, Delivered and Cancelled. Collection-related statuses will be included if click-and-collect is approved. Exact transitions and meanings must be finalised in the workflow design.

### FR-07 — Delivery operations

- Capture and validate delivery information.
- Calculate or assign delivery charges according to configurable rules.
- Support delivery status updates and tracking references where available.
- Record dispatch and delivery completion.
- Provide customers with delivery updates.
- Allow authorised staff to manage delivery exceptions and failed delivery attempts.

### FR-08 — Returns, refunds and exchanges

- Allow return requests to be recorded against an order or sale.
- Capture the reason, item, quantity and relevant details.
- Allow authorised staff to review and decide return requests.
- Record inspection outcomes and product condition.
- Support eligible refunds and exchanges.
- Record refund amount, payment reference and processing status.
- Do not automatically return inspected goods to sellable inventory.
- Maintain an audit trail for decisions and stock movements.

Return windows, excluded product types, item-condition rules and refund timelines require an approved store policy.

### FR-09 — Product and catalogue management

- Create, edit, publish, hide and retire products.
- Organise products into departments and subcategories.
- Store product names, descriptions, images, prices, SKUs and availability.
- Support multiple images per product.
- Support variants such as size, colour, model, capacity and storage where relevant.
- Manage variant-specific pricing and stock.
- Support product attributes appropriate to each category.
- Preserve transaction history when a product is discontinued.

### FR-10 — Promotions and discounts

- Support sale prices and scheduled promotions.
- Support percentage and fixed-amount discounts.
- Support coupon codes where enabled.
- Configure promotion start/end dates and eligibility rules.
- Manage featured products and promotional banners.
- Prevent unauthorised or conflicting discount application.
- Record discounts applied to transactions.

### FR-11 — Administration and staff access

Provide a secure administration area for business operations, including:
- Dashboard and operational summaries.
- Product and category management.
- Inventory and stock movements.
- Online orders and physical sales.
- Customer support and customer records.
- Payments, refunds and reconciliation records.
- Promotions and store configuration.
- Staff accounts, roles and permissions.
- Reports and audit records.

Proposed staff role examples:
- Owner
- Administrator
- Store Manager
- Inventory Manager
- Sales Staff
- Order Manager
- Customer Support
- Accountant

Roles are starting examples, not a final fixed permission matrix. Implement configurable role-based access control, with server-side permission enforcement. One person may hold multiple responsibilities. Staff access must be revocable without erasing historical records.

### FR-12 — Physical shop Point of Sale (POS)

- Search for products by name, SKU or category.
- Support barcode scanning where hardware is available.
- Build a sale cart and calculate totals.
- Apply only authorised discounts and price overrides.
- Record accepted payment methods and payment status.
- Generate a unique transaction reference and receipt.
- Associate each sale with the staff member who processed it.
- Deduct stock when a sale is completed.
- Support controlled voids, returns, refunds and corrections.
- Keep abandoned, cancelled and completed transactions distinguishable.
- Provide sales summaries and transaction history.

**Proposed initial operating mode:** online-connected POS using the central system. Offline POS is outside the initial scope unless separately approved.

### FR-13 — Reporting and business intelligence

Provide authorised reporting for:

- Sales by day, week, month, year, channel, product and category.
- Online sales compared with physical-shop sales.
- Revenue, discounts, refunds and payment reconciliation.
- Cost of goods sold and gross profit where reliable cost data is maintained.
- Inventory levels, low stock, out-of-stock items and stock movement.
- Fast- and slow-moving products.
- Orders by status and fulfilment performance.
- Customer and repeat-purchase activity where lawful and appropriate.

Reports should support date filters and export (CSV and/or Excel). Financial and sensitive reports must be permission-restricted. Reports must be calculated from reliable transaction records.

### FR-14 — Customer experience, notifications and support

- Provide clear, mobile-friendly shopping and checkout journeys.
- Display understandable prices, product information and availability.
- Provide customer support/contact information and a way to submit inquiries.
- Notify customers about relevant account, order, payment, dispatch, delivery, cancellation and refund events.
- Support email notifications.
- Design for possible SMS and WhatsApp integrations without requiring them for the first release.
- Provide clear error and recovery messages.
- Avoid exposing sensitive information in notifications.

Exact notification channels, templates and service providers remain to be selected.

### FR-15 — Search, filtering and product discovery

- Search products by relevant terms such as name, brand, SKU and category.
- Provide category-aware filters such as price, brand, availability and relevant product attributes.
- Provide sorting by relevance, price, newest and popularity/best-selling where data supports it.
- Support featured products, new arrivals, best sellers and related products.
- Ensure filters are relevant to the product category.

### FR-16 — Security, privacy and data protection

- Secure customer and staff authentication.
- Protect credentials and sessions.
- Enforce authorisation on the server for protected operations.
- Apply least-privilege access to customer, financial and staff information.
- Protect against common web application threats and abuse.
- Use secure payment-provider integrations; never store raw card numbers or CVV.
- Verify payment notifications using provider-supported server-side verification.
- Maintain audit records for sensitive administrative actions.
- Provide appropriate privacy notices and collect only necessary personal data.
- Define retention, access and deletion procedures consistent with applicable requirements.
- Maintain backup and recovery procedures.

### FR-17 — System quality and performance

- Responsive support for mobile, tablet and desktop.
- Good performance for storefront pages, search and product listings.
- Reliable handling of orders, payments and inventory updates.
- Protection against duplicate payment processing and duplicate stock deductions.
- Traceable transactions and recoverable failures.
- Maintainable, documented and testable code.
- Compatibility with modern browsers.
- Accessibility practices appropriate to the product.
- Search-engine-friendly public product and category pages.
- Automated tests for important business rules.
- Controlled database migrations and tested backup restoration.

Specific performance, availability, recovery-time and recovery-point targets should be set during architecture and deployment planning.

### FR-18 — Business configuration, rebranding and scalability

- Keep store identity configurable, including name, logo and brand colours.
- Keep contact details, business address, opening hours and policies configurable.
- Configure currency and regional settings.
- Configure delivery zones, charges and serviceability.
- Configure payment-provider settings securely.
- Manage departments, categories and operational settings without code changes where practical.
- Separate environment-specific settings for development, testing and production.
- Keep core commerce logic sufficiently separate from brand presentation to support future rebranding.
- Design with possible future expansion (such as branches, warehouses, loyalty features and richer analytics) in mind without building those features into the initial release unless approved.

## 6. Non-functional and operational principles

The following principles apply across the requirements:

1. **Consistency:** stock, orders, payments and POS transactions must agree across channels.
2. **Traceability:** important changes and transactions must have identifiable records.
3. **Least privilege:** staff access must be limited to what their work requires.
4. **Recoverability:** backups and documented restoration procedures are required.
5. **Configurability:** business rules that are expected to change should not be unnecessarily hardcoded.
6. **Data integrity:** important financial and inventory records must not be silently overwritten or deleted.
7. **Privacy:** customer and staff data must only be used and disclosed for legitimate, authorised purposes.

## 7. Decisions still requiring owner confirmation

The owner has approved this requirements baseline. The following details remain open and must be confirmed or explicitly deferred before the relevant feature is designed for implementation or released:

1. **Inventory model:** confirm shared stock across online and physical sales, including reservation rules.
2. **Customer checkout:** confirm whether guest checkout is required alongside customer accounts.
3. **Shop collection:** confirm whether online orders can be collected at the physical shop at launch.
4. **Delivery operations:** define delivery pricing, serviceability checks, delivery partners and estimated delivery communication.
5. **Payments:** select the provider (for example, Paystack or Flutterwave) and confirm exact payment methods.
6. **Pay on Delivery:** define eligible locations, order limits, confirmation process and failed-delivery handling.
7. **Returns policy:** define return windows, exclusions, product conditions and refund timelines.
8. **POS operations:** confirm accepted in-store payment methods, receipt requirements and whether barcode hardware will be used.
9. **Staff permissions:** approve the final roles and permission matrix.
10. **Customer communication:** select launch notification channels and support contact methods.
11. **Physical business details:** confirm shop address, opening hours and whether the initial operation has one shop or multiple locations.
12. **Financial reporting:** confirm how product cost, expenses, tax and profit figures will be captured.
13. **Legal and policy requirements:** confirm applicable business, consumer, privacy, tax and product-specific obligations before launch.

## 8. Initial out-of-scope items

Unless later approved, the initial release does not include:

- A multi-vendor marketplace.
- Fresh groceries, meat, fish or fresh produce.
- Offline POS operation.
- Multiple branches or warehouses as an active operational feature.
- A loyalty/rewards programme.
- Advanced business intelligence beyond the defined operational reports.
- Mandatory SMS or WhatsApp automation.
- Online shop collection as a confirmed launch feature.

These items may be revisited through controlled scope changes.

## 9. Stage 1 completion criteria

Stage 1 completion record:

- The owner reviewed and approved this requirements baseline on 28 November 2026.
- The 18 requirement groups and initial out-of-scope items are documented.
- Outstanding business decisions are explicitly recorded in Section 7 and remain open for resolution at the appropriate design and planning checkpoints.
- No open decision is to be silently treated as approved; material decisions must be confirmed before implementation or launch.

**Stage 1 status: COMPLETE — requirements baseline approved.**

## 10. Next stage

With the requirements baseline approved, proceed to **Stage 2 — UI/UX and Design Architecture**. Stage 2 should translate the approved requirements into user journeys, page maps, wireframes, design system decisions and an architecture proposal.

Do not begin full application implementation until the relevant Stage 2 design and architecture decisions are reviewed.

---

**Document control:** Update this specification when the owner approves, changes or defers a requirement. Record material scope changes rather than silently changing the baseline.
