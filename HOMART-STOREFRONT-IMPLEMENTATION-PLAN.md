# HoMart — Storefront Implementation Plan

**Document:** HOMART-STOREFRONT-IMPLEMENTATION-PLAN.md  
**Version:** 1.0  
**Status:** Approved by project owner  
**Stage:** Stage 3 — Implementation Planning  
**Milestone:** 3.5 — Storefront Planning  
**Prepared:** 29 November 2026  
**Approved:** 29 November 2026  
**Approval:** Explicit project-owner approval received.  
**Depends on:** Approved Stage 1 Requirements Specification, Stage 2 UI/UX & Technical Architecture Specification, Stage 3.2 Database Design Specification, Stage 3.3 Authentication & Security Plan and Stage 3.4 Core Commerce Engine Plan.

---

## 1. Purpose and status

This document defines the planned customer-facing HoMart storefront: navigation, page structure, product discovery, product details, cart, customer account touchpoints, responsive behaviour, accessibility, performance, and the service contracts it will use.

This is a planning specification, not implementation. It does not create pages, components, code, database migrations, payment integrations or production configuration. This document is the approved Stage 3.5 planning baseline.

The storefront is one of three connected HoMart interfaces: customer storefront, administration and POS. It must use the shared catalogue, pricing, inventory and later order services. It must not become an independent source of product, price or stock truth.

## 2. Product and experience objectives

The storefront should:
1. Help customers quickly understand what HoMart sells and find products.
2. Make browsing across the approved departments intuitive on mobile and desktop.
3. Present trustworthy product information, images, pricing and availability.
4. Make adding, reviewing and editing a cart straightforward.
5. Communicate delivery and payment information clearly before customers commit.
6. Support customer accounts and order history according to approved policies.
7. Provide accessible, fast, responsive and reliable shopping journeys.
8. Preserve customer trust through transparent policies, support information and secure interactions.

The experience should feel like a contemporary Nigerian retail store, not a marketplace with unrelated third-party sellers. HoMart is the seller and controls the catalogue, pricing, fulfilment and customer relationship.

## 3. Visual direction and design principles

Stage 2 selected **Direction C — Contemporary Retail** as the working visual direction. This remains the baseline for this plan; the previously considered A (Modern Superstore) and B (Premium Department Store) remain available for comparison if the owner requests a review.

Design principles:
- Contemporary, approachable and polished.
- Clear hierarchy, readable typography and useful whitespace.
- Product imagery and product information take priority over decoration.
- Promotions are visible but do not overwhelm navigation or product discovery.
- Consistent buttons, form fields, cards, badges, spacing and feedback states.
- Mobile-first layout, with deliberate desktop enhancements.
- Use approved HoMart brand assets and tokens from Stage 2; do not invent a new logo or brand identity.
- Avoid unsupported claims, fabricated product reviews, fake stock urgency, invented prices or placeholder business facts presented as real.

The Stage 2 palette and typography are the starting point. Exact design tokens and component variants may be refined during visual design, but changes should be recorded rather than silently diverging.

## 4. Information architecture and global navigation

### 4.1 Main navigation

Proposed desktop header:
- HoMart logo linking to home.
- Department/shop navigation.
- Search field.
- Account/sign-in entry.
- Cart icon with item count.
- Optional customer support/contact shortcut if it fits the approved design.

Proposed mobile header:
- Compact logo.
- Search access.
- Cart access.
- Menu control for departments and supporting pages.
- Account access within the menu or a compact header control.

Do not overload the header with every department or utility link. Keep the cart and search easy to reach.

### 4.2 Approved initial departments

The initial catalogue navigation should support these departments:
1. Groceries — packaged groceries only at initial scope; no fresh produce, meat or fish.
2. Home & Living.
3. Kitchen & Dining.
4. Home Appliances.
5. Electronics & Gadgets.
6. Personal Lifestyle.
7. Storage & Organisation.
8. Everyday Essentials.

