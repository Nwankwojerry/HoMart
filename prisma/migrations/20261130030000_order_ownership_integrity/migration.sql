-- Preserve the customer-to-order ownership association after order creation.
-- Customer erasure/anonymisation must be handled by a separate approved workflow;
-- a normal customer deletion must not silently null or reassign historical orders.

ALTER TABLE "orders"
  DROP CONSTRAINT "orders_customer_id_fkey";

ALTER TABLE "orders"
  ADD CONSTRAINT "orders_customer_id_fkey"
  FOREIGN KEY ("customer_id")
  REFERENCES "customers"("id")
  ON DELETE RESTRICT
  ON UPDATE CASCADE;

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
    NEW.customer_id,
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
    OLD.customer_id,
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
    RAISE EXCEPTION 'Online order ownership and purchase snapshots are immutable.'
      USING ERRCODE = '55000';
  END IF;

  RETURN NEW;
END;
$$;
