# HoMart

**A multi-category online retail platform for Nigeria.**

HoMart is a single-business retail platform combining an online storefront with a physical-shop point-of-sale workflow. It is being developed as a professional portfolio application with a foundation intended to support future production use and rebranding.

> **Working tagline:** Home. Lifestyle. Gadgets. Everyday Essentials.

## Business model

- One retail business managing multiple product departments.
- One online storefront and one active physical shop in the initial launch baseline.
- Shared catalogue and inventory across online and POS sales.
- Home delivery for online orders; connected POS for walk-in sales.
- Nigerian Naira (₦ / NGN) as the initial operating currency.
- No third-party sellers or multi-vendor marketplace in the initial scope.

## Initial product departments

1. **Groceries** — packaged foodstuff, beverages, snacks and cooking ingredients. Fresh produce, meat and fish are excluded initially.
2. **Home & Living** — furniture, lighting and home décor.
3. **Kitchen & Dining** — cookware, utensils and kitchen accessories.
4. **Home Appliances** — fans, blenders, irons, microwaves and related appliances.
5. **Electronics & Gadgets** — smartphones, speakers, headphones, chargers, smartwatches and accessories.
6. **Personal Lifestyle** — watches, bags and personal accessories.
7. **Storage & Organisation** — shelves, organisers and storage boxes.
8. **Everyday Essentials** — cleaning supplies, toiletries and household essentials.

The final catalogue and availability remain subject to the business.

## Planned capabilities

### Customer experience
- Responsive homepage, department navigation and product discovery.
- Search, filtering, sorting and product detail pages.
- Shopping cart and checkout.
- Customer accounts and order history/tracking.
- Online payment and Pay on Delivery, subject to approved policies.
- Order communication and customer support information.

### Business operations
- Protected administration and staff permissions.
- Product, category, media, pricing and inventory management.
- Online order and delivery processing.
- Connected POS for in-store sales.
- Payment, return/refund and reconciliation workflows.
- Operational reporting and audit history.

Capabilities will be introduced in controlled phases. Features with unresolved business or operational policies will not be activated by assumption.

## Proposed technology direction

| Area | Direction |
|---|---|
| Application | Next.js |
| Language | TypeScript |
| Styling | Tailwind CSS |
| Database | PostgreSQL (Neon) |
| ORM | Prisma |
| Authentication | Better Auth |
| Payments | Paystack or Flutterwave — decision pending |
| Hosting | Vercel |
| Version control | Git and GitHub |

These choices are the approved planning direction where documented; provider and operational decisions remain open in the implementation decision register.

## Project documents

- `HOMART-REQUIREMENTS-SPECIFICATION.md` — approved requirements baseline.
- `HOMART-UI-UX-ARCHITECTURE-SPECIFICATION.md` — approved UI/UX and architecture baseline.
- `HOMART-IMPLEMENTATION-ROADMAP.md` — approved execution roadmap.
- `HOMART-IMPLEMENTATION-DECISION-REGISTER.md` — open, proposed and deferred implementation decisions.
- `docs/DEVELOPMENT-WORKFLOW.md` — branch, review, environment and verification workflow.

## Current status

- **Stage 1 — Requirements:** Complete and approved (28 November 2026).
- **Stage 2 — UI/UX and Technical Architecture:** Complete and approved (29 November 2026).
- **Stage 3 — Implementation Planning:** Complete; all planning milestones approved.
- **Phase 0 — Implementation readiness:** In progress. The GitHub repository has been inspected and a dedicated Phase 1 working branch has been created. Local clone/untracked-work verification and local environment validation remain outstanding.
- **Phase 1 — Project foundation:** Preparation started on the working branch; application runtime and CI checks have not yet been established or verified.
- **Application coding:** Not yet started.

The repository is not production-ready. No real payment collection, live customer traffic or live POS operation is authorised by approval of the roadmap.

## Scope boundaries

Initial launch planning assumes one business, one active physical shop, one online storefront, shared catalogue/inventory, packaged groceries and approved non-perishable departments, online delivery and connected POS.

The following are not assumed for initial launch: multi-vendor marketplace, active multi-branch operations, offline POS, fresh produce/meat/fish, loyalty/rewards, advanced BI, supplier portal, complex procurement/accounting suite or native mobile apps.

## Rebranding

Store identity, logo, colours, contact details, policies and domain should be configurable and kept separate from core commerce logic where practical.

## License

No license has been selected. All rights are reserved by the repository owner unless and until a license is added.
