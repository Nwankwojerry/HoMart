-- Synthetic HoMart fixture catalogue. Idempotent; only use on test/dev DBs.
BEGIN;

INSERT INTO brands (id, name, slug, description, is_active, created_at, updated_at)
VALUES ('10000000-0000-4000-8000-000000000001','HoMart Demo Brand','homart-synthetic-brand','Synthetic development-only brand',true,now(),now())
ON CONFLICT (slug) DO UPDATE SET name=EXCLUDED.name,description=EXCLUDED.description,is_active=true,updated_at=now();

INSERT INTO categories (id,name,slug,description,sort_order,is_active,created_at,updated_at)
VALUES
('20000000-0000-4000-8000-000000000001','Demo Home & Living','homart-demo-home-living','Synthetic demo category',900,true,now(),now()),
('20000000-0000-4000-8000-000000000002','Demo Kitchen & Dining','homart-demo-kitchen-dining','Synthetic demo category',901,true,now(),now())
ON CONFLICT (slug) DO UPDATE SET name=EXCLUDED.name,description=EXCLUDED.description,sort_order=EXCLUDED.sort_order,is_active=true,updated_at=now();

INSERT INTO products (id,name,slug,description,brand_id,status,created_at,updated_at)
VALUES ('30000000-0000-4000-8000-000000000001','Demo Storage Box','homart-demo-storage-box','Synthetic product fixture','10000000-0000-4000-8000-000000000001','ACTIVE',now(),now())
ON CONFLICT (slug) DO UPDATE SET name=EXCLUDED.name,description=EXCLUDED.description,brand_id=EXCLUDED.brand_id,status='ACTIVE',updated_at=now();

INSERT INTO product_categories (product_id,category_id,is_primary)
VALUES ('30000000-0000-4000-8000-000000000001','20000000-0000-4000-8000-000000000001',true)
ON CONFLICT (product_id,category_id) DO UPDATE SET is_primary=true;

INSERT INTO product_variants (id,product_id,sku,variant_name,status,created_at,updated_at)
VALUES ('40000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000001','HOMART-DEMO-STORAGE-001','Demo Storage Box - Medium','ACTIVE',now(),now())
ON CONFLICT (sku) DO UPDATE SET variant_name=EXCLUDED.variant_name,status='ACTIVE',updated_at=now();

INSERT INTO locations (id,name,code,location_type,city,state,country_code,is_active,created_at,updated_at)
VALUES ('50000000-0000-4000-8000-000000000001','HoMart Demo Shop','HOMART-DEMO-SHOP','SHOP','Synthetic City','Demo State','NG',true,now(),now())
ON CONFLICT (code) DO UPDATE SET name=EXCLUDED.name,city=EXCLUDED.city,state=EXCLUDED.state,is_active=true,updated_at=now();

INSERT INTO variant_prices (id,variant_id,amount,currency,effective_from,effective_until,created_at)
VALUES ('60000000-0000-4000-8000-000000000001','40000000-0000-4000-8000-000000000001',2500.00,'NGN','2026-01-01T00:00:00Z',NULL,now())
ON CONFLICT (id) DO UPDATE SET amount=EXCLUDED.amount,currency=EXCLUDED.currency,effective_from=EXCLUDED.effective_from,effective_until=NULL;

INSERT INTO inventory (id,variant_id,location_id,quantity_on_hand,quantity_reserved,updated_at)
VALUES ('70000000-0000-4000-8000-000000000001','40000000-0000-4000-8000-000000000001','50000000-0000-4000-8000-000000000001',25.000,0.000,now())
ON CONFLICT (variant_id,location_id) DO UPDATE SET quantity_on_hand=25.000,quantity_reserved=0.000,updated_at=now();

COMMIT;
