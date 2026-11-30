-- Run on a disposable HoMart test branch after migrations 1-3.
-- Read-only catalog assertions; does not create or modify data.
DO $$
DECLARE
  table_count integer;
  enum_count integer;
  fk_delete_action "char";
  trigger_definition text;
BEGIN
  SELECT count(*) INTO table_count
  FROM information_schema.tables
  WHERE table_schema='public' AND table_type='BASE TABLE';
  IF table_count <> 27 THEN RAISE EXCEPTION 'Expected 27 tables; found %', table_count; END IF;

  SELECT count(DISTINCT t.oid) INTO enum_count
  FROM pg_type t JOIN pg_enum e ON e.enumtypid=t.oid
  JOIN pg_namespace n ON n.oid=t.typnamespace
  WHERE n.nspname='public';
  IF enum_count <> 12 THEN RAISE EXCEPTION 'Expected 12 enums; found %', enum_count; END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='inventory_nonnegative_quantities_check') THEN
    RAISE EXCEPTION 'Inventory nonnegative constraint missing';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='inventory_reserved_not_over_on_hand_check') THEN
    RAISE EXCEPTION 'Reserved-vs-on-hand constraint missing';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='variant_prices_no_overlapping_periods_excl') THEN
    RAISE EXCEPTION 'Price period exclusion constraint missing';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='carts_exactly_one_owner_check') THEN
    RAISE EXCEPTION 'Cart owner constraint missing';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='stock_reservations_variant_id_location_id_fkey') THEN
    RAISE EXCEPTION 'Reservation-to-inventory FK missing';
  END IF;

  SELECT confdeltype INTO fk_delete_action FROM pg_constraint
  WHERE conname='orders_customer_id_fkey' AND conrelid='orders'::regclass;
  IF fk_delete_action IS DISTINCT FROM 'r' THEN RAISE EXCEPTION 'Order customer FK must RESTRICT deletion'; END IF;

  SELECT pg_get_functiondef('homart_protect_order_snapshot()'::regprocedure) INTO trigger_definition;
  IF position('NEW.customer_id' IN trigger_definition)=0 OR position('OLD.customer_id' IN trigger_definition)=0 THEN
    RAISE EXCEPTION 'Order ownership is not included in snapshot protection';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='order_items_append_only' AND NOT tgisinternal) THEN
    RAISE EXCEPTION 'Order item append-only trigger missing';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='order_status_history_append_only' AND NOT tgisinternal) THEN
    RAISE EXCEPTION 'Order status append-only trigger missing';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='stock_movements_append_only' AND NOT tgisinternal) THEN
    RAISE EXCEPTION 'Stock movement append-only trigger missing';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='variant_prices_protect_history' AND NOT tgisinternal) THEN
    RAISE EXCEPTION 'Variant price-history trigger missing';
  END IF;

  RAISE NOTICE 'HoMart schema integrity assertions passed: % tables, % enum values counted.', table_count, enum_count;
END $$;
