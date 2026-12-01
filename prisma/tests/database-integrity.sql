-- HoMart PostgreSQL integrity verification harness.
-- Run only on an isolated HoMart development/test branch with the synthetic
-- seed already applied. Uses unique fixture identifiers and aborts before
-- writing if any fixture identifiers already exist.
-- Expected SQLSTATEs are captured per test so one correct constraint failure
-- does not abort the suite. All fixture writes and successful mutation probes
-- are rolled back in a nested subtransaction. No cleanup DELETEs are required.

DROP TABLE IF EXISTS pg_temp.homart_integrity_test_results;
DROP TABLE IF EXISTS pg_temp.homart_integrity_test_cases;

CREATE TEMP TABLE homart_integrity_test_results (
  test_name text PRIMARY KEY,
  passed boolean NOT NULL,
  expected_sqlstate text NOT NULL,
  actual_sqlstate text NOT NULL
) ON COMMIT PRESERVE ROWS;

CREATE TEMP TABLE homart_integrity_test_cases (
  test_name text PRIMARY KEY,
  statement text NOT NULL,
  expected_sqlstate text NOT NULL
) ON COMMIT PRESERVE ROWS;

INSERT INTO pg_temp.homart_integrity_test_cases (test_name,statement,expected_sqlstate)
VALUES
('inventory rejects negative on-hand quantity','UPDATE inventory SET quantity_on_hand=-1 WHERE variant_id=''40000000-0000-4000-8000-000000000001'' AND location_id=''50000000-0000-4000-8000-000000000001''','23514'),
('inventory rejects negative reserved quantity','UPDATE inventory SET quantity_reserved=-1 WHERE variant_id=''40000000-0000-4000-8000-000000000001'' AND location_id=''50000000-0000-4000-8000-000000000001''','23514'),
('inventory rejects reserved quantity above on-hand','UPDATE inventory SET quantity_reserved=26 WHERE variant_id=''40000000-0000-4000-8000-000000000001'' AND location_id=''50000000-0000-4000-8000-000000000001''','23514'),
('inventory enforces unique variant/location pair','INSERT INTO inventory (id,variant_id,location_id,quantity_on_hand,quantity_reserved,updated_at) VALUES (''70000000-0000-4000-8000-000000000002'',''40000000-0000-4000-8000-000000000001'',''50000000-0000-4000-8000-000000000001'',1,0,now())','23505'),
('stock reservation quantity must be positive','INSERT INTO stock_reservations (id,variant_id,location_id,order_id,quantity,status,created_at,updated_at) VALUES (''8b000000-0000-4000-8000-000000000002'',''40000000-0000-4000-8000-000000000001'',''50000000-0000-4000-8000-000000000001'',''87000000-0000-4000-8000-000000000001'',0,''ACTIVE'',now(),now())','23514'),
('stock reservation must reference matching inventory','INSERT INTO stock_reservations (id,variant_id,location_id,order_id,quantity,status,created_at,updated_at) VALUES (''8b000000-0000-4000-8000-000000000003'',''84000000-0000-4000-8000-000000000001'',''50000000-0000-4000-8000-000000000001'',''87000000-0000-4000-8000-000000000001'',1,''ACTIVE'',now(),now())','23503'),
('stock movement rejects zero quantity','INSERT INTO stock_movements (id,variant_id,location_id,movement_type,quantity_change,source_type,created_at) VALUES (''8c000000-0000-4000-8000-000000000003'',''40000000-0000-4000-8000-000000000001'',''50000000-0000-4000-8000-000000000001'',''ADJUSTMENT'',0,''ADJUSTMENT'',now())','23514'),
('stock movement enforces negative direction for damage','INSERT INTO stock_movements (id,variant_id,location_id,movement_type,quantity_change,source_type,created_at) VALUES (''8c000000-0000-4000-8000-000000000004'',''40000000-0000-4000-8000-000000000001'',''50000000-0000-4000-8000-000000000001'',''DAMAGE'',1,''ADJUSTMENT'',now())','23514'),
('stock movement enforces source shape','INSERT INTO stock_movements (id,variant_id,location_id,movement_type,quantity_change,source_type,created_at) VALUES (''8c000000-0000-4000-8000-000000000005'',''40000000-0000-4000-8000-000000000001'',''50000000-0000-4000-8000-000000000001'',''ONLINE_SALE'',-1,''ORDER_ITEM'',now())','23514'),
('stock movements reject updates','UPDATE stock_movements SET reason=''tampered'' WHERE id=''8c000000-0000-4000-8000-000000000001''','55000'),
('stock movements reject deletes','DELETE FROM stock_movements WHERE id=''8c000000-0000-4000-8000-000000000001''','55000'),
('price periods cannot overlap','INSERT INTO variant_prices (id,variant_id,amount,currency,effective_from,effective_until,created_at) VALUES (''92000000-0000-4000-8000-000000000001'',''40000000-0000-4000-8000-000000000001'',2600,''NGN'',''2026-06-01T00:00:00Z'',NULL,now())','23P01'),
('variant price amount cannot be negative','INSERT INTO variant_prices (id,variant_id,amount,currency,effective_from,effective_until,created_at) VALUES (''92000000-0000-4000-8000-000000000002'',''40000000-0000-4000-8000-000000000001'',-1,''NGN'',''2027-01-01T00:00:00Z'',NULL,now())','23514'),
('variant price period must have positive duration','INSERT INTO variant_prices (id,variant_id,amount,currency,effective_from,effective_until,created_at) VALUES (''92000000-0000-4000-8000-000000000003'',''40000000-0000-4000-8000-000000000001'',2600,''NGN'',''2027-02-01T00:00:00Z'',''2027-01-01T00:00:00Z'',now())','23514'),
('variant price history rejects amount edits','UPDATE variant_prices SET amount=amount+1 WHERE id=''60000000-0000-4000-8000-000000000001''','55000'),
('variant price history rejects deletes','DELETE FROM variant_prices WHERE id=''60000000-0000-4000-8000-000000000001''','55000'),
('order customer ownership cannot be reassigned','UPDATE orders SET customer_id=''81000000-0000-4000-8000-000000000002'' WHERE id=''87000000-0000-4000-8000-000000000001''','55000'),
('order purchase snapshots cannot be edited','UPDATE orders SET customer_name_snapshot=''Tampered Snapshot'' WHERE id=''87000000-0000-4000-8000-000000000001''','55000'),
('order lifecycle status remains mutable','UPDATE orders SET order_status=''PROCESSING'',updated_at=now() WHERE id=''87000000-0000-4000-8000-000000000001''','00000'),
('online orders cannot be deleted','DELETE FROM orders WHERE id=''87000000-0000-4000-8000-000000000001''','55000'),
('order items reject updates','UPDATE order_items SET quantity=2 WHERE id=''89000000-0000-4000-8000-000000000001''','55000'),
('order items reject deletes','DELETE FROM order_items WHERE id=''89000000-0000-4000-8000-000000000001''','55000'),
('order status history rejects updates','UPDATE order_status_history SET new_status=''TAMPERED'' WHERE id=''8a000000-0000-4000-8000-000000000001''','55000'),
('order status history rejects deletes','DELETE FROM order_status_history WHERE id=''8a000000-0000-4000-8000-000000000001''','55000'),
('customer deletion referenced by order is restricted','DELETE FROM customers WHERE id=''81000000-0000-4000-8000-000000000001''','23001'),
('order number must be unique','INSERT INTO orders (id,order_number,customer_id,subtotal,grand_total,customer_name_snapshot,customer_phone_snapshot,delivery_recipient_name,delivery_phone,delivery_address_line_1,delivery_city,delivery_state,updated_at) VALUES (''87000000-0000-4000-8000-000000000002'',''HM-TEST-ORDER-20261201-01'',''81000000-0000-4000-8000-000000000002'',100,100,''Test Customer Two'',''08000000002'',''Test Recipient'',''08000000002'',''2 Test Street'',''Test City'',''Test State'',now())','23505'),
('product variant requires an existing product','INSERT INTO product_variants (id,product_id,sku,variant_name,status,created_at,updated_at) VALUES (''84000000-0000-4000-8000-000000000003'',''39999999-0000-4000-8000-000000000999'',''HOMART-TEST-ORPHAN-SKU'',''Orphan Variant'',''ACTIVE'',now(),now())','23503'),
('product SKU must be unique','INSERT INTO product_variants (id,product_id,sku,variant_name,status,created_at,updated_at) VALUES (''84000000-0000-4000-8000-000000000002'',''30000000-0000-4000-8000-000000000001'',''HOMART-DEMO-STORAGE-001'',''Duplicate SKU'',''ACTIVE'',now(),now())','23505'),
('product barcode must be unique','INSERT INTO product_barcodes (id,variant_id,barcode,barcode_type,created_at) VALUES (''8d000000-0000-4000-8000-000000000002'',''40000000-0000-4000-8000-000000000001'',''HOMART-TEST-BARCODE-001'',''OTHER'',now())','23505'),
('customer may have only one default address','INSERT INTO customer_addresses (id,customer_id,recipient_name,phone,address_line_1,city,state,country_code,is_default,created_at,updated_at) VALUES (''8e000000-0000-4000-8000-000000000002'',''81000000-0000-4000-8000-000000000001'',''Second Recipient'',''08000000001'',''2 Test Road'',''Test City'',''Test State'',''NG'',true,now(),now())','23505'),
('cart cannot have both customer and guest owners','INSERT INTO carts (id,customer_id,guest_session_token_hash,status,created_at,updated_at) VALUES (''8f000000-0000-4000-8000-000000000002'',''81000000-0000-4000-8000-000000000001'',''guest-token-hash'',''ACTIVE'',now(),now())','23514'),
('cart must have exactly one owner','INSERT INTO carts (id,customer_id,guest_session_token_hash,status,created_at,updated_at) VALUES (''8f000000-0000-4000-8000-000000000003'',NULL,NULL,''ACTIVE'',now(),now())','23514'),
('customer may have only one active cart','INSERT INTO carts (id,customer_id,guest_session_token_hash,status,created_at,updated_at) VALUES (''8f000000-0000-4000-8000-000000000004'',''81000000-0000-4000-8000-000000000001'',NULL,''ACTIVE'',now(),now())','23505'),
('orders are constrained to online channel in this phase','INSERT INTO orders (id,order_number,customer_id,channel,subtotal,grand_total,customer_name_snapshot,customer_phone_snapshot,delivery_recipient_name,delivery_phone,delivery_address_line_1,delivery_city,delivery_state,updated_at) VALUES (''87000000-0000-4000-8000-000000000003'',''HM-TEST-ORDER-20261201-03'',''81000000-0000-4000-8000-000000000002'',''POS'',100,100,''Test Customer Two'',''08000000002'',''Test Recipient'',''08000000002'',''2 Test Street'',''Test City'',''Test State'',now())','23514'),
('order discount cannot exceed subtotal','INSERT INTO orders (id,order_number,customer_id,subtotal,discount_total,grand_total,customer_name_snapshot,customer_phone_snapshot,delivery_recipient_name,delivery_phone,delivery_address_line_1,delivery_city,delivery_state,updated_at) VALUES (''87000000-0000-4000-8000-000000000004'',''HM-TEST-ORDER-20261201-04'',''81000000-0000-4000-8000-000000000002'',100,101,100,''Test Customer Two'',''08000000002'',''Test Recipient'',''08000000002'',''2 Test Street'',''Test City'',''Test State'',now())','23514'),
('order item quantity must be positive','INSERT INTO order_items (id,order_id,variant_id,product_name_snapshot,variant_name_snapshot,sku_snapshot,quantity,unit_price,discount_amount,tax_amount,line_total,created_at) VALUES (''89000000-0000-4000-8000-000000000002'',''87000000-0000-4000-8000-000000000001'',''40000000-0000-4000-8000-000000000001'',''Demo Storage Box'',''Medium'',''HOMART-DEMO-STORAGE-001'',0,2500,0,0,0,now())','23514'),
('order status history cannot contain an empty status','INSERT INTO order_status_history (id,order_id,status_domain,new_status,created_at) VALUES (''8a000000-0000-4000-8000-000000000002'',''87000000-0000-4000-8000-000000000001'',''ORDER'','''',now())','23514'),
('product variant deletion referenced by inventory is restricted','DELETE FROM product_variants WHERE id=''40000000-0000-4000-8000-000000000001''','23001'),
('location deletion referenced by inventory is restricted','DELETE FROM locations WHERE id=''50000000-0000-4000-8000-000000000001''','23001');