The navigation hierarchy should be data-driven from active categories rather than hardcoded into page components. A department may contain subcategories. Empty or inactive categories should not appear as purchasable navigation destinations.

### 4.3 Footer

Proposed footer groups:
- Shop departments.
- Customer service: contact, help/FAQs, delivery information, returns/refunds.
- About HoMart.
- Legal/policy pages: privacy, terms and relevant store policies.
- Business contact details and social links only when supplied and verified by the owner.
- Payment/delivery information only when the actual supported methods and policies are confirmed.

Do not publish invented address, telephone number, opening hours, social profiles, payment logos or delivery promises.

## 5. Page inventory

| Page / route concept | Purpose | Access |
|---|---|---|
| Home | Brand introduction, department discovery and selected merchandising | Public |
| Shop / all products | Browse active catalogue | Public |
| Department/category | Browse products within category hierarchy | Public |
| Search results | Display matching products and filters | Public |
| Product details | Product information, variants, price and availability | Public |
| Cart | Review and update intended purchase | Guest/customer subject to cart policy |
| Checkout | Collect fulfilment and payment details | Stage 3.6; not fully specified here |
| Order confirmation | Confirm accepted order and next steps | Order owner/verified guest context |
| Order tracking/details | View order state and fulfilment information | Authenticated owner or approved secure guest lookup |
| Sign-in | Customer authentication | Public entry |
| Registration | Customer account creation | Public |
| Password recovery | Recover customer access | Public |
| Account overview | Customer profile and account links | Authenticated customer |
| Profile | Manage permitted personal details | Authenticated customer |
| Addresses | Manage delivery addresses | Authenticated customer |
| Order history | Review own previous orders | Authenticated customer |
| Help / FAQ | Explain store processes and support | Public |
| Contact | Provide verified contact options | Public |
| About | Explain the business using owner-approved content | Public |
| Policy pages | Publish approved terms, privacy and store policies | Public |

Route naming should be finalised with the Next.js route structure during foundation planning. The table describes destinations, not a mandatory URL syntax.

## 6. Homepage plan

The homepage should answer three questions quickly: what HoMart sells, where to find it, and how to begin shopping.

Proposed sections:
1. Header and primary navigation.
2. Hero/featured campaign area with owner-managed content.
3. Department/category shortcuts.
4. Selected products or merchandising collections.
5. Promotional area when valid active promotions exist.
6. Trust/service information using only confirmed delivery, payment and support policies.
7. Optional recently viewed or personalised content only if the feature is approved and privacy-safe.
8. Footer.

Homepage content should be manageable through admin content/merchandising capabilities planned elsewhere. The storefront must gracefully omit sections with no active content rather than show empty placeholders.

Do not hardcode product promotions or banner content into the application when it should be managed by staff.

## 7. Product discovery and listing

### 7.1 Listing cards

A product card may show:
- Primary product image.
- Product name.
- Current selling price and currency.
- Approved promotional price/discount where applicable.
- Variant choice indicator where relevant.
- Availability message that does not reveal more stock detail than approved.
- Clear action to open details or add to cart when variant selection is unambiguous.

Do not show supplier cost, internal SKU unless deliberately approved for customer display, staff notes or internal inventory records.

### 7.2 Filters and sorting

Candidate filters:
- Department/category.
- Brand.
- Price range.
- Availability.
- Relevant product attributes (e.g. capacity, size, colour) where data quality supports them.

Candidate sorting:
- Relevance (especially for search).
- Newest.
- Price low to high.
- Price high to low.
- Popularity/best-selling only when a reliable, approved metric exists.

Do not expose filters that have no meaningful data. Filter options should be generated from the active catalogue and be usable on mobile.

### 7.3 Pagination

Use server-driven pagination or an equivalent bounded loading strategy. Avoid fetching the entire catalogue at once. Preserve filter/sort state when customers navigate between listing and product detail where practical.

### 7.4 Empty and error states

