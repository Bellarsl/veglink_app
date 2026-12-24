
-- =========================================
-- VEGLINK ROW LEVEL SECURITY (RLS) POLICIES
-- Backend: Supabase PostgreSQL
-- =========================================

-- Enable RLS on all tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stalls ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.favourites ENABLE ROW LEVEL SECURITY;


-- =========================================
-- 1. PROFILES
-- =========================================

CREATE POLICY "Users can view own profile"
ON public.profiles
FOR SELECT TO authenticated
USING (id = auth.uid());

CREATE POLICY "Users can update own profile"
ON public.profiles
FOR UPDATE TO authenticated
USING (id = auth.uid())
WITH CHECK (id = auth.uid());


-- =========================================
-- 2. STALLS
-- =========================================

CREATE POLICY "Public can view active stalls"
ON public.stalls
FOR SELECT TO anon, authenticated
USING (is_active = true OR seller_id = auth.uid());

CREATE POLICY "Sellers can insert own stalls"
ON public.stalls
FOR INSERT TO authenticated
WITH CHECK (seller_id = auth.uid());

CREATE POLICY "Sellers can update own stalls"
ON public.stalls
FOR UPDATE TO authenticated
USING (seller_id = auth.uid())
WITH CHECK (seller_id = auth.uid());

CREATE POLICY "Sellers can delete own stalls"
ON public.stalls
FOR DELETE TO authenticated
USING (seller_id = auth.uid());


-- =========================================
-- 3. PRODUCTS
-- =========================================

CREATE POLICY "Users can view available products"
ON public.products
FOR SELECT TO anon, authenticated
USING (
    is_available = true
    OR EXISTS (
        SELECT 1
        FROM public.stalls
        WHERE stalls.id = products.stall_id
          AND stalls.seller_id = auth.uid()
    )
);

CREATE POLICY "Sellers can insert own products"
ON public.products
FOR INSERT TO authenticated
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.stalls
        WHERE stalls.id = products.stall_id
          AND stalls.seller_id = auth.uid()
    )
);

CREATE POLICY "Sellers can update own products"
ON public.products
FOR UPDATE TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.stalls
        WHERE stalls.id = products.stall_id
          AND stalls.seller_id = auth.uid()
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.stalls
        WHERE stalls.id = products.stall_id
          AND stalls.seller_id = auth.uid()
    )
);

CREATE POLICY "Sellers can delete own products"
ON public.products
FOR DELETE TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.stalls
        WHERE stalls.id = products.stall_id
          AND stalls.seller_id = auth.uid()
    )
);


-- =========================================
-- 4. ORDERS
-- =========================================

CREATE POLICY "Buyers and sellers can view related orders"
ON public.orders
FOR SELECT TO authenticated
USING (
    buyer_id = auth.uid()
    OR EXISTS (
        SELECT 1
        FROM public.stalls
        WHERE stalls.id = orders.stall_id
          AND stalls.seller_id = auth.uid()
    )
);

CREATE POLICY "Buyers can create own orders"
ON public.orders
FOR INSERT TO authenticated
WITH CHECK (buyer_id = auth.uid());

CREATE POLICY "Sellers can update own orders"
ON public.orders
FOR UPDATE TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.stalls
        WHERE stalls.id = orders.stall_id
          AND stalls.seller_id = auth.uid()
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.stalls
        WHERE stalls.id = orders.stall_id
          AND stalls.seller_id = auth.uid()
    )
);


-- =========================================
-- 5. ORDER ITEMS
-- =========================================

CREATE POLICY "Buyers and sellers can view related order items"
ON public.order_items
FOR SELECT TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.orders
        JOIN public.stalls
          ON stalls.id = orders.stall_id
        WHERE orders.id = order_items.order_id
          AND (
              orders.buyer_id = auth.uid()
              OR stalls.seller_id = auth.uid()
          )
    )
);

CREATE POLICY "Buyers can insert own order items"
ON public.order_items
FOR INSERT TO authenticated
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.orders
        WHERE orders.id = order_items.order_id
          AND orders.buyer_id = auth.uid()
    )
);


-- =========================================
-- 6. NOTIFICATIONS
-- =========================================

CREATE POLICY "Users can view own notifications"
ON public.notifications
FOR SELECT TO authenticated
USING (user_id = auth.uid());

CREATE POLICY "Users can update own notifications"
ON public.notifications
FOR UPDATE TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

CREATE POLICY "Users can delete own notifications"
ON public.notifications
FOR DELETE TO authenticated
USING (user_id = auth.uid());


-- =========================================
-- 7. TRANSACTIONS
-- =========================================

CREATE POLICY "Buyers and sellers can view related transactions"
ON public.transactions
FOR SELECT TO authenticated
USING (
    buyer_id = auth.uid()
    OR EXISTS (
        SELECT 1
        FROM public.orders
        JOIN public.stalls
          ON stalls.id = orders.stall_id
        WHERE orders.id = transactions.order_id
          AND stalls.seller_id = auth.uid()
    )
);


-- =========================================
-- 8. FAVOURITES
-- =========================================

CREATE POLICY "Buyers can view own favourites"
ON public.favourites
FOR SELECT TO authenticated
USING (buyer_id = auth.uid());

CREATE POLICY "Buyers can add own favourites"
ON public.favourites
FOR INSERT TO authenticated
WITH CHECK (buyer_id = auth.uid());

CREATE POLICY "Buyers can delete own favourites"
ON public.favourites
FOR DELETE TO authenticated
USING (buyer_id = auth.uid());