DO $homart_integrity$
DECLARE
  v_case record;
  v_actual_state text;
  v_rows bigint;
  v_names text[] := ARRAY[]::text[];
  v_expected text[] := ARRAY[]::text[];
  v_actual text[] := ARRAY[]::text[];
  v_passed boolean[] := ARRAY[]::boolean[];
  v_cleanup_pass boolean;
  v_price_close_pass boolean := false;
  i integer;
BEGIN
  -- Refuse to collide with any fixture left by a prior unexpected interruption.
  IF EXISTS (
    SELECT 1 FROM customers WHERE id IN (
      '81000000-0000-4000-8000-000000000001',
      '81000000-0000-4000-8000-000000000002'
    )
  ) OR EXISTS (SELECT 1 FROM orders WHERE id::text LIKE '87000000-%')
    OR EXISTS (SELECT 1 FROM product_variants WHERE id::text LIKE '84000000-%')
    OR EXISTS (SELECT 1 FROM order_items WHERE id::text LIKE '89000000-%')
    OR EXISTS (SELECT 1 FROM order_status_history WHERE id::text LIKE '8a000000-%')
    OR EXISTS (SELECT 1 FROM stock_reservations WHERE id::text LIKE '8b000000-%')
    OR EXISTS (SELECT 1 FROM stock_movements WHERE id::text LIKE '8c000000-%')
    OR EXISTS (SELECT 1 FROM product_barcodes WHERE id::text LIKE '8d000000-%')
    OR EXISTS (SELECT 1 FROM customer_addresses WHERE id::text LIKE '8e000000-%')
    OR EXISTS (SELECT 1 FROM carts WHERE id::text LIKE '8f000000-%')
  THEN
    RAISE EXCEPTION 'Integrity test fixture collision: inspect and recover the isolated test branch before rerunning.'
      USING ERRCODE='PZ010';
  END IF;

  -- This nested block is a rollback boundary. Expected errors are caught
  -- individually; the final PZ002 always rolls back fixtures and successful
  -- updates/inserts while PL/pgSQL arrays remain available after the rollback.
  BEGIN
    INSERT INTO customers (id,first_name,last_name,updated_at)
    VALUES
      ('81000000-0000-4000-8000-000000000001','Test','Customer One',now()),
      ('81000000-0000-4000-8000-000000000002','Test','Customer Two',now());

    INSERT INTO product_variants (id,product_id,sku,variant_name,status,created_at,updated_at)
    VALUES ('84000000-0000-4000-8000-000000000001',
      '30000000-0000-4000-8000-000000000001',
      'HOMART-TEST-NO-INVENTORY-001','Integrity Fixture Variant','ACTIVE',now(),now());

    INSERT INTO orders (
      id,order_number,customer_id,subtotal,grand_total,
      customer_name_snapshot,customer_phone_snapshot,
      delivery_recipient_name,delivery_phone,delivery_address_line_1,
      delivery_city,delivery_state,updated_at
    ) VALUES (
      '87000000-0000-4000-8000-000000000001','HM-TEST-ORDER-20261201-01',
      '81000000-0000-4000-8000-000000000001',100,100,
      'Test Customer One','08000000001',
      'Test Recipient','08000000001','1 Test Street',
      'Test City','Test State',now()
    );

    INSERT INTO order_items (
      id,order_id,variant_id,product_name_snapshot,variant_name_snapshot,
      sku_snapshot,quantity,unit_price,discount_amount,tax_amount,line_total,created_at
    ) VALUES (
      '89000000-0000-4000-8000-000000000001',
      '87000000-0000-4000-8000-000000000001',
      '40000000-0000-4000-8000-000000000001',
      'Demo Storage Box','Medium','HOMART-DEMO-STORAGE-001',
      1,2500,0,0,2500,now()
    );

    INSERT INTO order_status_history (id,order_id,status_domain,old_status,new_status,created_at)
    VALUES ('8a000000-0000-4000-8000-000000000001',
      '87000000-0000-4000-8000-000000000001','ORDER',NULL,'PENDING',now());

    INSERT INTO stock_movements (
      id,variant_id,location_id,movement_type,quantity_change,source_type,reason,created_at
    ) VALUES (
      '8c000000-0000-4000-8000-000000000001',
      '40000000-0000-4000-8000-000000000001',
      '50000000-0000-4000-8000-000000000001',
      'ADJUSTMENT',1,'ADJUSTMENT','Integrity test fixture',now()
    );

    INSERT INTO stock_movements (
      id,variant_id,location_id,movement_type,quantity_change,source_type,order_item_id,created_at
    ) VALUES (
      '8c000000-0000-4000-8000-000000000002',
      '40000000-0000-4000-8000-000000000001',
      '50000000-0000-4000-8000-000000000001',
      'ONLINE_SALE',-1,'ORDER_ITEM','89000000-0000-4000-8000-000000000001',now()
    );

    INSERT INTO stock_reservations (
      id,variant_id,location_id,order_id,quantity,status,created_at,updated_at
    ) VALUES (
      '8b000000-0000-4000-8000-000000000001',
      '40000000-0000-4000-8000-000000000001',
      '50000000-0000-4000-8000-000000000001',
      '87000000-0000-4000-8000-000000000001',1,'ACTIVE',now(),now()
    );

    INSERT INTO product_barcodes (id,variant_id,barcode,barcode_type,created_at)
    VALUES ('8d000000-0000-4000-8000-000000000001',
      '40000000-0000-4000-8000-000000000001','HOMART-TEST-BARCODE-001','OTHER',now());

    INSERT INTO customer_addresses (
      id,customer_id,recipient_name,phone,address_line_1,city,state,country_code,
      is_default,created_at,updated_at
    ) VALUES (
      '8e000000-0000-4000-8000-000000000001',
      '81000000-0000-4000-8000-000000000001',
      'Test Recipient','08000000001','1 Test Road','Test City','Test State','NG',true,now(),now()
    );

    INSERT INTO carts (id,customer_id,guest_session_token_hash,status,created_at,updated_at)
    VALUES ('8f000000-0000-4000-8000-000000000001',
      '81000000-0000-4000-8000-000000000001',NULL,'ACTIVE',now(),now());

    FOR v_case IN
      SELECT test_name,statement,expected_sqlstate
      FROM pg_temp.homart_integrity_test_cases
      ORDER BY test_name
    LOOP
      v_actual_state := '00000';
      v_rows := NULL;

      BEGIN
        EXECUTE v_case.statement;
        GET DIAGNOSTICS v_rows = ROW_COUNT;
        IF v_case.expected_sqlstate='00000' AND COALESCE(v_rows,0)=0 THEN
          v_actual_state := 'PZ003';
        END IF;
      EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_actual_state = RETURNED_SQLSTATE;
      END;

      v_names := array_append(v_names,v_case.test_name);
      v_expected := array_append(v_expected,v_case.expected_sqlstate);
      v_actual := array_append(v_actual,v_actual_state);
      v_passed := array_append(v_passed,v_actual_state=v_case.expected_sqlstate);
    END LOOP;

    -- Closing an open period is permitted. The rollback boundary below
    -- restores it, so the test does not alter the synthetic seed.
    UPDATE variant_prices
      SET effective_until='2026-12-01T00:00:00Z'
      WHERE id='60000000-0000-4000-8000-000000000001'
        AND effective_until IS NULL;
    GET DIAGNOSTICS v_rows = ROW_COUNT;
    v_price_close_pass := COALESCE(v_rows,0)=1;

    v_names := array_append(v_names,'open variant price period can be closed');
    v_expected := array_append(v_expected,'00000');
    v_actual := array_append(v_actual,CASE WHEN v_price_close_pass THEN '00000' ELSE 'PZ003' END);
    v_passed := array_append(v_passed,v_price_close_pass);

    RAISE EXCEPTION 'Intentional rollback of all integrity test fixtures and successful probes'
      USING ERRCODE='PZ002';
  EXCEPTION WHEN SQLSTATE 'PZ002' THEN
    NULL;
  END;

  -- Verify fixture rollback including rows that cannot safely be deleted
  -- because immutable-ledger triggers are active.
  v_cleanup_pass :=
    NOT EXISTS (SELECT 1 FROM customers WHERE id::text LIKE '81000000-%')
    AND NOT EXISTS (SELECT 1 FROM orders WHERE id::text LIKE '87000000-%')
    AND NOT EXISTS (SELECT 1 FROM product_variants WHERE id::text LIKE '84000000-%')
    AND NOT EXISTS (SELECT 1 FROM order_items WHERE id::text LIKE '89000000-%')
    AND NOT EXISTS (SELECT 1 FROM order_status_history WHERE id::text LIKE '8a000000-%')
    AND NOT EXISTS (SELECT 1 FROM stock_reservations WHERE id::text LIKE '8b000000-%')
    AND NOT EXISTS (SELECT 1 FROM stock_movements WHERE id::text LIKE '8c000000-%')
    AND NOT EXISTS (SELECT 1 FROM product_barcodes WHERE id::text LIKE '8d000000-%')
    AND NOT EXISTS (SELECT 1 FROM customer_addresses WHERE id::text LIKE '8e000000-%')
    AND NOT EXISTS (SELECT 1 FROM carts WHERE id::text LIKE '8f000000-%');

  v_names := array_append(v_names,'all test fixtures and successful mutations rolled back');
  v_expected := array_append(v_expected,'00000');
  v_actual := array_append(v_actual,CASE WHEN v_cleanup_pass THEN '00000' ELSE 'PZ004' END);
  v_passed := array_append(v_passed,v_cleanup_pass);

  FOR i IN 1..COALESCE(array_length(v_names,1),0) LOOP
    INSERT INTO pg_temp.homart_integrity_test_results
      (test_name,passed,expected_sqlstate,actual_sqlstate)
    VALUES (v_names[i],v_passed[i],v_expected[i],v_actual[i]);
  END LOOP;
