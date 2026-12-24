CREATE OR REPLACE FUNCTION public.checkout_order(
  p_items jsonb,
  p_payment_method text DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_order_id uuid := gen_random_uuid();
  v_item record;
  v_stall_id uuid;
  v_product_stall_id uuid;
  v_price numeric;
  v_stock numeric;
  v_available boolean;
  v_total numeric := 0;
  v_total_quantity numeric := 0;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Please sign in first.';
  END IF;

  IF p_items IS NULL
     OR jsonb_typeof(p_items) <> 'array'
     OR jsonb_array_length(p_items) = 0 THEN
    RAISE EXCEPTION 'Your cart is empty.';
  END IF;

  PERFORM p.id
  FROM public.products p
  JOIN (
    SELECT (item->>'product_id')::uuid AS product_id
    FROM jsonb_array_elements(p_items) AS e(item)
    GROUP BY (item->>'product_id')::uuid
  ) requested ON requested.product_id = p.id
  ORDER BY p.id
  FOR UPDATE OF p;

  FOR v_item IN
    SELECT
      (item->>'product_id')::uuid AS product_id,
      SUM((item->>'quantity')::numeric) AS quantity
    FROM jsonb_array_elements(p_items) AS e(item)
    GROUP BY (item->>'product_id')::uuid
    ORDER BY (item->>'product_id')::uuid
  LOOP
    IF v_item.quantity IS NULL OR v_item.quantity <= 0 THEN
      RAISE EXCEPTION 'Invalid product quantity.';
    END IF;

    SELECT p.stall_id, p.price, p.quantity, p.is_available
    INTO v_product_stall_id, v_price, v_stock, v_available
    FROM public.products p
    WHERE p.id = v_item.product_id;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'A product in your cart no longer exists.';
    END IF;

    IF v_available IS NOT TRUE OR v_stock < v_item.quantity THEN
      RAISE EXCEPTION 'Insufficient stock for a product in your cart.';
    END IF;

    IF v_stall_id IS NULL THEN
      v_stall_id := v_product_stall_id;
    ELSIF v_stall_id <> v_product_stall_id THEN
      RAISE EXCEPTION 'You can only order from one stall at a time.';
    END IF;

    v_total := v_total + (v_price * v_item.quantity);
    v_total_quantity := v_total_quantity + v_item.quantity;
  END LOOP;

  INSERT INTO public.orders (
    id, buyer_id, stall_id, total_amount,
    total_quantity, payment_method, status,
    created_at, updated_at
  )
  VALUES (
    v_order_id, v_user_id, v_stall_id, v_total,
    v_total_quantity, p_payment_method, 'pending',
    now(), now()
  );

  FOR v_item IN
    SELECT
      (item->>'product_id')::uuid AS product_id,
      SUM((item->>'quantity')::numeric) AS quantity
    FROM jsonb_array_elements(p_items) AS e(item)
    GROUP BY (item->>'product_id')::uuid
    ORDER BY (item->>'product_id')::uuid
  LOOP
    SELECT p.price, p.quantity
    INTO v_price, v_stock
    FROM public.products p
    WHERE p.id = v_item.product_id;

    INSERT INTO public.order_items (
      id, order_id, product_id, quantity,
      unit_price, subtotal, created_at
    )
    VALUES (
      gen_random_uuid(), v_order_id, v_item.product_id,
      v_item.quantity, v_price, v_price * v_item.quantity, now()
    );

    UPDATE public.products
    SET
      quantity = quantity - v_item.quantity,
      is_available = (quantity - v_item.quantity) > 0,
      updated_at = now()
    WHERE id = v_item.product_id;
  END LOOP;

  RETURN v_order_id;
END;
$$;

REVOKE ALL ON FUNCTION public.checkout_order(jsonb, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.checkout_order(jsonb, text) TO authenticated;