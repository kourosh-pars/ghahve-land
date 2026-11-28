--
-- PostgreSQL database dump
--


-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.12

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--



--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--



--
-- Name: handle_new_user(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.handle_new_user() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, new.raw_user_meta_data ->> 'full_name')
  on conflict (id) do nothing;
  return new;
end;
$$;


--
-- Name: is_admin(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.is_admin() RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  select exists (select 1 from public.profiles where id = auth.uid() and is_admin);
$$;


--
-- Name: log_order_status(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.log_order_status() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
  if tg_op = 'INSERT' then
    new.status_history := jsonb_build_array(
      jsonb_build_object('status', new.status, 'at', coalesce(new.created_at, now()))
    );
  elsif new.status is distinct from old.status then
    new.status_history := coalesce(old.status_history, '[]'::jsonb)
      || jsonb_build_array(
        jsonb_build_object('status', new.status, 'at', now())
      );
  end if;
  return new;
end;
$$;


--
-- Name: mark_order_paid(text, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.mark_order_paid(p_authority text, p_ref_id text) RETURNS boolean
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  v_order_id uuid;
  v_item record;
begin
  select id into v_order_id
    from public.orders
   where authority = p_authority and status = 'pending_payment'
   for update;

  if v_order_id is null then
    return false;
  end if;

  update public.orders
     set status = 'paid', ref_id = p_ref_id
   where id = v_order_id;

  for v_item in
    select product_id, qty
      from public.order_items
     where order_id = v_order_id
  loop
    update public.products
       set stock = greatest(0, stock - v_item.qty)
     where id = v_item.product_id;
  end loop;

  return true;
end;
$$;


--
-- Name: refresh_product_rating(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.refresh_product_rating() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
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


--
-- Name: sync_product_brand_name(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.sync_product_brand_name() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
  update public.products
     set brand = new.name
   where brand_slug in (new.slug, old.slug);
  return new;
end;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: brands; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.brands (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    slug text NOT NULL,
    logo_url text,
    description text DEFAULT ''::text NOT NULL,
    website text,
    sort integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: cart_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cart_items (
    id bigint NOT NULL,
    user_id uuid NOT NULL,
    product_id uuid NOT NULL,
    weight_g integer NOT NULL,
    qty integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT cart_items_qty_check CHECK (((qty > 0) AND (qty <= 99)))
);


--
-- Name: cart_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.cart_items ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.cart_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    slug text NOT NULL,
    icon text DEFAULT '☕'::text NOT NULL,
    sort integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: contact_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.contact_messages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    email text,
    phone text,
    subject text DEFAULT ''::text NOT NULL,
    body text NOT NULL,
    is_read boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_items (
    id bigint NOT NULL,
    order_id uuid NOT NULL,
    product_id uuid,
    name text NOT NULL,
    weight_g integer NOT NULL,
    qty integer NOT NULL,
    unit_price integer NOT NULL,
    line_total integer NOT NULL,
    CONSTRAINT order_items_qty_check CHECK ((qty > 0))
);


--
-- Name: order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.order_items ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.order_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    status text DEFAULT 'pending_payment'::text NOT NULL,
    total_amount integer DEFAULT 0 NOT NULL,
    shipping_fee integer DEFAULT 0 NOT NULL,
    payable_amount integer DEFAULT 0 NOT NULL,
    authority text,
    ref_id text,
    address jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    status_history jsonb DEFAULT '[]'::jsonb NOT NULL
);


--
-- Name: product_tags; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_tags (
    product_id uuid NOT NULL,
    tag_id uuid NOT NULL
);


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    slug text NOT NULL,
    name text NOT NULL,
    name_en text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    origin text DEFAULT ''::text NOT NULL,
    roast text DEFAULT 'متوسط'::text NOT NULL,
    process text,
    flavor_notes text[] DEFAULT '{}'::text[] NOT NULL,
    prices jsonb DEFAULT '[]'::jsonb NOT NULL,
    stock integer DEFAULT 0 NOT NULL,
    is_new boolean DEFAULT false NOT NULL,
    is_bestseller boolean DEFAULT false NOT NULL,
    category_id uuid,
    images text[] DEFAULT '{}'::text[] NOT NULL,
    avg_rating numeric(2,1) DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    brand text DEFAULT 'قهوه‌لند'::text NOT NULL,
    brand_slug text DEFAULT 'ghahveland'::text NOT NULL,
    CONSTRAINT products_prices_array CHECK ((jsonb_typeof(prices) = 'array'::text))
);


--
-- Name: profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profiles (
    id uuid NOT NULL,
    full_name text,
    phone text,
    is_admin boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reviews (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    product_id uuid NOT NULL,
    user_id uuid NOT NULL,
    rating integer NOT NULL,
    comment text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT reviews_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


--
-- Name: tags; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tags (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    slug text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: brands brands_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands
    ADD CONSTRAINT brands_pkey PRIMARY KEY (id);


--
-- Name: brands brands_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands
    ADD CONSTRAINT brands_slug_key UNIQUE (slug);


--
-- Name: cart_items cart_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_pkey PRIMARY KEY (id);


--
-- Name: cart_items cart_items_user_id_product_id_weight_g_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_user_id_product_id_weight_g_key UNIQUE (user_id, product_id, weight_g);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: categories categories_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_slug_key UNIQUE (slug);


--
-- Name: contact_messages contact_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.contact_messages
    ADD CONSTRAINT contact_messages_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: orders orders_authority_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_authority_key UNIQUE (authority);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: product_tags product_tags_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_tags
    ADD CONSTRAINT product_tags_pkey PRIMARY KEY (product_id, tag_id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: products products_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_key UNIQUE (slug);


--
-- Name: profiles profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_pkey PRIMARY KEY (id);


--
-- Name: reviews reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_pkey PRIMARY KEY (id);


--
-- Name: reviews reviews_product_id_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_product_id_user_id_key UNIQUE (product_id, user_id);


--
-- Name: tags tags_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tags
    ADD CONSTRAINT tags_pkey PRIMARY KEY (id);


--
-- Name: tags tags_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tags
    ADD CONSTRAINT tags_slug_key UNIQUE (slug);


--
-- Name: brands_sort_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX brands_sort_idx ON public.brands USING btree (sort);


--
-- Name: order_items_order_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX order_items_order_idx ON public.order_items USING btree (order_id);


--
-- Name: orders_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_status_idx ON public.orders USING btree (status);


--
-- Name: orders_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_user_idx ON public.orders USING btree (user_id, created_at DESC);


--
-- Name: products_brand_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_brand_idx ON public.products USING btree (brand_slug);


--
-- Name: products_category_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_category_idx ON public.products USING btree (category_id);


--
-- Name: products_name_en_trgm; Type: INDEX; Schema: public; Owner: -
--



--
-- Name: products_name_trgm; Type: INDEX; Schema: public; Owner: -
--



--
-- Name: products_prices_gin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX products_prices_gin ON public.products USING gin (prices jsonb_path_ops);


--
-- Name: reviews_product_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX reviews_product_idx ON public.reviews USING btree (product_id);


--
-- Name: brands brands_sync_product_name; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER brands_sync_product_name AFTER UPDATE OF name, slug ON public.brands FOR EACH ROW EXECUTE FUNCTION public.sync_product_brand_name();


--
-- Name: orders orders_log_status; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER orders_log_status BEFORE INSERT OR UPDATE OF status ON public.orders FOR EACH ROW EXECUTE FUNCTION public.log_order_status();


--
-- Name: reviews reviews_rating_sync; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER reviews_rating_sync AFTER INSERT OR DELETE OR UPDATE ON public.reviews FOR EACH ROW EXECUTE FUNCTION public.refresh_product_rating();


--
-- Name: cart_items cart_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: cart_items cart_items_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: order_items order_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: orders orders_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: product_tags product_tags_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_tags
    ADD CONSTRAINT product_tags_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: product_tags product_tags_tag_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_tags
    ADD CONSTRAINT product_tags_tag_id_fkey FOREIGN KEY (tag_id) REFERENCES public.tags(id) ON DELETE CASCADE;


--
-- Name: products products_brand_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_brand_fk FOREIGN KEY (brand_slug) REFERENCES public.brands(slug) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: products products_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id) ON DELETE SET NULL;


--
-- Name: profiles profiles_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: reviews reviews_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: reviews reviews_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: reviews reviews_user_profile_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_user_profile_fk FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;


--
-- Name: brands; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.brands ENABLE ROW LEVEL SECURITY;

--
-- Name: brands brands admin write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "brands admin write" ON public.brands USING (public.is_admin()) WITH CHECK (public.is_admin());


--
-- Name: brands brands public read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "brands public read" ON public.brands FOR SELECT USING (true);


--
-- Name: cart_items cart owner delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "cart owner delete" ON public.cart_items FOR DELETE USING ((auth.uid() = user_id));


--
-- Name: cart_items cart owner insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "cart owner insert" ON public.cart_items FOR INSERT WITH CHECK ((auth.uid() = user_id));


--
-- Name: cart_items cart owner select; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "cart owner select" ON public.cart_items FOR SELECT USING ((auth.uid() = user_id));


--
-- Name: cart_items cart owner update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "cart owner update" ON public.cart_items FOR UPDATE USING ((auth.uid() = user_id)) WITH CHECK ((auth.uid() = user_id));


--
-- Name: cart_items; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cart_items ENABLE ROW LEVEL SECURITY;

--
-- Name: categories; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

--
-- Name: categories categories admin write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "categories admin write" ON public.categories USING (public.is_admin()) WITH CHECK (public.is_admin());


--
-- Name: categories categories public read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "categories public read" ON public.categories FOR SELECT USING (true);


--
-- Name: contact_messages contact insert anon; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "contact insert anon" ON public.contact_messages FOR INSERT WITH CHECK (true);


--
-- Name: contact_messages contact select admin; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "contact select admin" ON public.contact_messages FOR SELECT USING (public.is_admin());


--
-- Name: contact_messages; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.contact_messages ENABLE ROW LEVEL SECURITY;

--
-- Name: order_items; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;

--
-- Name: order_items order_items insert admin; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "order_items insert admin" ON public.order_items FOR INSERT WITH CHECK (public.is_admin());


--
-- Name: order_items order_items select via order; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "order_items select via order" ON public.order_items FOR SELECT USING ((public.is_admin() OR (EXISTS ( SELECT 1
   FROM public.orders o
  WHERE ((o.id = order_items.order_id) AND (o.user_id = auth.uid()))))));


--
-- Name: orders; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;

--
-- Name: orders orders insert own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "orders insert own" ON public.orders FOR INSERT WITH CHECK ((auth.uid() = user_id));


--
-- Name: orders orders select own or admin; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "orders select own or admin" ON public.orders FOR SELECT USING (((auth.uid() = user_id) OR public.is_admin()));


--
-- Name: orders orders update admin; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "orders update admin" ON public.orders FOR UPDATE USING (public.is_admin()) WITH CHECK (public.is_admin());


--
-- Name: product_tags; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.product_tags ENABLE ROW LEVEL SECURITY;

--
-- Name: product_tags product_tags admin write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "product_tags admin write" ON public.product_tags USING (public.is_admin()) WITH CHECK (public.is_admin());


--
-- Name: product_tags product_tags public read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "product_tags public read" ON public.product_tags FOR SELECT USING (true);


--
-- Name: products; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

--
-- Name: products products admin write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "products admin write" ON public.products USING (public.is_admin()) WITH CHECK (public.is_admin());


--
-- Name: products products public read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "products public read" ON public.products FOR SELECT USING (true);


--
-- Name: profiles; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

--
-- Name: profiles profiles insert own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "profiles insert own" ON public.profiles FOR INSERT WITH CHECK ((auth.uid() = id));


--
-- Name: profiles profiles select own or admin; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "profiles select own or admin" ON public.profiles FOR SELECT USING (((auth.uid() = id) OR public.is_admin()));


--
-- Name: profiles profiles update own or admin; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "profiles update own or admin" ON public.profiles FOR UPDATE USING (((auth.uid() = id) OR public.is_admin())) WITH CHECK (((auth.uid() = id) OR public.is_admin()));


--
-- Name: reviews; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

--
-- Name: reviews reviews delete own or admin; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "reviews delete own or admin" ON public.reviews FOR DELETE USING (((auth.uid() = user_id) OR public.is_admin()));


--
-- Name: reviews reviews insert own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "reviews insert own" ON public.reviews FOR INSERT WITH CHECK ((auth.uid() = user_id));


--
-- Name: reviews reviews public read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "reviews public read" ON public.reviews FOR SELECT USING (true);


--
-- Name: reviews reviews update own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "reviews update own" ON public.reviews FOR UPDATE USING ((auth.uid() = user_id)) WITH CHECK ((auth.uid() = user_id));


--
-- Name: tags; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.tags ENABLE ROW LEVEL SECURITY;

--
-- Name: tags tags admin write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "tags admin write" ON public.tags USING (public.is_admin()) WITH CHECK (public.is_admin());


--
-- Name: tags tags public read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "tags public read" ON public.tags FOR SELECT USING (true);


--
-- PostgreSQL database dump complete
--


-- ===========================================================================
--  Recent additions (mirrors 20261128000012_site_content.sql and
--  20261128000013_tickets.sql) so this schema dump matches the app code.
-- ===========================================================================
========================================================================
--  GhahveLand — incremental migration #2 (site_content + support tickets)
--
--  Use this file when your cloud project ALREADY has the first import
--  (`ghahveland_full.sql` or `01/02/03_*.sql`). It adds only what is new and
--  is fully idempotent: running it twice is harmless.
--
--  It mirrors the local migrations:
--    20261128000012_site_content.sql
--    20261128000013_tickets.sql
--
--  HOW TO RUN
--    Option A: supabase CLI
--        supabase link --project-ref <your-ref>
--        supabase db push                 # applies the pending migrations
--    Option B: psql
--        psql "$CLOUD_DB_URL" -v ON_ERROR_STOP=1 -f supabase/export/04_new_changes.sql
--    Option C: Dashboard → SQL Editor → paste this whole file → Run
--
--  What it adds
--    1. public.site_content          — editable hero/about/FAQ/contact copy
--    2. contact_messages ticket cols  — status / reply / replied_at / updated_at
--    3. public.submit_ticket(...)     — anon-safe RPC that returns a tracking id
-- ===========================================================================

begin;

-- ---------------------------------------------------------------------------
--  1) Editable page copy (hero, about, FAQ, contact) — admin panel → متن‌ها
-- ---------------------------------------------------------------------------
create table if not exists public.site_content (
  key text primary key,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.site_content enable row level security;

drop policy if exists "site content public read" on public.site_content;
create policy "site content public read" on public.site_content
  for select using (true);

drop policy if exists "site content admin write" on public.site_content;
create policy "site content admin write" on public.site_content
  for all using (public.is_admin()) with check (public.is_admin());

-- PostgREST needs table privileges in addition to the policies above.
grant all on public.site_content to anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
--  2) contact_messages becomes a ticket table
-- ---------------------------------------------------------------------------
alter table public.contact_messages
  add column if not exists status text not null default 'open',
  add column if not exists reply text,
  add column if not exists replied_at timestamptz,
  add column if not exists updated_at timestamptz not null default now();

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'contact_messages_status_check'
  ) then
    alter table public.contact_messages
      add constraint contact_messages_status_check
      check (status in ('open', 'answered', 'closed'));
  end if;
end $$;

create index if not exists contact_messages_status_idx
  on public.contact_messages (status, created_at desc);

drop policy if exists "contact update admin" on public.contact_messages;
create policy "contact update admin" on public.contact_messages
  for update using (public.is_admin()) with check (public.is_admin());

drop policy if exists "contact delete admin" on public.contact_messages;
create policy "contact delete admin" on public.contact_messages
  for delete using (public.is_admin());

-- ---------------------------------------------------------------------------
--  3) Public RPC used by the contact page: creates the ticket and returns its
--     id so the visitor gets a tracking code (anon cannot select rows back).
-- ---------------------------------------------------------------------------
create or replace function public.submit_ticket(
  p_name text,
  p_email text,
  p_phone text,
  p_subject text,
  p_body text
)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id uuid;
begin
  if coalesce(trim(p_name), '') = '' or coalesce(trim(p_body), '') = '' then
    raise exception 'name and body are required';
  end if;

  insert into public.contact_messages (name, email, phone, subject, body)
  values (
    trim(p_name),
    nullif(trim(coalesce(p_email, '')), ''),
    nullif(trim(coalesce(p_phone, '')), ''),
    coalesce(nullif(trim(coalesce(p_subject, '')), ''), 'سایر'),
    trim(p_body)
  )
  returning id into v_id;

  return v_id::text;
end;
$$;

grant execute on function public.submit_ticket(text, text, text, text, text)
  to anon, authenticated, service_role;

