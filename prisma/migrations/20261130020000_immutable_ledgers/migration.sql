-- Protect purchase-time snapshots and append-only financial/stock histories.
CREATE OR REPLACE FUNCTION homart_reject_append_only_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  RAISE EXCEPTION 'Table %.% is append-only; % is not permitted.',
    TG_TABLE_SCHEMA, TG_TABLE_NAME, TG_OP
    USING ERRCODE = '55000';
END;
$$;

CREATE TRIGGER order_items_append_only
  BEFORE UPDATE OR DELETE ON "order_items"
  FOR EACH ROW EXECUTE FUNCTION homart_reject_append_only_mutation();

CREATE TRIGGER order_status_history_append_only
  BEFORE UPDATE OR DELETE ON "order_status_history"
  FOR EACH ROW EXECUTE FUNCTION homart_reject_append_only_mutation();

CREATE TRIGGER stock_movements_append_only
  BEFORE UPDATE OR DELETE ON "stock_movements"
  FOR EACH ROW EXECUTE FUNCTION homart_reject_append_only_mutation();

CREATE OR REPLACE FUNCTION homart_protect_order_snapshot()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Online orders cannot be deleted; use a compensating workflow.'
      USING ERRCODE = '55000';
  END IF;

  IF ROW(
    NEW.id,
    NEW.order_number,
    NEW.cart_id,
    NEW.channel,
    NEW.subtotal,
    NEW.discount_total,
    NEW.delivery_fee,
    NEW.tax_total,
    NEW.grand_total,
    NEW.currency,
    NEW.customer_name_snapshot,
    NEW.customer_phone_snapshot,
    NEW.customer_email_snapshot,
    NEW.delivery_recipient_name,
    NEW.delivery_phone,
    NEW.delivery_address_line_1,
    NEW.delivery_address_line_2,
    NEW.delivery_city,
    NEW.delivery_state,
    NEW.delivery_postal_code,
    NEW.delivery_country_code,
    NEW.delivery_landmark,
    NEW.customer_note,
    NEW.checkout_idempotency_key_hash,
    NEW.created_at
  ) IS DISTINCT FROM ROW(
    OLD.id,
    OLD.order_number,
    OLD.cart_id,
    OLD.channel,
    OLD.subtotal,
    OLD.discount_total,
    OLD.delivery_fee,
    OLD.tax_total,
    OLD.grand_total,
    OLD.currency,
    OLD.customer_name_snapshot,
    OLD.customer_phone_snapshot,
    OLD.customer_email_snapshot,
    OLD.delivery_recipient_name,
    OLD.delivery_phone,
    OLD.delivery_address_line_1,
    OLD.delivery_address_line_2,
    OLD.delivery_city,
    OLD.delivery_state,
    OLD.delivery_postal_code,
    OLD.delivery_country_code,
    OLD.delivery_landmark,
    OLD.customer_note,
    OLD.checkout_idempotency_key_hash,
    OLD.created_at
  ) THEN
    RAISE EXCEPTION 'Online order purchase snapshots are immutable.'
      USING ERRCODE = '55000';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER orders_protect_snapshot
  BEFORE UPDATE OR DELETE ON "orders"
  FOR EACH ROW EXECUTE FUNCTION homart_protect_order_snapshot();

CREATE OR REPLACE FUNCTION homart_protect_variant_price_history()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'Variant price history cannot be deleted.'
      USING ERRCODE = '55000';
  END IF;

  IF ROW(
    NEW.id,
    NEW.variant_id,
    NEW.amount,
    NEW.currency,
    NEW.effective_from,
    NEW.created_by_user_id,
    NEW.created_at
  ) IS DISTINCT FROM ROW(
    OLD.id,
    OLD.variant_id,
    OLD.amount,
    OLD.currency,
    OLD.effective_from,
    OLD.created_by_user_id,
    OLD.created_at
  ) THEN
    RAISE EXCEPTION 'Variant price history is immutable except for closing an open period.'
      USING ERRCODE = '55000';
  END IF;

  IF OLD.effective_until IS NOT NULL
    AND NEW.effective_until IS DISTINCT FROM OLD.effective_until THEN
    RAISE EXCEPTION 'A closed variant price period cannot be changed.'
      USING ERRCODE = '55000';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER variant_prices_protect_history
  BEFORE UPDATE OR DELETE ON "variant_prices"
  FOR EACH ROW EXECUTE FUNCTION homart_protect_variant_price_history();
