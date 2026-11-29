# HoMart — UI/UX & Technical Architecture Specification

**Document:** HOMART-UI-UX-ARCHITECTURE-SPECIFICATION.md  
**Project:** HoMart  
**Version:** 1.0 — Approved design and architecture baseline  
**Status:** Approved by project owner  
**Stage:** Stage 2 — UI/UX & Design Architecture  
**Prepared:** 28 November 2026  
**Approval date:** 29 November 2026  
**Depends on:** HOMART-REQUIREMENTS-SPECIFICATION.md (Version 1.0, approved 28 November 2026)

---

## 1. Purpose and document status

This document consolidates the Stage 2 work into one reference for the HoMart customer storefront, administration area, physical-shop Point of Sale (POS), visual design system and proposed technical architecture.

It translates the approved Stage 1 requirements into a proposed experience and implementation blueprint. It does not replace the Stage 1 requirements baseline.

**Important status distinction:**

- Stage 1 requirements are approved by the project owner.
- Visual Direction C (Contemporary Retail) is the current working design direction. Directions A and B remain available for comparison.
- The storefront, administration, POS, visual tokens and technology stack in this document are consolidated working baselines. They are not represented as final owner approval unless explicitly stated.
- Open business decisions remain open. They must not be silently converted into approved policy or implementation assumptions.

The project owner approved this consolidated design and architecture baseline on 29 November 2026. Stage 2 is complete. No application coding is authorised by this document alone; proceed to Stage 3 implementation planning, where the build sequence, dependencies, acceptance criteria and verification evidence will be defined. Outstanding business decisions remain implementation or launch gates as identified in this document.

## 2. Product and operating context

HoMart is a single-business, multi-category retailer serving customers in Nigeria through two established purchase channels:

1. Online shopping through the customer storefront, with home delivery for serviceable destinations.
2. Walk-in purchases at the physical shop, processed through the POS.

The platform is not initially a multi-vendor marketplace. The initial currency is Nigerian Naira (NGN / ₦).

The online channel and physical shop should use shared product, pricing and inventory records where appropriate, while preserving the distinction between online orders and in-store sales.

The initial catalogue contains eight departments:

1. **Groceries** — packaged foodstuff, beverages, snacks and cooking ingredients; fresh produce, meat and fish are excluded initially.
2. **Home & Living** — furniture, lighting and home décor.
3. **Kitchen & Dining** — cookware, utensils and kitchen accessories.
4. **Home Appliances** — fans, blenders, irons, microwaves and related appliances.
5. **Electronics & Gadgets** — smartphones, speakers, headphones, chargers, smartwatches and accessories.
6. **Personal Lifestyle** — watches, bags and personal accessories.
7. **Storage & Organisation** — shelves, organisers and storage boxes.
8. **Everyday Essentials** — cleaning supplies, toiletries and household essentials.

Nationwide delivery is intended, but checkout must verify actual serviceability and must not promise a destination that the business cannot serve.

## 3. Experience architecture

HoMart is one integrated retail platform with three connected interfaces.

| Interface | Primary users | Main purpose |
| --- | --- | --- |
| Customer storefront | Online shoppers | Discover products, shop, place orders and follow purchases |
| Administration | Owner and authorised staff | Manage catalogue, inventory, orders, customers, payments, promotions, reports and configuration |
| POS | Cashiers and authorised shop staff | Process walk-in sales, take payment, issue receipts and manage permitted transaction operations |

All interfaces should use shared backend services and business records. They must not maintain separate product catalogues or independent stock figures.

### 3.1 Shared business records

The core shared records include products, product variants, prices, stock balances, stock movements, staff identities, customers, payments and audit events.

Online orders and physical POS sales remain separate transaction types because their fulfilment and operational workflows differ. Both must reference the correct product and inventory records.

## 4. Customer storefront structure

### 4.1 Global navigation and layout

The storefront uses a consistent header, department navigation, main content area and footer.

**Desktop header:**
- HoMart logo linking to the homepage.
- Prominent product search.
- Customer account/sign-in access.
- Shopping cart with item count where appropriate.

A department navigation row provides access to the eight product departments. Long department names must not cause a crowded or broken header; responsive overflow or a structured menu should be used when needed.

**Mobile header:**
- Compact HoMart logo.
- Search access.
- Cart access and item count.
- Menu control for departments, account links and supporting pages.

Mobile navigation must be designed for touch interaction rather than treating the desktop layout as a page that is merely reduced in size.

**Footer:**
- About HoMart.
- Contact and support information.
- Delivery information.
- Returns and refund information.
- Privacy policy.
- Terms and conditions.
- Other approved business information and useful links.

Business address, contact details, opening hours and policy text must come from configured, verified business information rather than invented placeholder claims presented as real facts.

### 4.2 Storefront page inventory

