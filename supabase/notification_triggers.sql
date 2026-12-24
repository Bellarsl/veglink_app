CREATE OR REPLACE FUNCTION public.notify_new_order()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_seller_id uuid;
BEGIN
  SELECT seller_id
  INTO v_seller_id
  FROM public.stalls
  WHERE id = NEW.stall_id;

  IF v_seller_id IS NOT NULL THEN
    INSERT INTO public.notifications (
      id, user_id, order_id, title, message, is_read, created_at
    )
    VALUES (
      gen_random_uuid(),
      v_seller_id,
      NEW.id,
      'New Order',
      'You have received a new order.',
      false,
      now()
    );
  END IF;

  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.notify_order_status()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF OLD.status IS DISTINCT FROM NEW.status THEN
    INSERT INTO public.notifications (
      id, user_id, order_id, title, message, is_read, created_at
    )
    VALUES (
      gen_random_uuid(),
      NEW.buyer_id,
      NEW.id,
      'Order Status Updated',
      'Your order status is now: ' || NEW.status,
      false,
      now()
    );
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trigger_notify_new_order ON public.orders;
CREATE TRIGGER trigger_notify_new_order
AFTER INSERT ON public.orders
FOR EACH ROW EXECUTE FUNCTION public.notify_new_order();

DROP TRIGGER IF EXISTS trigger_notify_order_status ON public.orders;
CREATE TRIGGER trigger_notify_order_status
AFTER UPDATE OF status ON public.orders
FOR EACH ROW EXECUTE FUNCTION public.notify_order_status();