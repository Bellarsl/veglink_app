
-- =========================================
-- VEGLINK DATABASE SCHEMA
-- Backend: Supabase PostgreSQL
-- =========================================

CREATE TABLE public.profiles (
    id uuid PRIMARY KEY,
    full_name text,
    email text,
    role text NOT NULL,
    language text NOT NULL DEFAULT 'en',
    created_at timestamptz,
    phone text,
    ssm text
);

CREATE TABLE public.stalls (
    id uuid PRIMARY KEY,
    seller_id uuid NOT NULL REFERENCES public.profiles(id),
    stall_name text NOT NULL,
    stall_number text,
    row_section text,
    market_name text,
    location_description text,
    opening_hours text,
    is_active boolean,
    created_at timestamptz,
    updated_at timestamptz
);

CREATE TABLE public.products (
    id uuid PRIMARY KEY,
    stall_id uuid NOT NULL REFERENCES public.stalls(id),
    product_name text NOT NULL,
    category text,
    price numeric NOT NULL,
    unit text NOT NULL,
    quantity numeric NOT NULL,
    description text,
    image_url text,
    is_available boolean,
    created_at timestamptz,
    updated_at timestamptz
);

CREATE TABLE public.orders (
    id uuid PRIMARY KEY,
    buyer_id uuid NOT NULL REFERENCES public.profiles(id),
    stall_id uuid NOT NULL REFERENCES public.stalls(id),
    total_amount numeric NOT NULL,
    total_quantity numeric NOT NULL,
    payment_method text,
    status text NOT NULL,
    created_at timestamptz,
    updated_at timestamptz
);

CREATE TABLE public.order_items (
    id uuid NOT NULL,
    order_id uuid NOT NULL REFERENCES public.orders(id),
    product_id uuid NOT NULL REFERENCES public.products(id),
    quantity numeric NOT NULL,
    unit_price numeric NOT NULL,
    subtotal numeric NOT NULL,
    created_at timestamptz
);

CREATE TABLE public.notifications (
    id uuid NOT NULL,
    user_id uuid NOT NULL REFERENCES public.profiles(id),
    order_id uuid REFERENCES public.orders(id),
    title text NOT NULL,
    message text NOT NULL,
    is_read boolean NOT NULL,
    created_at timestamptz
);

CREATE TABLE public.transactions (
    id uuid PRIMARY KEY,
    order_id uuid NOT NULL REFERENCES public.orders(id),
    buyer_id uuid NOT NULL REFERENCES public.profiles(id),
    payment_method text,
    amount numeric NOT NULL,
    payment_status text NOT NULL,
    created_at timestamptz
);

CREATE TABLE public.favourites (
    id uuid PRIMARY KEY,
    buyer_id uuid NOT NULL REFERENCES public.profiles(id),
    product_id uuid NOT NULL REFERENCES public.products(id),
    created_at timestamptz
);