| Page or view | Main content and actions |
| --- | --- |
| Homepage | Main promotion or featured message, departments, featured products, valid offers, new arrivals, useful shopping information |
| All products | Product listing, sorting and relevant filters |
| Department page | Department title, optional description, subcategories and product listing |
| Subcategory page | Scoped product listing and relevant filters |
| Search results | Query, result count, products, filters, sorting and useful no-result guidance |
| Product details | Images, name, price, variants, availability, description, specifications, delivery information and add-to-cart |
| Cart | Selected items, variants, quantity controls, line subtotals, cart subtotal and checkout action |
| Checkout | Customer details, delivery destination, serviceability, delivery charge, payment choice and order review |
| Order confirmation | Order reference, item summary, totals, payment state and next steps |
| Order tracking/details | Order status, status history, delivery information and relevant support route |
| Sign-in | Customer authentication |
| Registration | Customer account creation |
| Account recovery | Password or account recovery |
| Account overview | Customer profile and order access |
| Profile | Personal information |
| Saved addresses | Add, update and select addresses where an account is used |
| My orders | Current and previous online orders |
| Returns/support request | Submit an order-related request and review its status |
| Contact/help | Support channels, contact information and frequently asked questions |
| About and policy pages | Approved business story and current policies |

### 4.3 Homepage composition

Recommended section order:

1. Optional announcement strip for current, accurate information.
2. Main hero banner for a genuine promotion or featured department.
3. Shop-by-department links.
4. Featured products selected by authorised staff.
5. Active special offers.
6. Popular or best-selling products only when reliable transaction data supports the claim.
7. New arrivals based on actual product publication dates.
8. Delivery, payment and physical-store information based on confirmed business settings.
9. Footer and policy links.

Promotional banners, featured products and offers should be managed from the administration area. The storefront must not display fictitious discounts, reviews, popularity claims, delivery promises or business achievements.

### 4.4 Department and search listing behaviour

Product listings should provide:
- Product image.
- Product name.
- Current selling price.
- Previous price only where a real valid discount applies.
- Relevant availability information.
- A promotion label only when supported by an active promotion.
- A suitable product-view action and, where appropriate, quick add-to-cart.

Sorting may include relevance, price (ascending/descending), newest and best-selling/popularity where reliable data exists.

Filters should be category-aware. Examples include brand and technical specifications for electronics, and material, dimensions or colour for furniture. Filters that do not apply to a department should not be shown.

Search should support relevant terms such as product name, brand, SKU and category. Empty results should explain that no matching products were found and provide a simple route back to browsing.

### 4.5 Product detail structure

A product detail view should include:
- Main product image and additional images.
- Product name and brand, where applicable.
- SKU or product reference where useful.
- Current selling price and valid promotional price information.
- Product availability.
- Required variant selection (such as size, colour, model, capacity or storage).
- Quantity selector.
- Add-to-cart action.
- Product description.
- Relevant specifications and attributes.
- Delivery information, including the need to verify destination serviceability.
- Related or complementary products where suitable.

A customer must select required variants before adding the item to the cart. Product information and variant-specific stock must be accurate enough to support a purchase decision.

### 4.6 Cart

The cart should display each item's image, name, selected variant, unit price, quantity, line subtotal and remove action. It should also show the cart subtotal and provide continue-shopping and checkout actions.

The cart is not a guarantee that stock or price will remain unchanged indefinitely. At checkout, the server must revalidate product status, selected variant, current price, quantity and availability. Any material change must be clearly presented before the customer submits the order.

Delivery charges are calculated after the delivery destination is known and serviceability has been checked.

### 4.7 Checkout

Recommended checkout sequence:

1. **Customer information:** name, phone number and email as required for fulfilment and communication.
2. **Delivery information:** state, city/town, detailed address and any additional location detail needed by the delivery operation.
3. **Serviceability and delivery:** verify the destination, present applicable delivery charges and communicate an estimate only when supported by business rules or provider information.
4. **Payment selection:** present only methods available and eligible for the order.
5. **Order review:** show items, quantities, prices, discounts, delivery charge, payment choice and final total.
6. **Place order:** submit the order safely and display confirmation.

Guest checkout is a proposed design baseline but remains an owner-confirmation item from Stage 1. The design should avoid making registration a technical dependency for checkout, while the final guest-order retrieval and account-linking policy must be decided before implementation.

Online payment and Pay on Delivery are intended capabilities. A customer must not be offered Pay on Delivery for an order or destination unless the business rules allow it.

### 4.8 Order confirmation and tracking

After an order is accepted, the customer should receive a unique order reference and see:
- Purchased products and quantities.
- Price and total summary.
- Customer and delivery details.
- Payment method and payment status.
- Fulfilment status.
- Expected delivery information when available.
- A route to contact support about the order.

A proposed fulfilment progression is:

**Order Placed → Confirmed → Processing → Ready for Dispatch → Dispatched → Delivered**

Cancellation, failed delivery, return and other exception states must be represented separately. Exact statuses, transition rules and who may trigger each transition must be defined in workflow implementation planning.

