# HoMart

**A multi-category online retail store for Nigeria.**

HoMart is a single-business e-commerce platform concept designed to bring home, lifestyle, electronics, groceries, and everyday essentials together in one convenient online shopping experience.

The project is being developed as a professional portfolio application, with an architecture and codebase intended to support future production use and potential rebranding.

> **Working tagline:** Home. Lifestyle. Gadgets. Everyday Essentials.

## Project Overview

HoMart is planned as a responsive online store where customers can discover products, search and browse departments, manage a shopping cart, place orders, choose an available payment method, and follow their purchases.

The initial market is Nigeria, with prices displayed in **Nigerian Naira (₦ / NGN)**.

### Business Model

- Single-business online retailer.
- Multiple product departments managed by one business.
- Home delivery as the initial fulfilment method.
- Online payments and Pay on Delivery.
- No third-party seller or multi-vendor marketplace functionality in the initial scope.

## Product Departments

The initial catalogue is organised into these departments:

1. **Groceries** — packaged foodstuff, beverages, snacks, and cooking ingredients. Fresh produce, meat, and fish are outside the initial scope.
2. **Home & Living** — furniture, lighting, and home décor.
3. **Kitchen & Dining** — cookware, utensils, and kitchen accessories.
4. **Home Appliances** — fans, blenders, irons, microwaves, and related appliances.
5. **Electronics & Gadgets** — smartphones, speakers, headphones, chargers, smartwatches, and accessories.
6. **Personal Lifestyle** — watches, bags, and personal accessories.
7. **Storage & Organisation** — shelves, organisers, and storage boxes.
8. **Everyday Essentials** — cleaning supplies, toiletries, and household essentials.

Product availability and the final catalogue will be determined by the business.

## Planned Customer Features

- Responsive homepage and department navigation.
- Product catalogue with product images, descriptions, prices, and availability.
- Product search, filtering, and sorting.
- Product detail pages.
- Shopping cart and checkout.
- Customer registration and sign-in.
- Customer order history and order status tracking.
- Online payment and Pay on Delivery options.
- Order confirmation and customer support information.
- Promotional offers and featured products.

## Planned Administration Features

- Secure administration area and dashboard.
- Product and department management.
- Product image uploads.
- Inventory and stock management.
- Order processing and status updates.
- Customer management.
- Payment-status management and applicable refund workflows.
- Promotions and homepage banner management.
- Sales summaries and reports.
- Staff accounts and role-based permissions.

Administrative capabilities will be introduced in stages and protected by server-side authorization.

## Proposed Technology

The technical choices below are the current direction and may be refined during the architecture stage.

| Area | Proposed technology |
| --- | --- |
| Application framework | Next.js |
| Language | TypeScript |
| Database | PostgreSQL |
| Database access | Prisma |
| Authentication | Better Auth |
| Payments | Paystack or Flutterwave (decision pending) |
| Hosting and deployment | Vercel |
| Image storage | Cloud-based image/object storage |
| Version control | Git and GitHub |

## Development Roadmap

The project will be developed in planned stages:

1. **Discovery and requirements** — confirm business rules, user journeys, features, and scope.
2. **UI/UX and architecture** — establish the visual system, page structure, application architecture, and data model.
3. **Storefront development** — build the responsive customer-facing shopping experience.
4. **Backend and database** — implement product, customer, cart, inventory, and order services.
5. **Checkout and payments** — integrate the selected payment provider and Pay on Delivery workflow.
6. **Administration and security** — build management tools, staff permissions, and protected operations.
7. **Testing and deployment** — validate functionality, security, performance, and production deployment readiness.

## Rebranding and Configuration

HoMart is being structured with future rebranding in mind. Business identity and presentation details should be configurable and kept separate from core commerce logic wherever practical. These may include:

- Store name and logo.
- Brand colours and visual identity.
- Contact and support details.
- Store policies and business information.
- Domain and deployment configuration.

This approach is intended to make future customisation easier without requiring a rewrite of the core application.

## Current Project Status

**Stage 1 — Requirements: COMPLETE and approved (28 November 2026).**  
**Stage 2 — UI/UX & Technical Architecture: COMPLETE and approved (29 November 2026).**  
**Next: Stage 3 — Implementation Planning.**

The approved requirements baseline and consolidated UI/UX and architecture specification are documented in the repository. Application coding has not started. Stage 3 will establish the implementation sequence, dependencies, acceptance criteria and verification plan before development begins.

## Scope Notes

- The initial product catalogue is multi-category but managed by one business.
- Initial fulfilment is home delivery; store pickup is not currently included.
- Fresh groceries are not included in the initial grocery scope.
- Payment-provider selection and final production payment configuration are pending.
- This repository does not yet represent a production-ready online store.

## License

A license has not yet been selected. Until one is added, all rights are reserved by the repository owner.


## Project status

- Stage 1 — Requirements Specification: **Complete and approved** (28 November 2026).
- Stage 2 — UI/UX and Technical Architecture: **Complete and approved** (29 November 2026).
- Stage 3.2 — Database Design: **Complete and approved**, Version 1.0 (29 November 2026).
- Stage 3.3 — Authentication & Security Planning: **Complete and approved**, Version 1.0 (29 November 2026).
- Stage 3.4 — Core Commerce Engine Planning: **Complete and approved**, Version 1.0 (29 November 2026).
- Stage 3.5 — Storefront Planning: **Next milestone**.
- Application coding has **not** started.
- Application coding has **not** started.

- Stage 3.6 — Checkout, Orders, Payments & Delivery Planning: **Complete and approved**, Version 1.0 (29 November 2026).
- Stage 3.7 — Administration & POS Planning: **Next milestone**.

- Stage 3.8 — Testing, Deployment & Launch Planning: **Complete and approved**, Version 1.0 (29 November 2026).

**Stage 3 — Implementation Planning: COMPLETE.** All planning milestones are approved. Application coding has not started.

- Consolidated implementation roadmap: **Approved**, Version 1.0 (29 November 2026) (`HOMART-IMPLEMENTATION-ROADMAP.md`).


**Implementation:** Roadmap approved. Phase 0 — implementation readiness: **In progress**. Decision register published. Application coding has not yet started.

- Implementation decision register: **Active** (`HOMART-IMPLEMENTATION-DECISION-REGISTER.md`).