Provide helpful states for:
- No products in a category.
- No search matches.
- No products match selected filters.
- Catalogue temporarily unavailable.
- Product no longer available.
- Network interruption.

Offer a route back to categories or a way to adjust search; do not show a blank page.

## 8. Search

Search should initially use PostgreSQL-backed catalogue search as established in Stage 3.2, with server-side query handling.

Requirements:
- Search product names and relevant descriptions.
- Include brand and approved searchable attributes when practical.
- Normalise whitespace and handle case-insensitive matching.
- Provide suggestions/autocomplete only if response time and quality are acceptable.
- Escape and validate query input.
- Apply pagination and safe result limits.
- Do not expose unpublished products, internal notes or inactive variants.
- Record aggregate search analytics only in a privacy-conscious manner.
- Evaluate typo tolerance/trigram search after observing real search queries.

Search relevance tuning and a dedicated search platform are not launch prerequisites unless measured catalogue size/performance makes PostgreSQL inadequate.

## 9. Product detail page

A product detail page should present:
- Product name and image gallery.
- Brand where applicable.
- Current price and valid promotion details.
- Variant selector for size, colour, capacity, model or pack size.
- Availability message for the selected variant and fulfilment context.
- Product description and specifications.
- Relevant delivery/returns information, using approved policy content.
- Quantity selector with sensible bounds.
- Add-to-cart action.
- Related products only where relationships are real and configured.

Variant selection must determine the actual SKU, price and availability. Do not add a parent product to cart when the customer has not selected a required variant.

Product images must have useful alt text. Gallery controls must work with keyboard and assistive technology. Product specifications should be structured consistently and not fabricated where data is missing.

## 10. Cart experience

The cart should support:
- Add a selected variant.
- Change quantity.
- Remove an item.
- Review product/variant identity and current displayed price.
- Show subtotal and any clearly defined discount.
- Continue shopping.
- Proceed to checkout when the cart is valid.

Cart rules:
- Cart prices are indicative until server-side checkout validation.
- Revalidate product, variant, price, promotion and stock when cart is read/updated and again at checkout.
- Never trust client-submitted price, discount, subtotal or grand total.
- If price changes, explain the change before checkout confirmation.
- If quantity is unavailable, explain the issue and request a valid quantity; do not silently substitute another variant.
- If an item becomes inactive or unavailable, retain enough context to explain why it cannot be purchased and provide a removal action.
- Use safe, bounded quantity values and validate on the server.
- Cart operations should be resilient to duplicate requests and concurrent tabs.

Guest cart storage and cart merge behaviour should use the Stage 3.2 cart model, but the final guest checkout policy remains an open business decision. Supporting a guest cart does not itself mean guest checkout has been approved.

## 11. Customer account touchpoints

The storefront integrates with the approved Stage 3.3 authentication/security plan.

Customer capabilities planned:
- Register and sign in.
- Verify email according to final policy.
- Recover password.
- Sign out.
- View and edit permitted profile details.
- Manage delivery addresses.
- View own order history and order details.

Security requirements:
- Customer can access only their own profile, addresses and orders.
- Every ownership check occurs on the server.
- Never accept customer_id from the browser as proof of ownership.
- Do not expose another customer's information through guessed IDs or order numbers.
- Account pages require valid customer identity and appropriate session state.
- Staff functions are never exposed through customer account routes.

Whether customers must create accounts or can complete guest checkout remains unresolved and will be decided in Stage 3.6. The storefront must be designed so either approved checkout option can be supported without rebuilding the cart.

## 12. Checkout boundary and handoff to Stage 3.6

Checkout appears in the page inventory, but its business workflow belongs to Stage 3.6.

This milestone establishes storefront expectations only:
- The cart proceeds to checkout through a server-controlled flow.
- Checkout revalidates cart items, selling prices, promotions and inventory.
- Delivery options and serviceability are shown only after the delivery policy and customer address rules are defined.
- Payment methods are shown only when the selected provider and methods are configured and available.
- The final amount is calculated server-side.
- The customer reviews the final order summary before placing the order.
- Confirmation is shown only after the server has recorded the authoritative order result.
- Payment success is never inferred solely from a browser redirect.