Order status and payment status are separate concepts. For example, an order may be processing while payment is pending, or a delivered order may later have a refund record.

### 4.9 Customer account and support

The account area should provide sign-in, registration, recovery, profile management, saved addresses, order history and order details. Support and return requests should be linked to the relevant order or sale where possible.

The interface must not expose another customer's order or personal data. Guest order access, if enabled, must use a secure verification mechanism rather than guessable order numbers alone.

## 5. Administration experience

### 5.1 Main navigation

The proposed administration navigation is:

1. Dashboard
2. Products
3. Categories
4. Inventory
5. Orders
6. Physical Sales
7. Customers
8. Payments & Refunds
9. Promotions
10. Reports
11. Staff & Permissions
12. Store Settings

The interface should show only sections the signed-in staff member is authorised to access. Hiding a menu item is a usability measure, not a security boundary; every protected page and operation must also enforce access on the server.

### 5.2 Dashboard

The dashboard should provide operationally useful information, filtered by the staff member's permission level.

Recommended summary cards:
- Total sales for the selected period.
- Online sales.
- Physical-shop sales.
- Order count.
- Pending orders.
- Low-stock products.
- Inventory value where cost data is reliable and the viewer is authorised.
- Refund activity.

Recommended dashboard panels:
- Sales trend with date filters.
- Recent orders requiring attention.
- Low-stock alerts.
- Recent physical POS sales.
- Operational exceptions such as failed payments, pending refunds and failed deliveries.

Do not show financial metrics to staff members who lack permission to view them. Label sales, revenue, refunds and profit clearly; they are not interchangeable.

### 5.3 Product and category management

Product list columns should include image, name, SKU, department/category, selling price, availability, stock summary and publication status.

Product creation and editing should support:
- Basic details: name, description and SKU.
- Classification: department, category and brand.
- Pricing: selling price, cost price and optional promotional price.
- Images: primary image and additional images.
- Variants and variant-specific attributes.
- Category-relevant specifications.
- Inventory tracking and low-stock threshold.
- Storefront publication status.

The system should validate required fields and prevent duplicate product identifiers within the applicable scope. Cost price and other commercially sensitive fields must be permission-restricted.

### 5.4 Inventory management

Inventory tools should provide stock balances, low-stock and out-of-stock views, stock receipt, adjustment, movement history and reason codes.

Each stock movement should identify:
- Product and variant.
- Location.
- Quantity change.
- Movement type and reason.
- Related order, POS sale, receipt or adjustment reference where applicable.
- Staff actor and timestamp.

For the initial operating model, HoMart starts with one physical shop location. The data model should be designed so location-aware inventory can be expanded later, but multiple active branches or warehouses are not an initial launch feature.

A shared inventory model is the working baseline for online and physical sales. The detailed reservation timing, expiry and release rules for online orders remain unresolved and must be specified before implementation.

### 5.5 Online order management

The order list should support search and filters and display order reference, customer, date, item summary, amount, payment status and fulfilment status.

Order details should show the full commercial and fulfilment record, including item and price snapshots, delivery destination, payment references, status history and relevant staff actions.

Only authorised users may perform order actions. Status changes must be validated against permitted transitions and recorded with actor, timestamp and any required reason.

### 5.6 Physical sales records

Management views should provide transaction history, receipt references, items, quantities, totals, payment method, cashier, time, discounts, void/reversal status and return/refund information.

Physical POS sales must remain distinguishable from online orders in reports and operational views.

### 5.7 Customer management

Authorised staff may search for customers and view only the information needed for their work. Depending on permissions, this may include customer contact details, order history and support requests.

Customer records and order history must not be exposed to staff merely because they can access another administration function.

### 5.8 Payments and refunds

Payment views should show successful, pending and failed payments, Pay on Delivery orders, provider references, refund requests and completed refunds.

Payment records must be reconciled against verified provider or in-store payment evidence. Order status must not be used as a substitute for payment status.

Cashiers cannot independently approve refunds. Refunds require an authorised manager or finance staff member. Refund approval thresholds may be configured later; no arbitrary fixed amount is established in this baseline. All refund decisions and processing events must be auditable.

### 5.9 Promotions and storefront content

Authorised staff should be able to create and manage:
- Percentage and fixed-amount discounts.
- Eligible products or categories.
- Promotion start and end times.
- Campaign activation/deactivation.
- Homepage banners.
- Featured product selections.

The implementation must prevent invalid or conflicting discount application, preserve the discount applied to each historical transaction and avoid presenting inactive or expired campaigns as current.

### 5.10 Reports

Initial operational reports should include:
- Sales over selected periods.
- Sales by channel.
- Sales by product and category.
- Discounts and refunds.
- Payment method and reconciliation status.
- Inventory balances and movement.
- Low-stock and out-of-stock products.
- Fast- and slow-moving products where the sales history supports the measure.
- Orders by status and fulfilment performance.
- Staff activity for authorised management users.