END
$homart_integrity$;

-- Report query follows the harness body.
SELECT test_name,passed,expected_sqlstate,actual_sqlstate
FROM pg_temp.homart_integrity_test_results
ORDER BY test_name;

SELECT
  (SELECT count(*) FROM customers WHERE id::text LIKE '81000000-%') AS leftover_test_customers,
  (SELECT count(*) FROM orders WHERE id::text LIKE '87000000-%') AS leftover_test_orders,
  (SELECT count(*) FROM order_items WHERE id::text LIKE '89000000-%') AS leftover_test_order_items,
  (SELECT count(*) FROM order_status_history WHERE id::text LIKE '8a000000-%') AS leftover_test_status_history,
  (SELECT count(*) FROM stock_movements WHERE id::text LIKE '8c000000-%') AS leftover_test_stock_movements,
  (SELECT count(*) FROM stock_reservations WHERE id::text LIKE '8b000000-%') AS leftover_test_reservations,
  (SELECT count(*) FROM product_barcodes WHERE id::text LIKE '8d000000-%') AS leftover_test_barcodes,
  (SELECT count(*) FROM customer_addresses WHERE id::text LIKE '8e000000-%') AS leftover_test_addresses,
  (SELECT count(*) FROM carts WHERE id::text LIKE '8f000000-%') AS leftover_test_carts;