Guest checkout, Pay on Delivery eligibility, delivery fee calculation, payment provider, payment retry and reservation lifecycle remain Stage 3.6 decisions.

## 13. Delivery, payment and policy information

The storefront should make verified policies easy to find before checkout:
- Delivery coverage and estimated delivery information.
- Delivery charges and any conditions.
- Accepted payment methods.
- Pay on Delivery terms, if offered.
- Returns/refunds policy.
- Customer support contact and response expectations.

These details must be managed from approved store content/settings where appropriate. Do not promise nationwide delivery to every address until serviceability is confirmed. Do not publish fixed delivery fees or timelines until the operating policy is approved.

## 14. Responsive behaviour and accessibility

Mobile-first requirements:
- Navigation and search are usable on narrow screens.
- Product cards remain readable and touch targets are appropriately sized.
- Product images scale without distortion.
- Cart totals and checkout actions remain visible and understandable.
- Forms use mobile-friendly input types and clear labels.
- No essential action requires hover.

Accessibility baseline:
- Semantic page landmarks and heading order.
- Keyboard access to navigation, filters, dialogs and galleries.
- Visible focus indicators.
- Form labels, instructions and field-level errors.
- Sufficient text/background contrast.
- Meaningful alt text for informative images; decorative images are appropriately hidden from assistive technology.
- Status changes such as cart updates are announced accessibly.
- Avoid colour as the only way to communicate status.
- Respect reduced-motion preferences.

Target WCAG 2.2 AA as the design and test goal, subject to practical evaluation and remediation.

## 15. Performance, SEO and reliability

- Render catalogue and product content in a search-engine-friendly manner.
- Use appropriate page titles, descriptions, canonical URLs and structured product data only where accurate.
- Generate sitemap and robots directives from published content.
- Do not index cart, account, checkout or private order pages.
- Optimise images and use responsive formats/sizes.
- Lazy-load below-the-fold media while prioritising key above-the-fold content.
- Avoid unnecessary client-side JavaScript; prefer server rendering for catalogue content where suitable.
- Cache public catalogue content carefully with invalidation on product, price and publication changes.
- Do not rely on cached stock or price as the final authority for checkout.
- Provide useful error handling and monitor failed storefront requests and critical shopping journeys.

Performance targets should be defined with measurable Core Web Vitals and representative mobile-network testing during QA; exact numeric budgets can be set once hosting and asset strategy are finalised.

## 16. Privacy and analytics

- Collect only information required for shopping, fulfilment, support and legal/business purposes.
- Do not put personal data, addresses, session tokens or payment details into analytics events.
- Use aggregate events for page views, searches, product views, add-to-cart and checkout funnel measurement where lawful and configured.
- Consent and cookie behaviour must follow the applicable privacy policy and legal review.
- Do not add third-party tracking scripts without an explicit decision and privacy assessment.

## 17. Error handling and customer communication

Use plain-language messages for:
- Invalid form fields.
- Sign-in or verification problems.
- Product becoming unavailable.
- Price changing before checkout.
- Cart quantity exceeding available stock.
- Delivery address outside a serviceable zone.
- Payment pending, failed or requiring retry.
- Network or temporary service errors.

Do not expose database errors, stack traces, provider secrets or internal fraud/security signals. Preserve safe cart state during recoverable failures. Avoid claiming an order is confirmed when the order/payment state is still pending.

## 18. Testing and acceptance evidence

### Navigation and content
- All navigation destinations work and inactive categories are excluded.
- Department hierarchy is correct and usable on mobile.
- Footer links point to owner-approved content.
- No invented contact, address, hours, policy or payment information appears.