Date filters and CSV/Excel export are required directions from Stage 1. Cost of goods sold and gross profit should only be shown when product cost data and the required accounting rules are sufficiently reliable. Tax, expenses and formal accounting treatment remain outside the decisions established by this document.

### 5.11 Store settings

Business configuration should support, where practical:
- Business name and logo.
- Brand colours and approved visual assets.
- Verified contact details.
- Physical shop address and opening hours.
- Currency and regional settings.
- Delivery serviceability and pricing configuration.
- Payment integration settings.
- Notification settings.
- Storefront content preferences.

Secrets and provider credentials must never be exposed as ordinary readable settings in the client interface. Store identity and presentation should remain separate from core commerce rules so future rebranding does not require rewriting business logic.

## 6. Staff access and administration policy

### 6.1 Working staff role set

The current working role set is:

| Role | Main responsibility |
| --- | --- |
| Super Admin | Highest-level system and business administration |
| Store Manager | General shop operations and supervision |
| Inventory Manager | Product and inventory operations |
| Order Manager | Online order processing and fulfilment |
| Cashier | Physical shop POS transactions |
| Customer Support | Customer enquiries and order-related support |
| Marketing Manager | Promotions, banners and storefront content |
| Finance Staff | Payment records, refund workflows and authorised financial reports |

These are role templates, not a rigid one-person-per-role model. A staff member may hold multiple roles where the business authorises it. Permissions should be configurable and checked server-side.

### 6.2 Account creation and role changes

- Super Admin may create staff accounts and assign permitted roles.
- Store Managers may create accounts only for operational roles delegated to them.
- Store Managers cannot create or promote another Super Admin.
- Staff cannot grant themselves permissions or elevate their own role.
- High-impact role changes require elevated permission and an audit record.
- Staff accounts should be deactivated when access is no longer required; historical transactions and staff activity must remain intact.
- Staff must use individual accounts. Shared cashier or administrator logins are not permitted.

### 6.3 Separation of duties

- Cashiers may process permitted sales but cannot independently approve refunds.
- Refunds require an authorised manager or Finance Staff member.
- Inventory permissions do not automatically grant refund approval.
- Customer Support does not automatically receive access to confidential financial reports.
- Marketing permissions do not automatically include inventory adjustment.
- Financial and customer data access must follow least-privilege rules.

The detailed role-permission matrix is a required implementation artefact and must be checked against these rules before staff access is released.

## 7. Physical-shop POS experience

### 7.1 POS access and session

The POS is a dedicated, task-focused interface, not simply the full administration dashboard. Staff sign in using individual accounts and are associated with the configured shop location.

Cashiers should start a session before processing sales and close it at the end of their shift. Session records should include cashier, opening time, opening cash balance where cash handling is used, transactions, expected cash, actual cash counted, discrepancy and closing time.

### 7.2 Main POS layout

The main screen should have two primary working areas:

**Product selection area**
- Product search.
- SKU/product-code lookup.
- Barcode scanner input where compatible hardware is available.
- Department/category shortcuts.
- Product results and availability.

**Sale cart area**
- Selected products and variants.
- Quantity controls.
- Unit price and line subtotal.
- Permitted discount controls.
- Total amount.
- Checkout action.

The layout should work on desktop POS terminals and suitable tablets. Barcode scanning is supported as a capability, but exact hardware selection remains pending.

### 7.3 Product selection and sale cart

The POS should retrieve current product, price and stock information from shared records. Cashiers can add products, change quantities, remove items and review totals before payment.

A product unavailable for sale must be blocked by the normal sale flow. Price overrides and restricted discounts require permission, reason where appropriate and an audit entry.

### 7.4 Payment and completion

Proposed in-store payment methods include:
- Cash.
- Card through an appropriately supported terminal/provider workflow.
- Bank transfer after verification.
- Other methods only when configured and approved by the business.

For cash, the POS records the amount received and calculates change. A transfer must not be marked paid merely because a customer presents an unverified claim or screenshot; payment requires the prescribed verification. Card completion must rely on a confirmed terminal/provider outcome.

The POS must preserve an unpaid or failed transaction state when payment is not confirmed. Duplicate submissions and repeated payment callbacks must not create duplicate completed sales or stock deductions.

The final in-store payment method list and exact terminal integration remain to be confirmed.

### 7.5 Receipts

A completed sale should produce a unique transaction reference and receipt. The receipt should contain:
- Configured business name and logo.
- Shop address and contact details where available.
- Receipt number.
- Transaction date and time.
- Cashier identification.
- Product names, quantities and unit prices.
- Discounts.
- Total paid.
- Payment method and appropriate reference.

Support both thermal printing and a printable digital receipt. A digital copy may be sent when customer contact information is available and the customer requests it. Receipt layout and printer model remain to be selected.

### 7.6 Returns, voids and refunds

