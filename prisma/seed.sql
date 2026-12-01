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

-- Candidate system roles and permission catalogue from the approved security plan.
-- Names/keys are seeded for development reference only. No role-permission mapping
-- or staff assignment is seeded because the final permission matrix is not approved.
INSERT INTO roles (id,name,description,is_system_role,created_at,updated_at)
VALUES
('11000000-0000-4000-8000-000000000001','Super Admin','Candidate system role; final assignment controls require approval',true,now(),now()),
('11000000-0000-4000-8000-000000000002','Store Manager','Candidate system role for overall store operations',true,now(),now()),
('11000000-0000-4000-8000-000000000003','Inventory Manager','Candidate system role for inventory operations',true,now(),now()),
('11000000-0000-4000-8000-000000000004','Order Manager','Candidate system role for order processing and fulfilment',true,now(),now()),
('11000000-0000-4000-8000-000000000005','Cashier','Candidate system role for POS sales',true,now(),now()),
('11000000-0000-4000-8000-000000000006','Customer Support','Candidate system role for permitted customer support',true,now(),now()),
('11000000-0000-4000-8000-000000000007','Marketing Manager','Candidate system role for promotions and merchandising',true,now(),now()),
('11000000-0000-4000-8000-000000000008','Finance Staff','Candidate system role for financial operations',true,now(),now())
ON CONFLICT (name) DO UPDATE SET description=EXCLUDED.description,is_system_role=true,updated_at=now();

INSERT INTO permissions (id,key,description,module,created_at)
VALUES
('12000000-0000-4000-8000-000000000001','dashboard.view','View the operations dashboard','dashboard',now()),
('12000000-0000-4000-8000-000000000002','products.view','View catalogue products','products',now()),
('12000000-0000-4000-8000-000000000003','products.create','Create catalogue products','products',now()),
('12000000-0000-4000-8000-000000000004','products.update','Update catalogue products','products',now()),
('12000000-0000-4000-8000-000000000005','products.archive','Archive catalogue products','products',now()),
('12000000-0000-4000-8000-000000000006','prices.view_cost','View cost-price data','prices',now()),
('12000000-0000-4000-8000-000000000007','prices.update','Update selling prices','prices',now()),
('12000000-0000-4000-8000-000000000008','inventory.view','View inventory','inventory',now()),
('12000000-0000-4000-8000-000000000009','inventory.receive','Receive inventory','inventory',now()),
('12000000-0000-4000-8000-000000000010','inventory.adjust','Adjust inventory','inventory',now()),
('12000000-0000-4000-8000-000000000011','inventory.transfer','Transfer inventory','inventory',now()),
('12000000-0000-4000-8000-000000000012','orders.view','View online orders','orders',now()),
('12000000-0000-4000-8000-000000000013','orders.update_status','Update order status','orders',now()),
('12000000-0000-4000-8000-000000000014','orders.cancel','Cancel online orders','orders',now()),
('12000000-0000-4000-8000-000000000015','payments.view','View payment records','payments',now()),
('12000000-0000-4000-8000-000000000016','refunds.request','Request refunds','refunds',now()),
('12000000-0000-4000-8000-000000000017','refunds.approve','Approve refunds','refunds',now()),
('12000000-0000-4000-8000-000000000018','refunds.process','Process refunds','refunds',now()),
('12000000-0000-4000-8000-000000000019','pos.access','Access POS','pos',now()),
('12000000-0000-4000-8000-000000000020','pos.sell','Complete POS sales','pos',now()),
('12000000-0000-4000-8000-000000000021','pos.discount','Apply permitted POS discounts','pos',now()),
('12000000-0000-4000-8000-000000000022','pos.void','Void POS sales','pos',now()),
('12000000-0000-4000-8000-000000000023','pos.session.close','Close cashier sessions','pos',now()),
('12000000-0000-4000-8000-000000000024','customers.view','View permitted customer profiles','customers',now()),
('12000000-0000-4000-8000-000000000025','customers.update','Update permitted customer profiles','customers',now()),
('12000000-0000-4000-8000-000000000026','promotions.manage','Manage promotions','promotions',now()),
('12000000-0000-4000-8000-000000000027','reports.sales.view','View sales reports','reports',now()),
('12000000-0000-4000-8000-000000000028','reports.financial.view','View financial reports','reports',now()),
('12000000-0000-4000-8000-000000000029','reports.export','Export reports','reports',now()),
('12000000-0000-4000-8000-000000000030','staff.view','View staff profiles','staff',now()),
('12000000-0000-4000-8000-000000000031','staff.invite','Invite staff','staff',now()),
('12000000-0000-4000-8000-000000000032','staff.assign_roles','Assign staff roles','staff',now()),
('12000000-0000-4000-8000-000000000033','staff.deactivate','Deactivate staff accounts','staff',now()),
('12000000-0000-4000-8000-000000000034','settings.view','View system settings','settings',now()),
('12000000-0000-4000-8000-000000000035','settings.manage','Manage system settings','settings',now()),
('12000000-0000-4000-8000-000000000036','audit.view','View audit records','audit',now())
ON CONFLICT (key) DO UPDATE SET description=EXCLUDED.description,module=EXCLUDED.module;

COMMIT;