### Catalogue and search
- Only published, eligible products are discoverable.
- Search, filters, sorting and pagination return correct bounded results.
- Product cards show correct current server-provided price.
- Product detail variant selection updates SKU, price and availability correctly.
- Missing images/specifications do not break layout.

### Cart
- Add, update, remove and persistence behaviour work.
- Invalid quantities are rejected.
- Price and stock are revalidated server-side.
- Client tampering cannot change totals.
- Unavailable/archived variants are handled clearly.
- Guest and authenticated cart behaviour follows the approved policy.

### Account and privacy
- Customer account pages require authentication.
- Customers cannot access another customer's data.
- Customer sessions follow Stage 3.3 controls.
- No personal data is exposed in URLs, analytics or client errors unnecessarily.

### Accessibility and responsive
- Keyboard-only navigation works.
- Forms and error messages are accessible.
- Screen-reader announcements cover important cart/status changes.
- Layout works across representative mobile, tablet and desktop sizes.
- Contrast, focus and reduced-motion behaviour are tested.

### SEO, performance and reliability
- Public catalogue pages have appropriate metadata and indexability.
- Private pages are not indexed.
- Images are optimised.
- Core Web Vitals are measured on representative devices/networks.
- Critical shopping flows are tested under temporary API/network failures.

## 19. Implementation sequence

1. Establish shared storefront layout, header, footer and design tokens from Stage 2.
2. Implement dynamic department/category navigation.
3. Implement homepage content sections using published content and merchandising data.
4. Implement product listing and category pages with server pagination.
5. Implement catalogue search and filters.
6. Implement product detail and variant selection.
7. Implement cart read/write and server-side validation.
8. Integrate customer sign-in, registration and account pages under Stage 3.3 controls.
9. Add help, contact and policy content pages using verified content.
10. Prepare checkout handoff contracts for Stage 3.6 without implementing unresolved payment/delivery rules.
11. Add responsive, accessibility, SEO, performance and end-to-end tests.
12. Validate storefront integration with the shared catalogue, pricing and inventory services.

Each implementation step requires reviewed code and tests. Approval of this planning document alone does not authorise coding.

## 20. Open decisions and later gates

1. Final route/URL conventions and canonical URL policy.
2. Exact homepage merchandising sections and banner placement.
3. Whether product reviews/ratings are included; not assumed for launch.
4. Which product attributes are customer-visible and filterable by department.
5. Public stock wording versus exact quantity display.
6. Product recommendation/related-product rules.
7. Whether recently viewed or personalised content is included.
8. Guest checkout decision (Stage 3.6).
9. Customer account requirements and verification policy (aligned with Stage 3.3).
10. Delivery zones, fees, methods and estimates (Stage 3.6).
11. Payment provider/methods and Pay on Delivery policy (Stage 3.6).
12. Returns/refunds policy content and workflow.
13. Customer support channels and published contact information.
14. Analytics/consent tooling and privacy requirements.
15. Final image storage/CDN and media processing provider.
16. Exact SEO and performance budgets.
17. Whether click-and-collect is introduced; not assumed for launch.

## 21. Acceptance criteria for Stage 3.5

Stage 3.5 planning can be marked complete when:
- Storefront information architecture and page inventory are agreed.
- The approved visual direction and design principles are consistently applied.
- Department navigation and catalogue discovery are defined.
- Product listing, search and product detail behaviours are explicit.
- Cart behaviour and server-side trust boundaries are clear.
- Customer account integration follows Stage 3.3.
- Checkout responsibilities are correctly handed to Stage 3.6.
- Delivery, payment and policy content is not invented ahead of business decisions.
- Accessibility, responsive, SEO, performance and testing expectations are documented.
- Launch scope is separated from future enhancements.
- The owner explicitly approves this plan.

**Approval record:** Approved by the project owner on 29 November 2026. Version 1.0 is the approved Stage 3.5 storefront planning baseline. This approval authorises progression to the next planning milestone; it does not authorise application coding.