The POS should allow authorised staff to find the original sale, select the returned item and quantity, record a reason, submit for approval where required, record the inspection outcome and process the approved refund or exchange.

Returned products must not automatically become sellable stock. Inventory status is updated only after inspection and an authorised disposition such as resalable, damaged or otherwise unsuitable.

Completed transactions must not be silently edited or deleted. Corrections should use controlled void, reversal, refund or adjustment workflows that preserve history.

### 7.7 POS reporting

Cashier and manager reporting should include daily sales, sales by cashier, payment method totals, transaction history, discounts, returns/refunds, cash reconciliation and cashier-session summaries. Access is permission-restricted.

### 7.8 Connectivity

The initial POS operating mode is online-connected. Offline POS is outside the initial release because it introduces additional complexity around stock conflicts, payment verification and transaction reconciliation. Internet availability at the physical shop is therefore an operational dependency for launch.

## 8. Cross-channel customer and operational journeys

### 8.1 Online purchase journey

**Visit Store → Discover/Search → View Product → Select Variant → Add to Cart → Checkout → Verify Delivery → Select Payment → Review → Place Order → Confirmation → Processing → Dispatch → Delivery**

The system must revalidate price, availability, variant and delivery serviceability at the appropriate server-side checkpoints.

### 8.2 Walk-in purchase journey

**Enter Shop → Browse/Request Assistance → Select Product → Cashier Finds/Scans Items → Review Cart → Pay → Confirm Payment → Complete Sale → Issue Receipt**

A completed POS sale updates the shared inventory records and is recorded against the cashier and physical sales channel.

### 8.3 Exception journeys

| Situation | Required experience/system response |
| --- | --- |
| Product becomes unavailable | Explain unavailability and prevent an invalid purchase |
| Price changes before order submission | Show the updated price and require customer acceptance |
| Destination cannot be served | Explain before order placement; do not promise delivery |
| Online payment fails | Preserve a safe retry path and prevent duplicate orders/charges |
| Payment remains pending | Display pending status and do not mark as paid prematurely |
| Pay on Delivery is ineligible | Explain and show remaining available methods |
| Order cancellation requested | Apply status-dependent cancellation rules and record the outcome |
| Delivery attempt fails | Record the exception and provide an authorised next step |
| POS barcode is not recognised | Allow manual name or SKU search |
| Scanner disconnects | Allow manual product lookup |
| POS printer fails | Preserve the completed transaction and allow receipt reprint |
| Cash discrepancy occurs | Record the difference for management review |
| Returned item is damaged | Record inspection outcome and prevent automatic restocking |

## 9. Visual identity and design system

### 9.1 Active visual direction

**Direction C — Contemporary Retail** is the active working direction.

The intended character is modern, organised, approachable and professional, combining the accessibility of a broad retail store with a polished e-commerce experience.

Alternative directions remain available:
- **A — Modern Superstore:** brighter, promotion-led and product-dense.
- **B — Premium Department Store:** more restrained, spacious and refined.
- **C — Contemporary Retail:** balanced hierarchy, useful whitespace, strong product presentation and approachable retail styling.

Selecting C for current work does not permanently remove A or B. The owner may request a comparison at any point before final brand approval.

### 9.2 Proposed colour tokens

| Token | Proposed value | Use |
| --- | --- | --- |
| Brand Navy | **#142B45** | Primary brand colour, headings and navigation |
| Brand Teal | **#087F8C** | Primary actions and interactive accents |
| Surface | **#FFFFFF** | Cards and primary surfaces |
| Page Background | **#F4F6F8** | Neutral page background |
| Text Primary | **#202B36** | Main text |
| Text Secondary | **#687582** | Supporting text |
| Success | **#23845B** | Successful states |
| Warning | **#D99521** | Pending and attention states |
| Error | **#C84646** | Errors and destructive actions |

These are proposed design tokens, not final brand approval. Contrast must be checked in actual component states before the palette is locked.

### 9.3 Typography

Inter is the proposed primary typeface for navigation, headings, product information, forms, tables and dashboards.

Suggested desktop scale:
- Page heading: 30–36 px, bold.
- Section heading: 22–26 px, semibold.
- Product name: 15–18 px, semibold.
- Product price: 18–22 px, bold.
- Body text: 14–16 px, regular.
- Supporting text: 12–14 px, regular.
- Button text: 14–16 px, semibold.

The type scale must be responsive and readable on mobile. Final font loading and fallback choices are implementation details.

### 9.4 Component principles

**Buttons**
- Primary: teal surface with white text.
- Secondary: neutral surface with navy border/text.
- Text action: teal text.
- Destructive: red treatment.
- Disabled: muted neutral treatment.

Buttons need consistent sizing, visible focus states, touch-friendly hit areas and loading feedback. Important destructive or financial actions require appropriate confirmation and authorisation.

