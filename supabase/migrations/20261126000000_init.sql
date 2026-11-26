-- GhahveLand initial schema
-- =====================================================

create extension if not exists pg_trgm;

-- -----------------------------------------------------
-- Categories
-- -----------------------------------------------------
create table public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  icon text not null default '☕',
  sort int not null default 0,
  created_at timestamptz not null default now()
);

-- -----------------------------------------------------
-- Profiles (1:1 with auth.users)
-- -----------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text,
  phone text,
  is_admin boolean not null default false,
  created_at timestamptz not null default now()
);

-- -----------------------------------------------------
-- Products (coffee beans)
-- -----------------------------------------------------
create table public.products (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  name_en text not null,
  description text not null default '',
  origin text not null default '',
  roast text not null default 'متوسط',
  process text,
  flavor_notes text[] not null default '{}',
  prices jsonb not null default '[]'::jsonb, -- [{weight_g, price}] prices in Toman
  stock int not null default 0,
  is_new boolean not null default false,
  is_bestseller boolean not null default false,
  category_id uuid references public.categories (id) on delete set null,
  images text[] not null default '{}',
  avg_rating numeric(2, 1) not null default 0,
  created_at timestamptz not null default now(),
  constraint products_prices_array check (jsonb_typeof(prices) = 'array'),
  constraint products_images_array check (jsonb_typeof(images) = 'array'),
  constraint products_notes_array check (jsonb_typeof(flavor_notes) = 'array')
);

create index products_name_trgm on public.products using gin (name gin_trgm_ops);
create index products_name_en_trgm on public.products using gin (name_en gin_trgm_ops);
create index products_category_idx on public.products (category_id);

-- -----------------------------------------------------
-- Cart items (persisted cart for signed-in users)
-- -----------------------------------------------------
create table public.cart_items (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  product_id uuid not null references public.products (id) on delete cascade,
  weight_g int not null,
  qty int not null default 1 check (qty > 0 and qty <= 99),
  created_at timestamptz not null default now(),
  unique (user_id, product_id, weight_g)
);

-- -----------------------------------------------------
-- Orders
-- -----------------------------------------------------
create table public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  status text not null default 'pending_payment',
  total_amount int not null default 0,   -- items subtotal (Toman)
  shipping_fee int not null default 0,
  payable_amount int not null default 0,
  authority text unique,                 -- Zarinpal authority
  ref_id text,                           -- Zarinpal ref_id
  address jsonb not null default '{}'::jsonb, -- {full_name, phone, province, city, address, postal_code}
  created_at timestamptz not null default now()
);

create index orders_user_idx on public.orders (user_id, created_at desc);

-- -----------------------------------------------------
-- Order items (price snapshots)
-- -----------------------------------------------------
create table public.order_items (
  id bigint generated always as identity primary key,
  order_id uuid not null references public.orders (id) on delete cascade,
  product_id uuid references public.products (id) on delete set null,
  name text not null,
  weight_g int not null,
  qty int not null check (qty > 0),
  unit_price int not null,
  line_total int not null
);

create index order_items_order_idx on public.order_items (order_id);

-- -----------------------------------------------------
-- Reviews
-- -----------------------------------------------------
create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  rating int not null check (rating between 1 and 5),
  comment text,
  created_at timestamptz not null default now(),
  unique (product_id, user_id)
);

create index reviews_product_idx on public.reviews (product_id);

-- -----------------------------------------------------
-- Contact messages
-- -----------------------------------------------------
create table public.contact_messages (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text,
  phone text,
  subject text not null default '',
  body text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

-- =====================================================
-- Functions & Triggers
-- =====================================================

-- Create a profile automatically on signup
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, new.raw_user_meta_data ->> 'full_name')
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Keep products.avg_rating in sync with reviews
create or replace function public.refresh_product_rating()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_product_id uuid := coalesce(new.product_id, old.product_id);
begin
  update public.products
     set avg_rating = coalesce(
       (select round(avg(rating)::numeric, 1) from public.reviews where product_id = v_product_id),
       0)
   where id = v_product_id;
  return coalesce(new, old);
end;
$$;

create trigger reviews_rating_sync
  after insert or update or delete on public.reviews
  for each row execute procedure public.refresh_product_rating();

-- Admin check helper used by RLS policies
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.profiles where id = auth.uid() and is_admin);
$$;

-- =====================================================
-- Row Level Security
-- =====================================================

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.cart_items enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.reviews enable row level security;
alter table public.contact_messages enable row level security;

-- profiles
create policy "profiles select own or admin"
  on public.profiles for select
  using (auth.uid() = id or public.is_admin());
create policy "profiles update own or admin"
  on public.profiles for update
  using (auth.uid() = id or public.is_admin())
  with check (auth.uid() = id or public.is_admin());
create policy "profiles insert own"
  on public.profiles for insert
  with check (auth.uid() = id);

-- categories: public read, admin write
create policy "categories public read" on public.categories for select using (true);
create policy "categories admin write" on public.categories for all
  using (public.is_admin()) with check (public.is_admin());

-- products: public read, admin write
create policy "products public read" on public.products for select using (true);
create policy "products admin write" on public.products for all
  using (public.is_admin()) with check (public.is_admin());

-- cart_items: owner only
create policy "cart owner select" on public.cart_items for select using (auth.uid() = user_id);
create policy "cart owner insert" on public.cart_items for insert with check (auth.uid() = user_id);
create policy "cart owner update" on public.cart_items for update
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "cart owner delete" on public.cart_items for delete using (auth.uid() = user_id);

-- orders
create policy "orders select own or admin"
  on public.orders for select
  using (auth.uid() = user_id or public.is_admin());
create policy "orders insert own"
  on public.orders for insert with check (auth.uid() = user_id);
create policy "orders update admin"
  on public.orders for update
  using (public.is_admin()) with check (public.is_admin());

-- order_items
create policy "order_items select via order"
  on public.order_items for select
  using (
    public.is_admin()
    or exists (
      select 1 from public.orders o
      where o.id = order_id and o.user_id = auth.uid()
    )
  );
create policy "order_items insert admin"
  on public.order_items for insert with check (public.is_admin());

-- reviews: public read, authenticated write own
create policy "reviews public read" on public.reviews for select using (true);
create policy "reviews insert own" on public.reviews for insert with check (auth.uid() = user_id);
create policy "reviews update own" on public.reviews for update
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "reviews delete own or admin" on public.reviews for delete
  using (auth.uid() = user_id or public.is_admin());

-- contact messages
create policy "contact insert anon" on public.contact_messages for insert with check (true);
create policy "contact select admin" on public.contact_messages for select using (public.is_admin());

-- =====================================================
-- Storage bucket for product images
-- =====================================================
insert into storage.buckets (id, name, public)
values ('products', 'products', true)
on conflict (id) do nothing;

create policy "products bucket public read"
  on storage.objects for select using (bucket_id = 'products');
create policy "products bucket admin insert"
  on storage.objects for insert with check (bucket_id = 'products' and public.is_admin());
create policy "products bucket admin update"
  on storage.objects for update using (bucket_id = 'products' and public.is_admin());
create policy "products bucket admin delete"
  on storage.objects for delete using (bucket_id = 'products' and public.is_admin());