**Product cards**
- Consistent image ratio and contained/cropped image treatment appropriate to the product.
- Product name and clear selling price.
- Previous price only for a genuine discount.
- Availability or promotion label only when useful and accurate.
- Clear add-to-cart or view action.
- Restrained borders/shadows and limited decorative badges.

**Forms**
- Labels above fields.
- Clear required-field indication.
- Consistent input sizing.
- Inline validation and understandable error messages.
- Visible focus states.
- Appropriate input types and autocomplete for customer details.

**Tables and status**
- Readable headings and aligned values.
- Search, sorting and useful filters for large lists.
- Consistent status labels with text as well as colour.
- Responsive handling on narrower screens.

**Icons and imagery**
- Use one consistent outline icon family.
- Prefer authentic product imagery supplied or authorised by the business.
- Do not use stock imagery to misrepresent HoMart's real premises, staff or customers.
- Promotional imagery must correspond to actual products and approved offers.

### 9.5 Layout and responsiveness

Proposed spacing scale: 4, 8, 12, 16, 24, 32, 48 and 64 px.

Layouts should use consistent page margins, content widths, card padding and section spacing. Rounded corners and shadows should be used moderately.

Responsive behaviour:
- Desktop: full navigation, spacious product grid and appropriate multi-column layouts.
- Tablet: condensed navigation and fewer product columns.
- Mobile: compact header, accessible search, touch-friendly controls, two-column product grid where readable, and simplified checkout/forms.

Exact breakpoints and maximum widths should be selected during component design and validated in browser testing; they are not fixed by this document.

### 9.6 Separate interface needs

The customer storefront should emphasise product discovery, clarity and conversion.

The admin dashboard should reuse the brand system but prioritise information hierarchy, tables, operational status and safe actions.

The POS should use large, readable controls, prominent search, an always-clear cart and total, a simple checkout/payment flow and minimal distractions.

### 9.7 Accessibility

Design and implementation should include:
- Adequate text and interface contrast.
- Keyboard navigation.
- Visible focus indicators.
- Semantic headings and controls.
- Labels for form inputs.
- Meaningful alternative text for informative images.
- Error messages that identify the problem and recovery step.
- Status information not conveyed by colour alone.
- Touch-friendly controls and responsive text.

## 10. Proposed technical architecture

### 10.1 Architecture style

Recommended initial architecture: a **modular monolith**.

One application serves the storefront, admin and POS, with clearly separated domain modules and permission boundaries. This keeps deployment and data consistency manageable for the initial business while allowing internal modules to be extracted later if scale or operational needs justify it.

Microservices are not recommended for the initial release.

### 10.2 Proposed technology stack

| Layer | Current recommendation | Status |
| --- | --- | --- |
| Web application | Next.js | Proposed |
| Language | TypeScript | Proposed |
| UI styling | Tailwind CSS | Proposed |
| Relational database | PostgreSQL | Proposed |
| Managed database | Neon | Proposed |
| Database access and migrations | Prisma | Proposed |
| Authentication | Better Auth | Proposed |
| Payment integration | Paystack or Flutterwave | Provider decision pending |
| Product/media storage | Cloud object storage | Provider decision pending |
| Hosting/deployment | Vercel | Proposed |
| Version control | Git and GitHub | Project working approach |
| Testing | Unit, integration and end-to-end testing | Required approach; tool selection pending |

Technology selection must be validated against current compatibility, operational costs, security requirements and the final application design before implementation.

### 10.3 Application modules

The codebase should be organised around business capabilities, with clear boundaries such as:

- Identity and access control.
- Product catalogue and categories.
- Pricing and promotions.
- Inventory and stock movements.
- Cart and checkout.
- Orders and fulfilment.
- Payments and refunds.
- Customer profiles and addresses.
- POS sales and cashier sessions.
- Delivery operations.
- Notifications.
- Reporting.
- Audit logging.
- Business configuration.

The UI should call validated server-side application services. Business rules such as price validation, inventory changes, permissions, payment verification and order transitions must not depend on client-side checks.

### 10.4 Conceptual data domains

The following is a domain blueprint, not a final Prisma schema.

| Domain | Principal records |
| --- | --- |
| Identity | Users, staff profiles, roles, permissions, role assignments, sessions |
| Catalogue | Products, categories, brands, variants, product attributes, media |
| Pricing | Price records, promotion rules, applied discounts |
| Inventory | Locations, stock balances, stock movements, stock reservations |
| Customers | Customer profiles, addresses, contact preferences |
| Shopping | Carts and cart items |
| Orders | Orders, order items, fulfilment records, status history |
| Payments | Payment attempts, confirmed transactions, refunds and reconciliation records |
| POS | Sales, sale items, cashier sessions, receipts |
| Delivery | Service areas, delivery charges/rules, dispatch and delivery events |
| Content | Homepage banners and featured-content selections |
| Operations | Audit events, notifications and business settings |

Important modelling principles:
- Order and sale items should preserve historical name, SKU, selected variant, unit price, discount and quantity snapshots.
- Historical transactions must not change when a current product name or price changes.
- Order status and payment status must be separate.
- Stock changes must be traceable through movements, not unexplained overwrites.
- A location-aware inventory model may be prepared for future expansion, while one shop is the only active initial location.
- Sensitive credentials and payment-provider secrets must be stored securely, never in ordinary client-readable settings.

### 10.5 Inventory and concurrency

The online store and POS use shared stock records for the initial operating model.

Inventory-changing operations must be atomic and protected against concurrent overselling. The system must define when stock is reserved for an online checkout/order, when reservations expire, and when stock is released after failure or cancellation.

A completed physical sale deducts stock through the same inventory domain. Returns only affect sellable stock after inspection and authorised disposition.

The exact reservation lifecycle remains an implementation gate and must be reconciled with payment and Pay on Delivery workflows.

### 10.6 Payments and transaction integrity

Payment integration should be isolated behind a provider-aware service boundary so a provider change does not require rewriting order logic.

Required principles:
- Create and track payment attempts with unique references.
- Verify online payments server-side using the provider's supported verification mechanisms.
- Validate payment notification authenticity and safely handle retries.
- Make payment processing idempotent so duplicate callbacks do not duplicate payment records, orders or stock changes.
- Store provider references and transaction status, not raw card numbers or CVV.
- Separate order fulfilment state from payment state.
- Record refunds as traceable transactions linked to the original payment/sale.
- Reconcile in-store cash, card and transfer evidence according to approved operating procedures.

### 10.7 Authentication and authorisation

Authentication handles identity and sessions. Authorisation is enforced separately through server-side role/permission checks.

Required controls:
- Separate customer access from staff/admin access.
- Apply least privilege.
- Validate permissions on every protected server operation.
- Do not trust role, price, discount, payment status or stock values submitted by the browser.
- Protect sensitive account and administrative actions.
- Record staff actor and timestamp for high-impact operations.
- Deactivate staff access without deleting historical business records.

The final role-permission matrix and any additional authentication safeguards must be completed before staff functionality is released.

### 10.8 Media and notifications

Product images and promotional assets should be stored in an appropriate object/media storage service, with database records for metadata and associations. Uploads must validate file type, size and access policy.

Email is the baseline notification channel from Stage 1. SMS and WhatsApp are possible later integrations, not launch commitments. Notification templates and provider selection remain to be finalised.

### 10.9 Reporting

Operational reports should be based on transactionally reliable source records. Derived summaries may be introduced where needed for performance, but the underlying order, sale, payment and stock records remain the source of truth.

Exports must apply the same permissions as the report view and must not expose customer or financial information to unauthorised staff.

## 11. Security, privacy and audit

Security is a cross-cutting requirement, not a later polish task.

The implementation should include:
- Secure password/session handling through the selected authentication configuration.
- Server-side authorisation.
- Input validation and safe output handling.
- Protection against common web vulnerabilities.
- Rate limiting or abuse controls for sensitive endpoints.
- Secure environment-variable and secret management.
- Provider-supported payment verification.
- No storage of raw card numbers or CVV.
- Audit events for staff-role changes, price overrides, inventory adjustments, refunds, order transitions and other sensitive actions.
- Least-privilege access to customer, staff and financial data.
- Privacy notices and data collection limited to legitimate operational needs.
- Defined retention, access and deletion procedures consistent with applicable requirements.
- Database backup, restore and incident-recovery procedures.

Applicable Nigerian legal, consumer, privacy, tax and product-specific obligations must be checked before production launch; this document does not constitute legal advice or a legal compliance certification.

## 12. Quality attributes and testing

### 12.1 Quality objectives

The system should be:
- Mobile-first and responsive.
- Reliable during checkout and POS transactions.
- Consistent across online and physical channels.
- Maintainable and documented.
- Testable at unit, integration and end-to-end levels.
- Accessible and usable with modern browsers.
- Search-engine-friendly on public product and category pages.
- Recoverable through tested backup and restore procedures.

Specific performance, uptime, recovery-time and recovery-point targets must be set during deployment planning.

### 12.2 Required testing areas

Before launch, testing should cover:
- Customer registration, sign-in and account recovery.
- Product browsing, search, filtering and variants.
- Cart price and stock revalidation.
- Guest checkout if approved.
- Delivery serviceability and charge calculations.
- Payment success, failure, pending state and duplicate callbacks.
- Order creation, cancellation and status transitions.
- Inventory concurrency and reservation/release behaviour.
- POS sales, payment recording and stock deductions.
- Cashier sessions and reconciliation.
- Receipt generation and reprinting.
- Returns, inspection, refunds and stock disposition.
- Staff roles and server-side permission enforcement.
- Reports, exports and data access controls.
- Mobile, tablet and desktop layouts.
- Accessibility, security and error recovery.
- Database migrations and backup restoration.

Critical business rules should have automated regression tests.

## 13. Deployment and environments

Use distinct environments:

| Environment | Purpose |
| --- | --- |
| Development | Local or isolated work during implementation |
| Staging | Integrated testing and release verification |
| Production | Live HoMart business operations |

Development and staging must not accidentally use production customer, payment or inventory data. Production secrets and payment credentials must be isolated from non-production environments.

Database changes should use controlled migrations. Releases should be tested in staging before promotion to production. Backups must have a documented and periodically tested restoration process.

## 14. Initial release boundaries

Unless separately approved, the initial release is designed around:
- One business operating the store.
- One active physical shop location.
- Online storefront and home delivery to serviceable destinations.
- Walk-in purchases through an online-connected POS.
- Shared product and inventory records.
- Customer accounts, with guest checkout still requiring confirmation.
- Online payment and Pay on Delivery, subject to final provider and eligibility decisions.
- The eight initial product departments.
- The defined operational administration and reporting capabilities.

Not included as confirmed initial-release functionality:
- Third-party/multi-vendor marketplace.
- Fresh groceries, meat, fish or fresh produce.
- Offline POS.
- Active multiple branches or warehouses.
- Loyalty/rewards programme.
- Advanced business intelligence beyond operational reporting.
- Mandatory SMS or WhatsApp automation.
- Online click-and-collect.

## 15. Decisions and implementation gates still open

The following list carries forward unresolved Stage 1 matters and adds design/technology details that must be settled before the relevant feature is implemented.

| Decision | Current position | Required checkpoint |
| --- | --- | --- |
| Shared inventory and reservation lifecycle | Shared inventory is the working baseline; timing, expiry and release rules are open | Before inventory/checkout implementation |
| Guest checkout | Proposed, not yet owner-confirmed | Before checkout implementation |
| Online click-and-collect | Not confirmed for launch | Before fulfilment scope is frozen |
| Delivery pricing, serviceability, partners and estimates | Nationwide intent; operating rules not yet defined | Before checkout/delivery release |
| Payment provider | Paystack or Flutterwave under consideration | Before payment integration |
| Exact online payment methods | Not finalised | Before payment integration |
| Pay on Delivery eligibility and failed-delivery rules | Not defined | Before order/payment release |
| In-store payment methods and card terminal workflow | Cash, card and verified transfer proposed | Before POS payment implementation |
| Returns policy | Windows, exclusions and timelines not defined | Before returns/refunds release |
| Physical shop address and opening hours | Not supplied/confirmed | Before public launch |
| Active location count | One shop is the working initial model | Before inventory/POS implementation |
| Barcode scanner and receipt printer hardware | Capability designed; hardware not selected | Before POS hardware testing |
| Detailed staff permission matrix | Role set and key separation rules established; matrix required | Before staff/admin release |
| Refund approval thresholds | Manager/Finance approval required; thresholds configurable later | Before refund release |
| Notification providers and templates | Email baseline; provider and templates pending | Before notification release |
| Product cost, expenses, tax and profit reporting rules | Cost-based gross profit only if reliable cost records exist; full accounting rules open | Before financial report release |
| Brand colour and typography final approval | Direction C active; tokens and Inter are proposed | Before design system is locked |
| Payment, media and email service providers | Not selected | Before integrations |
| Performance and recovery targets | To define | Before production readiness |
| Applicable legal and policy obligations | To verify with appropriate professional/business advice | Before production launch |

Do not block all design work on every open item. Resolve each item at its stated checkpoint, and do not implement or launch a feature whose essential policy remains undefined.

## 16. Stage 2 completion and handoff record

The project owner reviewed and approved this consolidated design and architecture baseline on **29 November 2026**. The baseline is sufficient to begin Stage 3 implementation planning. The following design areas are documented:

1. Storefront navigation, page inventory and primary customer journeys.
2. Admin navigation, operational workflows and staff role/permission matrix.
3. POS workflow, transaction lifecycle and cashier controls.
4. Visual direction and design tokens, including any requested comparison of Directions A, B and C.
5. Application architecture and technology choices.
6. Conceptual data domains and critical inventory/payment integrity rules.
7. Security, testing, deployment and operational requirements.
8. Open decisions and their implementation checkpoints.

Before Stage 3 starts, convert the accepted architecture into a sequenced implementation plan with dependency order, acceptance criteria and test evidence.

**Stage 2 status: COMPLETE — consolidated UI/UX and technical architecture baseline approved by the project owner on 29 November 2026.**

---

## 17. Change control

When the owner approves or changes a material design or architecture decision:
- Update this document or the appropriate linked specification.
- Preserve the distinction between approved decisions, working recommendations and unresolved questions.
- Record material scope changes rather than silently changing the baseline.
- Re-check affected requirements, workflows, data model, security rules and tests.

The approved Stage 1 requirements document remains the authority for business requirements. This Stage 2 document is the design and architecture reference derived from it.
