-- ===========================================================================
--  GhahveLand — full database export (schema + catalog)
--  Source: self-hosted Supabase (PostgreSQL 17) → Supabase Cloud
--
--  ✅ SQL-Editor friendly: all data is plain INSERT statements (no COPY ... FROM
--     stdin blocks), so it can be pasted into Supabase Dashboard → SQL Editor
--     or run with psql.
--
--  ⚠️  This script DROPS and recreates the app's tables in `public`, so it can
--     always be re-run safely after a failed attempt. Do not run it on a
--     database that already holds data you want to keep.
--
--  HOW TO IMPORT
--    Option A (recommended): apply the migrations instead
--        supabase link --project-ref <your-ref>
--        supabase db push
--
--    Option B: run this file against the cloud database
--        psql "$CLOUD_DB_URL" -v ON_ERROR_STOP=1 -f supabase/export/ghahveland_full.sql
--      or paste it into Dashboard → SQL Editor (run it in 2–3 parts if the
--      editor times out: schema part, then data part).
--
--  After importing, create your admin user in Authentication → Users, then:
--      update public.profiles set is_admin = true where id = '<user-uuid>';
--
--  NOT included: auth users/passwords, storage objects (files), and any
--  user-owned rows (see 03_user_data_optional.sql if you really need them).
-- ===========================================================================

begin;
-- ---------------------------------------------------------------------------
--  Re-runnable reset: remove the app objects if a previous attempt left them
-- ---------------------------------------------------------------------------
drop trigger if exists on_auth_user_created on auth.users;

drop table if exists public.order_items cascade;
drop table if exists public.orders cascade;
drop table if exists public.cart_items cascade;
drop table if exists public.reviews cascade;
drop table if exists public.product_tags cascade;
drop table if exists public.products cascade;
drop table if exists public.tags cascade;
drop table if exists public.categories cascade;
drop table if exists public.brands cascade;
drop table if exists public.profiles cascade;
drop table if exists public.contact_messages cascade;
drop table if exists public.site_content cascade;

drop function if exists public.submit_ticket(text, text, text, text, text) cascade;
drop function if exists public.sync_product_brand_name() cascade;
drop function if exists public.refresh_product_rating() cascade;
drop function if exists public.log_order_status() cascade;
drop function if exists public.mark_order_paid(text, text) cascade;
drop function if exists public.is_admin() cascade;
drop function if exists public.handle_new_user() cascade;

-- pg_trgm is required by the Persian search indexes. Install it wherever it
-- is not already enabled (Supabase keeps extensions in the `extensions`
-- schema by convention).
do $$
begin
  if not exists (select 1 from pg_extension where extname = 'pg_trgm') then
    create extension pg_trgm with schema extensions;
  end if;
end $$;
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
--  Post-schema additions that are not part of the public-schema dump
-- ===========================================================================
set search_path = public, extensions;

-- 1) Trigram indexes for Persian product search (pg_trgm was ensured above)
create index if not exists products_name_trgm
  on public.products using gin (name gin_trgm_ops);
create index if not exists products_name_en_trgm
  on public.products using gin (name_en gin_trgm_ops);

-- 2) Storage buckets + policies (product images & brand logos)
insert into storage.buckets (id, name, public)
values ('products', 'products', true), ('brands', 'brands', true)
on conflict (id) do update set public = excluded.public;

drop policy if exists "products bucket public read" on storage.objects;
create policy "products bucket public read"
  on storage.objects for select using (bucket_id = 'products');

drop policy if exists "products bucket admin insert" on storage.objects;
create policy "products bucket admin insert"
  on storage.objects for insert
  with check (bucket_id = 'products' and public.is_admin());

drop policy if exists "products bucket admin update" on storage.objects;
create policy "products bucket admin update"
  on storage.objects for update
  using (bucket_id = 'products' and public.is_admin());

drop policy if exists "products bucket admin delete" on storage.objects;
create policy "products bucket admin delete"
  on storage.objects for delete
  using (bucket_id = 'products' and public.is_admin());

drop policy if exists "brands bucket public read" on storage.objects;
create policy "brands bucket public read"
  on storage.objects for select using (bucket_id = 'brands');

drop policy if exists "brands bucket admin insert" on storage.objects;
create policy "brands bucket admin insert"
  on storage.objects for insert
  with check (bucket_id = 'brands' and public.is_admin());

drop policy if exists "brands bucket admin update" on storage.objects;
create policy "brands bucket admin update"
  on storage.objects for update
  using (bucket_id = 'brands' and public.is_admin());

drop policy if exists "brands bucket admin delete" on storage.objects;
create policy "brands bucket admin delete"
  on storage.objects for delete
  using (bucket_id = 'brands' and public.is_admin());

-- 3) Create a profile row for every new signup (trigger sits on auth.users,
--    which a public-schema dump cannot carry)
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 4) The grants Supabase normally provisions for PostgREST.
--    Row Level Security is still what actually guards the data.
grant usage on schema public to anon, authenticated, service_role;
grant all on all tables in schema public to anon, authenticated, service_role;
grant all on all sequences in schema public to anon, authenticated, service_role;
grant all on all functions in schema public to anon, authenticated, service_role;
alter default privileges in schema public
  grant all on tables to anon, authenticated, service_role;
alter default privileges in schema public
  grant all on sequences to anon, authenticated, service_role;
alter default privileges in schema public
  grant all on functions to anon, authenticated, service_role;

-- ===========================================================================
--  Catalog data (categories, tags, brands, 122 products) — plain INSERTs
-- ===========================================================================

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
-- Data for Name: brands; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.brands VALUES ('9d9e45c0-8c71-4f7a-9cf3-a806fe3e1387', 'بومبر', 'bomber', NULL, '', NULL, 0, '2026-11-28 08:24:23.072374+00');
INSERT INTO public.brands VALUES ('e772d3fc-bdcc-4ade-8224-ac6cb9e9f4b6', 'پولی کف', 'polykaf', NULL, '', NULL, 0, '2026-11-28 08:24:23.072374+00');
INSERT INTO public.brands VALUES ('dd878352-c7a3-4305-b045-2eea7b53cd6c', 'تادی', 'toddy', NULL, '', NULL, 0, '2026-11-28 08:24:23.072374+00');
INSERT INTO public.brands VALUES ('8283e46f-ca63-4835-bafa-7b8be52bf74c', 'گتر', 'geter', NULL, '', NULL, 0, '2026-11-28 08:24:23.072374+00');
INSERT INTO public.brands VALUES ('0a94285d-013a-4223-b820-f33758c1cb1a', 'لترا', 'letra', NULL, '', NULL, 0, '2026-11-28 08:24:23.072374+00');
INSERT INTO public.brands VALUES ('5b0166f0-a230-4ac7-b37a-217fab0b9e8f', 'رویال جازمین', 'royal-jasmine', NULL, '', NULL, 0, '2026-11-28 08:24:23.072374+00');
INSERT INTO public.brands VALUES ('8871e778-0f24-42e5-a4ea-8f575c2a942e', 'فلو', 'fellow', NULL, '', NULL, 0, '2026-11-28 08:24:23.072374+00');
INSERT INTO public.brands VALUES ('1a869d44-9a0b-4bb3-9f79-c5493fc4f025', 'موکارابیا', 'mokarabia', NULL, '', NULL, 0, '2026-11-28 08:24:23.072374+00');
INSERT INTO public.brands VALUES ('fbc810fb-87f5-4a46-bd13-7c0fbc56078a', 'مومنتی', 'momentee', NULL, '', NULL, 0, '2026-11-28 08:24:23.072374+00');
INSERT INTO public.brands VALUES ('a82b2288-51c8-4745-a915-85f6a8a2ca75', 'پیرکس', 'pyrex', NULL, '', NULL, 0, '2026-11-28 08:24:23.072374+00');
INSERT INTO public.brands VALUES ('ba6779b1-b8f8-4bfc-8fdd-364b0990f1f3', 'تام کینز', 'tam-kinz', NULL, '', NULL, 0, '2026-11-28 08:24:23.072374+00');
INSERT INTO public.brands VALUES ('d49d3a10-1f59-4dff-8ca4-fe131a54af6a', 'پرشین برکفست', 'persian-breakfast', NULL, '', NULL, 0, '2026-11-28 08:24:23.072374+00');
INSERT INTO public.brands VALUES ('6afdd195-e09b-472e-86b3-4bd8c3066fe2', 'کولی', 'koli', NULL, '', NULL, 0, '2026-11-28 08:24:23.072374+00');
INSERT INTO public.brands VALUES ('1685d638-c984-417b-b823-93fd4367a4ba', 'ارکو کافی', 'arco-coffee', NULL, '', NULL, 0, '2026-11-28 08:24:23.072374+00');
INSERT INTO public.brands VALUES ('c4c9607d-0cfe-4c88-a223-ccca22cb5df9', 'قهوه‌لند', 'ghahveland', NULL, 'رُست اختصاصی قهوه‌لند؛ ترکیب‌های خانگی با دانه‌های منتخب.', NULL, 0, '2026-11-28 08:24:23.072374+00');


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.categories VALUES ('6fccf1bd-1459-45d8-aa2b-57832177aa52', 'اسپشیالیتی', 'specialty', '✨', 1, '2026-11-27 13:50:11.546919+00');
INSERT INTO public.categories VALUES ('827cca48-1df7-4c3d-b9d3-5bff90c804e0', 'عربیکا', 'arabica', '🍒', 2, '2026-11-27 13:50:11.546919+00');
INSERT INTO public.categories VALUES ('f4d6631c-4014-451c-8ca0-974ead0d0cb5', 'روبوستا', 'robusta', '☕', 3, '2026-11-27 13:50:11.546919+00');
INSERT INTO public.categories VALUES ('388f58da-794e-491e-b837-d5dbac336b6b', 'ترکیبی', 'blends', '🎯', 4, '2026-11-27 13:50:11.546919+00');
INSERT INTO public.categories VALUES ('14f96c29-1445-4c6f-a786-29ea51540768', 'چای و دمنوش', 'tea', '🍵', 5, '2026-11-28 07:56:56.817018+00');
INSERT INTO public.categories VALUES ('b557c697-8931-4ab1-bd01-2f64bd8ba0ee', 'نوشیدنی فوری', 'instant', '🥤', 6, '2026-11-28 07:56:56.817018+00');
INSERT INTO public.categories VALUES ('4d34496b-2bda-4685-a1b6-9bd1166fb659', 'لوازم و ظروف', 'gear', '🥄', 7, '2026-11-28 07:56:56.817018+00');
INSERT INTO public.categories VALUES ('bd603c37-3e25-4060-80f6-10472b1a4ebe', 'شوینده و نظافت', 'care', '🧼', 8, '2026-11-28 07:56:56.817018+00');


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.products VALUES ('124c3913-8cf0-4b4d-95e6-7393c546ae26', 'arkv-kafy-1-2', 'ارکو کافی ۱*۲', 'arkv kafy 1 2', '## درباره این قهوه

ارکو کافی 1*2

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, 'b557c697-8931-4ab1-bd01-2f64bd8ba0ee', '{/images/imported/arkv-kafy-1-2-1.jpg,/images/imported/arkv-kafy-1-2-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'ارکو کافی', 'arco-coffee');
INSERT INTO public.products VALUES ('fe98af10-28bb-48b0-b624-0f85bf3cf6e1', 'kapvchynv-ltra-sadh-1-5-kylvgrm', 'کاپوچینو لترا ساده ۱.۵ کیلوگرم', 'kapvchynv ltra sadh 1 5 kylvgrm', '## درباره این قهوه

کاپوچینو لترا ساده 1. 5 کیلوگرم

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 24, false, false, 'b557c697-8931-4ab1-bd01-2f64bd8ba0ee', '{/images/imported/kapvchynv-ltra-sadh-1-5-kylvgrm-1.jpg,/images/imported/kapvchynv-ltra-sadh-1-5-kylvgrm-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'لترا', 'letra');
INSERT INTO public.products VALUES ('4608d0c8-bedd-4be9-a8fa-c2fe0bcf52a3', 'ghhvh-jk-v-danh-shramyz-70-rbvsta-30-arbyka', 'قهوه جک و دانه سحرآمیز ۷۰ ربوستا ۳۰ عربیکا', 'ghhvh jk v danh shramyz 70 rbvsta 30 arbyka', '## درباره این قهوه

اگر شما هم جزو آن دسته از افرادی هستید که علاقه زیادی به کافئین دارند و همچنان می خواهند بوی خوش قهوه عربیکا را استشمام کنند، ما به شما قهوه میکس جک و دانه سحرآمیز را معرفی می کنیم. این قهوه میکس شده حاوی ۷۰% قهوه ربوستا و ۳۰% قهوه عربیکا است. با نگهداری این قهوه در جای خشک و خنک عمر دانه های قهوه خود را افرایش خواهید داد.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 1789000, "weight_g": 1000}]', 25, false, true, '388f58da-794e-491e-b837-d5dbac336b6b', '{/images/imported/ghhvh-jk-v-danh-shramyz-70-rbvsta-30-arbyka-1.jpg,/images/imported/ghhvh-jk-v-danh-shramyz-70-rbvsta-30-arbyka-2.png}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('6b6f86dc-a39e-4be8-9e45-d0676e2c5bee', 'ghhvh-rapanzl-80arbyka-20-rbvsta', 'قهوه راپانزل ۸۰عربیکا ۲۰ ربوستا', 'ghhvh rapanzl 80arbyka 20 rbvsta', '## درباره این قهوه

قهوه راپانزل قهوه ۸۰عربیکا ۲۰ ربوستا ترکیبی از مناطق ( افریقا -اسیا و امریکای جنوبی ) برشته شده در کارخانه قهوه‌لند برای کسانی که قهوه را باطعم و عطر زیاد و کافین بیشتر نسبت به قهوه عربیکا میپسندند. این قهوه برای دم اوری با ماشین اسپرسو و فرنچ پرس و موکاپات مناسب میباشد. طعم‌یادی قهوه راپانزل؛ گرم، عمیق و دلنشین قهوه راپونزل انتخابی جذاب برای دوست‌داران قهوه‌هایی با طعم‌های گرم، کلاسیک و ماندگار است.

این قهوه با ترکیب هوشمندانه‌ی شکلات شیری، آجیل و ادویه‌های گرم، فنجانی متعادل و خوش‌ساخت ارائه می‌دهد که هم برای نوشیدن روزانه و هم برای لحظات آرام و تأمل‌برانگیز ایده‌آل است. نت‌های ابتدایی؛ شکلات شیری 🍫 در اولین برخورد، طعم شکلات شیری به‌وضوح احساس می‌شود؛ طعمی نرم، شیرین و دلپذیر که حس راحتی و رضایت را از همان جرعه‌ی اول به همراه دارد. این ویژگی باعث می‌شود قهوه راپونزل برای افرادی که قهوه‌های ملایم و شکلاتی را ترجیح می‌دهند، بسیار دوست‌داشتنی باشد.

نت‌های میانی؛ آجیل و عمق طعمی 🌰 پس از نت‌های شکلاتی، طعم آجیل به‌آرامی خود را نشان می‌دهد و ساختار قهوه را عمیق‌تر می‌کند. این نت آجیلی، نقش مهمی در ایجاد پس‌مزه‌ای قابل تشخیص و ماندگار دارد و باعث می‌شود فنجان قهوه شخصیتی منسجم و حرفه‌ای پیدا کند. نت‌های پایانی؛ ادویه‌های گرم و حس ماندگار 🌿 در انتهای طعم، ادویه‌های گرم ظاهر می‌شوند؛ یادآور دارچین ملایم یا ادویه‌های شیرین شرقی که بدون تندی آزاردهنده، گرما و پیچیدگی خاصی به قهوه می‌بخشند.

این نت‌ها باعث می‌شوند قهوه راپونزل حس گرم، صمیمی و آرامش‌بخشی در دهان باقی بگذارد. ویژگی‌های حسی قهوه راپونزل اسیدیته: متوسط و متعادل شیرینی: ملایم و طبیعی تنواری (Body): متوسط پس‌مزه: آج.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 2419000, "weight_g": 1000}]', 25, true, false, 'f4d6631c-4014-451c-8ca0-974ead0d0cb5', '{/images/imported/ghhvh-rapanzl-80arbyka-20-rbvsta-1.jpg,/images/imported/ghhvh-rapanzl-80arbyka-20-rbvsta-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('81dfda93-f254-4521-9ab5-29918c8cac6b', 'danh-ghhvh-mvka-mvkarabya-1-kylvgrm', 'دانه قهوه موکا موکارابیا - ۱ کیلوگرم', 'danh ghhvh mvka mvkarabya 1 kylvgrm', '## درباره این قهوه

دانه قهوه موکا موکارابیا - ۱ کیلوگرم

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 3000001, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-mvka-mvkarabya-1-kylvgrm-1.jpg,/images/imported/danh-ghhvh-mvka-mvkarabya-1-kylvgrm-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'موکارابیا', 'mokarabia');
INSERT INTO public.products VALUES ('e434a5a3-8458-4b6d-8871-9b0d750df835', 'ghhvh-250-grmy-jk-v-danh-shramyz-70-rbvsta-30-arbyka', 'قهوه ۲۵۰ گرمی جک و دانه سحرآمیز ۷۰ ربوستا ۳۰ عربیکا', 'ghhvh 250 grmy jk v danh shramyz 70 rbvsta 30 arbyka', '## درباره این قهوه

قهوه ۲۵۰ گرمی جک و دانه سحرآمیز قهوه میکس جک و دانه سحرآمیز، در وزن ۱ کیلوگرمی، حاوی ۷۰% قهوه ربوستا و ۳۰% قهوه ی پرطرفدار عربیکا ۷ خواص Arabica Coffee در اینجا به برخی از فواید این قهوه اشاره می کنیم. این دانه ها: سرشار از آنتی اکسیدان هستند. حاوی کافئین هستند که به شما کمک می کند تا بتوانید هوشیار و متمرکز بمانید.

کالری کمی دارند (بدون شیر یا شکر اضافه شده). حاوی مقادیر کمی ویتامین و مواد معدنی مانند نیاسین، منیزیم، ریبوفلاوین، منگنز و پتاسیم هستند. می توانند به شما کمک کند هیدراته بمانید.

گفته می شود زمانی که در محصولات مراقبت از پوست استفاده می شود نتایج مفیدی دارند (مرطوب کننده، صاف کننده، تغذیه کننده و رنگ کننده). آرامش بخش و خوشمزه هستند. دانه عربیکا را از کجا باید تهیه کنیم؟

دانه های این قهوه را می توانید به صورت میکس یا ۱۰۰% عربیکا از فروشگاه اینترنتی قهوه‌لند به راحتی خریداری کنید. برای کسب اطلاعات بیشتر درباره ی دانه های عربیکا و روش تشخیص آن ها، با کارشناسان ما در ارتباط باشید. سوالات خود را از ما بپرسید.

قهوه ربوستا چه طعمی دارد؟ قهوه ربوستا طعمی خاکی دارد و اغلب گفته می شود که طعمی تلخ، دانه مانند، با مزه بادام زمینی دارد که می تواند به کیفیت لوبیا و نحوه رست شدن آن ها بستگی داشته باشد. دانه های قهوه ربوستا حاوی کافئین بیشتر و قند کمتری نسبت به دانه های عربیکا هستند و بنابراین طعم قوی تر و تندتر از عربیکا دارند.

در سرزمین اسپرسو (ایتالیا)، ربوستای با کیفیت بالا به دلیل خامه و طعمی که به اسپرسو می‌افزاید مورد نظر اکثریت جامعه است. بنابراین اگر به دنبال یک خامه غلیظ خوب در اسپرسوی خود هستید، قهوه ربوستا با کیفیت بالا می تواند این کار را انجام دهد. چه مقدار کا.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۲۵۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 459000, "weight_g": 250}]', 25, true, false, '388f58da-794e-491e-b837-d5dbac336b6b', '{/images/imported/ghhvh-250-grmy-jk-v-danh-shramyz-70-rbvsta-30-arbyka-1.jpg,/images/imported/ghhvh-250-grmy-jk-v-danh-shramyz-70-rbvsta-30-arbyka-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('4609adcc-c83b-470b-8550-d0be7a5ca518', 'ghhvh-250-grmy-rapanzl-80arbyka-20-rbvsta', 'قهوه ۲۵۰ گرمی راپانزل ۸۰عربیکا ۲۰ ربوستا', 'ghhvh 250 grmy rapanzl 80arbyka 20 rbvsta', '## درباره این قهوه

قهوه ۲۵۰ گرمی راپانزل قهوه ۸۰عربیکا ۲۰ ربوستا ترکیبی از مناطق ( افریقا -اسیا و امریکای جنوبی ) برشته شده در کارخانه قهوه‌لند برای کسانی که قهوه را باطعم و عطر زیاد و کافین بیشتر نسبت به قهوه عربیکا میپسندند. این قهوه برای دم اوری با ماشین اسپرسو و فرنچ پرس و موکاپات مناسب میباشد. طعم‌یادی قهوه راپونزل؛ گرم، عمیق و دلنشین قهوه راپونزل انتخابی جذاب برای دوست‌داران قهوه‌هایی با طعم‌های گرم، کلاسیک و ماندگار است.

این قهوه با ترکیب هوشمندانه‌ی شکلات شیری، آجیل و ادویه‌های گرم، فنجانی متعادل و خوش‌ساخت ارائه می‌دهد که هم برای نوشیدن روزانه و هم برای لحظات آرام و تأمل‌برانگیز ایده‌آل است. نت‌های ابتدایی؛ شکلات شیری 🍫 در اولین برخورد، طعم شکلات شیری به‌وضوح احساس می‌شود؛ طعمی نرم، شیرین و دلپذیر که حس راحتی و رضایت را از همان جرعه‌ی اول به همراه دارد. این ویژگی باعث می‌شود قهوه راپونزل برای افرادی که قهوه‌های ملایم و شکلاتی را ترجیح می‌دهند، بسیار دوست‌داشتنی باشد.

نت‌های میانی؛ آجیل و عمق طعمی 🌰 پس از نت‌های شکلاتی، طعم آجیل به‌آرامی خود را نشان می‌دهد و ساختار قهوه را عمیق‌تر می‌کند. این نت آجیلی، نقش مهمی در ایجاد پس‌مزه‌ای قابل تشخیص و ماندگار دارد و باعث می‌شود فنجان قهوه شخصیتی منسجم و حرفه‌ای پیدا کند. نت‌های پایانی؛ ادویه‌های گرم و حس ماندگار 🌿 در انتهای طعم، ادویه‌های گرم ظاهر می‌شوند؛ یادآور دارچین ملایم یا ادویه‌های شیرین شرقی که بدون تندی آزاردهنده، گرما و پیچیدگی خاصی به قهوه می‌بخشند.

این نت‌ها باعث می‌شوند قهوه راپونزل حس گرم، صمیمی و آرامش‌بخشی در دهان باقی بگذارد. ویژگی‌های حسی قهوه راپونزل اسیدیته: متوسط و متعادل شیرینی: ملایم و طبیعی تنواری (Body): متوسط پس.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۲۵۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 619000, "weight_g": 250}]', 25, true, false, 'f4d6631c-4014-451c-8ca0-974ead0d0cb5', '{/images/imported/ghhvh-250-grmy-rapanzl-80arbyka-20-rbvsta-1.jpg,/images/imported/ghhvh-250-grmy-rapanzl-80arbyka-20-rbvsta-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('6345a8c3-7ab7-4c99-a712-168d5396cb57', 'dmnvsh-mvln-rvzh-mvmnty', 'دمنوش مولن روژ مومنتی', 'dmnvsh mvln rvzh mvmnty', '## درباره این قهوه

دمنوش مولن روژ مومنتی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '14f96c29-1445-4c6f-a786-29ea51540768', '{/images/imported/dmnvsh-mvln-rvzh-mvmnty-1.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'مومنتی', 'momentee');
INSERT INTO public.products VALUES ('c9e94439-8701-4011-88dd-d4fcfb4fda2e', 'chay-syah-prshyn-brkfst', 'چای سیاه پرشین برکفست', 'chay syah prshyn brkfst', '## درباره این قهوه

چای سیاه پرشین برکفست

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '14f96c29-1445-4c6f-a786-29ea51540768', '{/images/imported/chay-syah-prshyn-brkfst-1.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'پرشین برکفست', 'persian-breakfast');
INSERT INTO public.products VALUES ('0a5b7061-b05f-4aee-b31e-fc722abaaf47', 'travl-kafy-dv-drb', 'تراول کافی دو درب', 'travl kafy dv drb', '## درباره این قهوه

تراول کافی دو درب

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/travl-kafy-dv-drb-1.jpg,/images/imported/travl-kafy-dv-drb-2.png}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('6872c419-ea2d-4f92-beb9-2704a66544ba', 'ghhvh-250-grmy-shnl-ghrmzy-100-arbyka', 'قهوه ۲۵۰ گرمی شنل قرمزی ۱۰۰٪ عربیکا', 'ghhvh 250 grmy shnl ghrmzy 100 arbyka', '## درباره این قهوه

قهوه ۲۵۰ گرمی شنل قرمزی ۱۰۰% عربیکا قهوه عربیکا از آن دسته از قهوه هاییست که گونه های طعمی بسیار متفاوتی دارد و به عنوان خوش طعم ترین قهوه ی جهان شناخته می شود. قهوه عربیکا آرامش را برایتان به ارمغان می آورد. قهوه شنل قرمزی با درصد ۱۰۰ را می توانید مستقیما از سایت سفارش دهید و سپس از مزایای آن برخوردار شوید.

چرا به آن قهوه عربیکا می گویند؟ طبق مقاله ThoughtCo. com، دانه های قهوه عربیکا در قرن هفتم از اتیوپی به عربستان رفت و به همین دلیل به این عنوان نام گذاری شده است.

این نوشیدنی برای اولین بار توسط دانشمندان عرب کشف شد و اظهار کردند که این نوشیدنی به آنها کمک می کند ساعات کاری خود را طولانی کنند. طعم‌یادی قهوه شنل قرمزی؛ تجربه‌ای گرم، شیرین و متعادل قهوه شنل قرمزی انتخابی ایده‌آل برای کسانی است که به‌دنبال قهوه‌ای با شیرینی دلنشین، اسیدیته کنترل‌شده و طعمی چندلایه هستند. این قهوه با طعم‌یادی‌های خاص خود، تجربه‌ای متفاوت و عمیق از نوشیدن قهوه را ارائه می‌دهد؛ تجربه‌ای که هم برای مصرف روزانه و هم برای لحظات خاص کاملاً مناسب است.

نت‌های ابتدایی؛ میوه‌های هسته‌دار 🍑 در اولین جرعه از قهوه شنل قرمزی، طعم میوه‌های هسته‌دار به‌خوبی احساس می‌شود؛ یادآور هلو، زردآلو یا آلو رسیده. این نت میوه‌ای باعث ایجاد حس طراوت و شادابی در شروع نوشیدن قهوه می‌شود و نشان‌دهنده کیفیت بالای دانه و رُست دقیق آن است. اسیدیته‌ی این قهوه متوسط است؛ نه آن‌قدر تیز که آزاردهنده باشد و نه آن‌قدر کم که طعم‌ها تخت و بی‌روح شوند.

نت‌های میانی؛ آجیل و تعادل طعمی 🌰 پس از فروکش کردن نت‌های میوه‌ای، طعم آجیل به‌آرامی خود را نشان می‌دهد. این بخش از طعم‌یادی، حس گرمی و بالانس را به فنجان اضافه می‌کند و باعث می‌شود.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۲۵۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 679000, "weight_g": 250}]', 25, false, false, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/ghhvh-250-grmy-shnl-ghrmzy-100-arbyka-1.jpg,/images/imported/ghhvh-250-grmy-shnl-ghrmzy-100-arbyka-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('735ee4e1-c9d6-4f01-a2bc-4d25a60f40bb', 'danh-ghhvh-dark-fvl-kafyyn', 'دانه قهوه دارک فول کافئین', 'danh ghhvh dark fvl kafyyn', '## درباره این قهوه

دانه قهوه دارک فول کافئین

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | تیره |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'تیره', NULL, '{}', '[{"price": 1350000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-dark-fvl-kafyyn-1.jpg,/images/imported/danh-ghhvh-dark-fvl-kafyyn-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('9fe4d793-7e07-4333-ba74-625217823b76', 'shykr-tmam-astyl-3-tykh', 'شیکر تمام استیل ۳ تیکه', 'shykr tmam astyl 3 tykh', '## درباره این قهوه

شیکر تمام استیل ۳ تیکه

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/shykr-tmam-astyl-3-tykh-1.jpg,/images/imported/shykr-tmam-astyl-3-tykh-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('9297013b-f364-43ac-a60d-7233db85dbb6', 'dmnvsh-rvyal-jazmyn', 'دمنوش رویال جازمین', 'dmnvsh rvyal jazmyn', '## درباره این قهوه

دمنوش رویال جازمین

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '14f96c29-1445-4c6f-a786-29ea51540768', '{/images/imported/dmnvsh-rvyal-jazmyn-1.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'رویال جازمین', 'royal-jasmine');
INSERT INTO public.products VALUES ('3d83985e-c64e-412a-94b5-b62e75931a9a', 'danh-ghhvh-arbyka-100-tam-kynz-tlayy', 'دانه قهوه عربیکا ۱۰۰٪ تام کینز ( طلایی)', 'danh ghhvh arbyka 100 tam kynz tlayy', '## درباره این قهوه

دانه قهوه عربیکا 100% تام کینز ( طلایی)

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 300000, "weight_g": 1000}]', 25, false, false, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/danh-ghhvh-arbyka-100-tam-kynz-tlayy-1.jpg,/images/imported/danh-ghhvh-arbyka-100-tam-kynz-tlayy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'تام کینز', 'tam-kinz');
INSERT INTO public.products VALUES ('e5cb85d3-93ad-4846-b7b9-8a6987e8fd67', 'travl-kafy-trh-kvkakvla', 'تراول کافی طرح کوکاکولا', 'travl kafy trh kvkakvla', '## درباره این قهوه

خرید تراول کافی طرح کوکاکولا | برای خرید تراول کافی طرح کوکاکولا میتوانید با ما در ارتباط باشید

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/travl-kafy-trh-kvkakvla-1.jpg,/images/imported/travl-kafy-trh-kvkakvla-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('d73bd4c0-2300-40c1-98b4-c276b28fa802', 'travl-mag-sayz-mtvst', 'تراول ماگ سایز متوسط', 'travl mag sayz mtvst', '## درباره این قهوه

خرید تراول ماگ سایز متوسط | برای خرید تراول ماگ سایز متوسط با فروشگاه قهوه‌لند تماس بگیرید

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/travl-mag-sayz-mtvst-1.jpg,/images/imported/travl-mag-sayz-mtvst-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('73462214-461a-47f1-9917-0445d1948ccc', 'frnch-prs-astyl', 'فرنچ پرس استیل', 'frnch prs astyl', '## درباره این قهوه

فرنچ پرس استیل

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/frnch-prs-astyl-1.jpg,/images/imported/frnch-prs-astyl-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('a66525ba-d1b0-4d00-9893-76bf39a4a0c9', 'danh-ghhvh-arbyka-atyvpy', 'دانه قهوه عربیکا اتیوپی', 'danh ghhvh arbyka atyvpy', '## درباره این قهوه

دانه قهوه عربیکا اتیوپی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | اتیوپی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'اتیوپی', 'متوسط', NULL, '{}', '[{"price": 3000000, "weight_g": 1000}]', 25, false, false, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/danh-ghhvh-arbyka-atyvpy-1.jpg,/images/imported/danh-ghhvh-arbyka-atyvpy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('de13a1fc-48cf-4209-a207-5454b6f15be9', 'danh-ghhvh-r-gal-mvkarabya-1-kylvgrm', 'دانه قهوه رِگال موکارابیا - ۱ کیلوگرم', 'danh ghhvh r gal mvkarabya 1 kylvgrm', '## درباره این قهوه

دانه قهوه رِگال موکارابیا - ۱ کیلوگرم

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 3000001, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-r-gal-mvkarabya-1-kylvgrm-1.jpg,/images/imported/danh-ghhvh-r-gal-mvkarabya-1-kylvgrm-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'موکارابیا', 'mokarabia');
INSERT INTO public.products VALUES ('08f8dbaa-076f-400d-99d9-7ab064f31ec4', 'danh-ghhvh-1951-mvkarabya-mylanv-1-kylvgrm', 'دانه قهوه ۱۹۵۱ موکارابیا میلانو - ۱ کیلوگرم', 'danh ghhvh 1951 mvkarabya mylanv 1 kylvgrm', '## درباره این قهوه

دانه قهوه 1951 موکارابیا میلانو - ۱ کیلوگرم

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 3000006, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-1951-mvkarabya-mylanv-1-kylvgrm-1.jpg,/images/imported/danh-ghhvh-1951-mvkarabya-mylanv-1-kylvgrm-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'موکارابیا', 'mokarabia');
INSERT INTO public.products VALUES ('a3e02b09-fa7c-4226-9a74-51f6f81b05a0', 'ghhvh-arbyka-klmbya-svprymv', 'قهوه عربیکا کلمبیا سوپریمو', 'ghhvh arbyka klmbya svprymv', '## درباره این قهوه

قهوه عربیکا کلمبیا سوپریمو

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | کلمبیا |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'کلمبیا', 'متوسط', NULL, '{}', '[{"price": 3000000, "weight_g": 1000}]', 25, false, false, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/ghhvh-arbyka-klmbya-svprymv-1.jpg,/images/imported/ghhvh-arbyka-klmbya-svprymv-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('25c7612c-bcde-4d1b-9afc-c946f7deeaf9', 'jzvh-msy-6-nfrh', 'جذوه مسی ۶ نفره', 'jzvh msy 6 nfrh', '## درباره این قهوه

جذوه مسی ۶ نفره

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, true, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/jzvh-msy-6-nfrh-1.jpg,/images/imported/jzvh-msy-6-nfrh-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('224f69ab-6915-4f6c-b10a-950d9b4f2df2', 'danh-ghhvh-arbyka-avganda-1-kylvgrmy', 'دانه قهوه عربیکا اوگاندا ۱ کیلوگرمی', 'danh ghhvh arbyka avganda 1 kylvgrmy', '## درباره این قهوه

دانه قهوه عربیکا اوگاندا ۱ کیلوگرمی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | اوگاندا |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'اوگاندا', 'متوسط', NULL, '{}', '[{"price": 3000000, "weight_g": 1000}]', 25, false, false, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/danh-ghhvh-arbyka-avganda-1-kylvgrmy-1.jpg,/images/imported/danh-ghhvh-arbyka-avganda-1-kylvgrmy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('b1364770-4c3d-4d60-a6b0-46c098c0c369', 'nak-baks-gytr', 'ناک باکس گیتر', 'nak baks gytr', '## درباره این قهوه

ناک باکس گیتر

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 1182000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/nak-baks-gytr-1.jpg,/images/imported/nak-baks-gytr-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('0a71aa18-4e11-4205-807c-9b2f846504f8', 'ghhvh-zvrv-80-rvbsta-20-arbyka', 'قهوه زورو ۸۰ روبستا ۲۰ عربیکا', 'ghhvh zvrv 80 rvbsta 20 arbyka', '## درباره این قهوه

قهوه زورو ۸۰ روبستا ۲۰ عربیکا ۸۰ روبستا ۲۰ عربیکا، ترکیبی از مناطق(اسیا و امریکای جنوبی) برشته شده در کارخانه قهوه‌لند برای کسانی که قهوه را باطعم بسیار تلخ و کافین نسبتا بالا و طعم وعطر زیاد میپسندند. این قهوه برای دم اوری با ماشین اسپرسو و موکاپات مناسب میباشد. طعم‌یادی قهوه زورو؛ تند، تاریک و بی‌پروا قهوه زورو قهوه‌ای است برای سلیقه‌های جسور؛ قهوه‌ای که با طعم‌های ادویه‌ای، تلخی بالا و تنواری زیاد شناخته می‌شود و از همان جرعه‌ی اول، قدرت و جسارت خود را آشکار می‌کند.

این قهوه نه به‌دنبال ملایمت است و نه سازش؛ زورو قهوه‌ای است که حضورش را با اقتدار اعلام می‌کند و اثری ماندگار بر جای می‌گذارد. نت‌های ابتدایی؛ ادویه‌های تند و گرم 🌶️ در اولین برخورد، طعم ادویه‌ای به‌وضوح حس می‌شود؛ یادآور ادویه‌های گرم و تند که حس گرما و هیجان را به فنجان منتقل می‌کنند. این نت ادویه‌ای، طعمی خشک، نافذ و جدی دارد و باعث می‌شود قهوه زورو از همان ابتدا شخصیتی قاطع و متفاوت داشته باشد.

ادویه‌ها در این قهوه نقش تزئینی ندارند، بلکه هسته‌ی اصلی طعم را تشکیل می‌دهند و فنجان را از حالت یکنواخت خارج می‌کنند. تلخی بالا؛ امضای شخصیت زورو تلخی در قهوه زورو بالا و برجسته است؛ تلخی‌ای که کاملاً هدفمند و کنترل‌شده طراحی شده است. این تلخی، تند و سوزان نیست، بلکه عمیق، خشک و ماندگار است و به‌خوبی با طعم‌های ادویه‌ای هماهنگ می‌شود.

پس‌مزه‌ی تلخ این قهوه، طولانی و تأثیرگذار است و تا مد.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 1769000, "weight_g": 1000}]', 25, false, true, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/ghhvh-zvrv-80-rvbsta-20-arbyka-1.jpg,/images/imported/ghhvh-zvrv-80-rvbsta-20-arbyka-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('95de9c2d-5ecc-41af-9745-2c6d459e64f0', 'ghhvh-shazdh-kvchvlv-40-rbvsta-60-arbyka', 'قهوه شازده کوچولو ۴۰ ربوستا ۶۰ عربیکا', 'ghhvh shazdh kvchvlv 40 rbvsta 60 arbyka', '## درباره این قهوه

قهوه شازده کوچولو با درصدهای ۶۰ عربیکا و ۴۰ ربوستا، می تواند نیاز روزانه ی شما را به انرژی تامین کنند تا در کنار کافئین، از طعم عربیکای غالب آن نیز بهره ببرید. این قهوه میکس که از دو نژاد متفاوت ربوستا و عربیکا تولید شده با بهترین درجه ی رست ارائه شده است.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 2219000, "weight_g": 1000}]', 25, false, true, 'f4d6631c-4014-451c-8ca0-974ead0d0cb5', '{/images/imported/ghhvh-shazdh-kvchvlv-40-rbvsta-60-arbyka-1.jpg,/images/imported/ghhvh-shazdh-kvchvlv-40-rbvsta-60-arbyka-2.png}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('0bdee87c-bb34-4e12-9f0a-ee91ff831097', 'ghhvh-hansl-v-grtl-50-rbvsta-50-arbyka', 'قهوه هانسل و گرتل ۵۰ ٪ ربوستا ۵۰٪ عربیکا', 'ghhvh hansl v grtl 50 rbvsta 50 arbyka', '## درباره این قهوه

قهوه هانسل و گرتل قهوه ترکیبی از مناطق( افریقا-اسیاشرقی و امریکاجنوبی) برشته شده در کارخانه قهوه‌لند برای کسانی که قهوه را با غلظت و کافین بالا و طعم عطر زیاد میپسندند. این قهوه برای دم اوری با ماشین اسپرسو و موکاپات مناسب میباشد. ☕ قهوه هانسل و گرتل – ترکیب ۵۰٪ ربوستا و ۵۰٪ عربیکا ترکیب بی‌نظیر قهوه هانسل و گرتل با نسبت مساوی ۵۰٪ عربیکا و ۵۰٪ ربوستا، تجربه‌ای متعادل از عطر، طعم و انرژی را برای دوستداران واقعی قهوه فراهم می‌کند.

دانه‌های عربیکا به این ترکیب عطر دل‌انگیز، طعم لطیف و اسیدیته‌ای مطبوع می‌بخشند، در حالی که ربوستا با قدرت کافئین بالاتر، کرمای غلیظ و طعمی تلخ‌تر و قوی‌تر، آن را کامل می‌کند. نتیجه‌ی این ترکیب، قهوه‌ای با عطر غنی، طعم متعادل و ماندگاری بالا است که برای اسپرسو، موکا پات و دستگاه‌های قهوه‌ساز خانگی یا حرفه‌ای انتخابی عالی محسوب می‌شود. 🔸 ویژگی‌ها: ترکیب متعادل ۵۰٪ عربیکا و ۵۰٪ ربوستا کرمای غلیظ و ماندگار عطر قوی و طعم متوازن مناسب برای اسپرسو و نوشیدنی‌های بر پایه آن انرژی‌بخش و خوش‌عطر طعم‌یادی قهوه هانسل و گرتل؛ عمیق، گرم و اصیل قهوه هانسل و گرتل نماینده‌ی قهوه‌هایی با طعم‌های کلاسیک، عمیق و اصیل است؛ قهوه‌ای که بر پایه‌ی طعم غالب آجیل رُست‌شده شکل گرفته و با تنواری بالا و تلخی متعادل، فنجانی قدرتمند و رضایت‌بخش ارائه می‌دهد.

این قهوه انتخابی مطمئن برای کسانی است که به قهوه‌های جدی و بدون پیچیدگی‌های میوه‌ای علاقه دارند. نت‌های ابتدایی؛ آجیل رُست‌شده 🌰 در اولین جرعه، طعم آجیل رُست‌شده به‌وضوح خودنمایی می‌کند؛ طعمی گرم، عمیق و کمی دودی که یادآور فندق یا بادام برشته است. این نت، شخصیت اصلی قهوه هانسل و گرتل را می‌سازد و حس قهوه‌ای بالغ و حرفه‌ای ر.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 2029000, "weight_g": 1000}]', 25, false, true, 'f4d6631c-4014-451c-8ca0-974ead0d0cb5', '{/images/imported/ghhvh-hansl-v-grtl-50-rbvsta-50-arbyka-1.jpg,/images/imported/ghhvh-hansl-v-grtl-50-rbvsta-50-arbyka-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('8a4630f0-d0cd-4480-a7dc-190d6c0ca8bb', 'ghhvh-250-grmy-shazdh-kvchvlv-40-rbvsta-60-arbyka', 'قهوه ۲۵۰ گرمی شازده کوچولو ۴۰ ربوستا ۶۰ عربیکا', 'ghhvh 250 grmy shazdh kvchvlv 40 rbvsta 60 arbyka', '## درباره این قهوه

قهوه ۲۵۰ گرمی شازده کوچولو قهوه میکس شازده کوچولو ۴۰% ربوستا و ۶۰% عربیکا، در وزن ۱ کیلوگرمی، گزینه ای عالی برای کسانی که به دنبال تعادل بیشتر طعم ربوستا و عربیکا هستند. به عنوان یک عاشق قهوه عربیکا، عشق شما به قهوه یک نیروی محرکه در زندگی شماست. طرفداران قهوه به خوبی با کلماتی مانند عربیکا و ربوستا آشنا هستند.

اما واقعا چقدر در مورد دانه های قهوه مورد علاقه خود می دانید؟ اگر عاشق قهوه عربیکا و طعم میوه ای آن هستید، قطعا کنجکاوید که این دانه قهوه از کجا می آید. قهوه عربیکا آب و هوای گرمسیری را ترجیح می دهد و در این مناطق رشد می کند.

به همین دلیل است که بیشتر قهوه عربیکا در اطراف خط استوا کشت می شود. دانه عربیکا را از کجا باید تهیه کنیم؟ دانه های این قهوه را می توانید به صورت میکس یا ۱۰۰% عربیکا از فروشگاه اینترنتی قهوه‌لند به راحتی خریداری کنید.

برای کسب اطلاعات بیشتر درباره ی دانه های عربیکا و روش تشخیص آن ها، با کارشناسان ما در ارتباط باشید. سوالات خود را از ما بپرسید. تفاوت های قهوه ربوستا و عربیکا تفاوت های زیادی بین دانه های ربوستا و عربیکا وجود دارد.

در مزرعه، کشت قهوه ربوستا بسیار ساده تر است. دلیل آن این است که می تواند طیف وسیع تری از دما را تحمل کند، به ارتفاع زیاد نیاز ندارد و در برابر آفات و بیماری ها مقاوم تر است. در مورد فرآوری، دانه‌های عربیکا با دقت بیشتری چیده، دسته‌بندی و شسته می‌شوند و به همین دلیل دانه های عربیکا از مرغوبیت بیشترب برخوردار هستند.

افرادی که به دنبال آرامش بیشتر هستند قهوه عربیکا را انتخاب می کنند در حالی که افرادی که در طول روز به انرژی بیشتری نیاز دارند می توانند با نوشیدن قهوه ربوستا، فعالیت های روزانه خود را بدون احساس خستگی انجام ده.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۲۵۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 569000, "weight_g": 250}]', 25, false, false, 'f4d6631c-4014-451c-8ca0-974ead0d0cb5', '{/images/imported/ghhvh-250-grmy-shazdh-kvchvlv-40-rbvsta-60-arbyka-1.jpg,/images/imported/ghhvh-250-grmy-shazdh-kvchvlv-40-rbvsta-60-arbyka-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('b74d098c-c837-42c8-b6a4-893ed611c945', 'ghhvh-250-grmy-hansl-v-grtl', 'قهوه ۲۵۰ گرمی هانسل و گرتل', 'ghhvh 250 grmy hansl v grtl', '## درباره این قهوه

قهوه ۲۵۰ گرمی هانسل و گرتل قهوه‌لند قهوه ترکیبی از مناطق( افریقا-اسیاشرقی و امریکاجنوبی) برشته شده در کارخانه قهوه‌لند برای کسانی که قهوه را با غلظت و کافین بالا و طعم عطر زیاد میپسندند. این قهوه برای دم اوری با ماشین اسپرسو و موکاپات مناسب میباشد. طعم‌یادی قهوه هانسل و گرتل؛ عمیق، گرم و اصیل قهوه هانسل و گرتل نماینده‌ی قهوه‌هایی با طعم‌های کلاسیک، عمیق و اصیل است؛ قهوه‌ای که بر پایه‌ی طعم غالب آجیل رُست‌شده شکل گرفته و با تنواری بالا و تلخی متعادل، فنجانی قدرتمند و رضایت‌بخش ارائه می‌دهد.

این قهوه انتخابی مطمئن برای کسانی است که به قهوه‌های جدی و بدون پیچیدگی‌های میوه‌ای علاقه دارند. نت‌های ابتدایی؛ آجیل رُست‌شده 🌰 در اولین جرعه، طعم آجیل رُست‌شده به‌وضوح خودنمایی می‌کند؛ طعمی گرم، عمیق و کمی دودی که یادآور فندق یا بادام برشته است. این نت، شخصیت اصلی قهوه هانسل و گرتل را می‌سازد و حس قهوه‌ای بالغ و حرفه‌ای را منتقل می‌کند.

تلخی متعادل؛ قدرت بدون تندی تلخی این قهوه متوسط و کنترل‌شده است؛ به‌اندازه‌ای که حس قدرت و جدیت را منتقل کند، اما هرگز آزاردهنده یا تند نمی‌شود. این تعادل در تلخی باعث می‌شود قهوه هانسل و گرتل هم برای اسپرسو و هم برای نوشیدن طولانی‌مدت، گزینه‌ای دلپذیر باشد. تنواری بالا؛ فنجانی پر و ماندگار یکی از ویژگی‌های شاخص این قهوه، تنواری بالای آن است.

این تنواری باعث ایجاد حس پر، سنگین و غلیظ در دهان می‌شود و ماندگاری طعم را افزایش می‌دهد. به همین دلیل، پس‌مزه‌ی آجیلی این قهوه تا مدت‌ها در دهان باقی می‌ماند و تجربه‌ای کامل از نوشیدن قهوه ارائه می‌دهد. ویژگی‌های حسی قهوه هانسل و گرتل طعم غالب: آجیل رُست‌شده تلخی: متوسط و متعادل تنواری (Body): بالا پس‌مزه: آجیلی.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۲۵۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 519000, "weight_g": 250}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/ghhvh-250-grmy-hansl-v-grtl-1.jpg,/images/imported/ghhvh-250-grmy-hansl-v-grtl-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('35ee610d-282e-4449-afba-10007c120a40', 'ghhvh-250-grmy-rabyn-hvd-100-rbvsta', 'قهوه ۲۵۰ گرمی رابین هود ۱۰۰٪ ربوستا', 'ghhvh 250 grmy rabyn hvd 100 rbvsta', '## درباره این قهوه

قهوه ۲۵۰ گرمی رابین هود ۱۰۰% ربوستا اگر طرفدار کافئین بالا و در مجموع بمب انرژی هستید، قهوه رابین هود ۱۰۰% ربوستا از آن مواردی است که می تواند روزتان را بسازد. این قهوه خالص ربوستا حاضر است شما را در طول روز پرانرژی نگه دارد. قهوه ربوستا چه طعمی دارد؟

قهوه ربوستا طعمی خاکی دارد و اغلب گفته می شود که طعمی تلخ، دانه مانند، با مزه بادام زمینی دارد که می تواند به کیفیت لوبیا و نحوه رست شدن آن ها بستگی داشته باشد. دانه های قهوه ربوستا حاوی کافئین بیشتر و قند کمتری نسبت به دانه های عربیکا هستند و بنابراین طعم قوی تر و تندتر از عربیکا دارند. در سرزمین اسپرسو (ایتالیا)، ربوستای با کیفیت بالا به دلیل خامه و طعمی که به اسپرسو می‌افزاید مورد نظر اکثریت جامعه است.

بنابراین اگر به دنبال یک خامه غلیظ خوب در اسپرسوی خود هستید، قهوه ربوستا با کیفیت بالا می تواند این کار را انجام دهد طعم‌یادی قهوه رابین هود؛ قوی، پرقدرت و جاودانه قهوه رابین هود، همانند قهرمان افسانه‌ای‌اش، نماد قدرت، عدالت و سرزندگی است؛ قهوه‌ای که با طعم‌یادهای واضح آجیل رُست شده و تلخی بالای خود، تجربه‌ای پرانرژی و ماندگار از نوشیدن قهوه را رقم می‌زند. این قهوه مناسب افرادی است که به دنبال فنجانی قوی، پرحجم و با شخصیت برجسته هستند. نت‌های ابتدایی؛ آجیل رُست شده با قدرت و وضوح 🌰 در اولین لحظه نوشیدن، طعم آجیل رُست شده به شکلی کاملاً قابل تشخیص و برجسته حس می‌شود؛ طعمی گرم، کمی دودی و شیرین که انرژی و عمق خاصی به قهوه می‌بخشد.

این نت آجیل، قلب طعمی قهوه رابین هود را شکل می‌دهد و آن را از قهوه‌های ساده و معمولی متمایز می‌کند. تلخی بالا؛ قدرتی بی‌رقیب ⚔️ تلخی در قهوه رابین هود بالا و برجسته است، اما کنترل‌شده و متعادل. این.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۲۵۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 389000, "weight_g": 250}]', 25, false, false, 'f4d6631c-4014-451c-8ca0-974ead0d0cb5', '{/images/imported/ghhvh-250-grmy-rabyn-hvd-100-rbvsta-1.jpg,/images/imported/ghhvh-250-grmy-rabyn-hvd-100-rbvsta-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('bf3e13a0-7d11-4981-8702-64ec2c74a1ee', 'danh-ghhvh-arbyka-rvanda', 'دانه قهوه عربیکا رواندا', 'danh ghhvh arbyka rvanda', '## درباره این قهوه

دانه قهوه عربیکا رواندا

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | رواندا |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'رواندا', 'متوسط', NULL, '{}', '[{"price": 3000007, "weight_g": 1000}]', 25, false, false, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/danh-ghhvh-arbyka-rvanda-1.jpg,/images/imported/danh-ghhvh-arbyka-rvanda-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('241beedd-6e8c-4a32-a936-2effbadc3b89', 'danh-ghhvh-brzyl-santvs', 'دانه قهوه برزیل سانتوس', 'danh ghhvh brzyl santvs', '## درباره این قهوه

دانه قهوه برزیل سانتوس

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | برزیل |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'برزیل', 'متوسط', NULL, '{}', '[{"price": 3000002, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-brzyl-santvs-1.jpg,/images/imported/danh-ghhvh-brzyl-santvs-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('ff85bc01-14f5-4b8a-b9a3-3246b0075054', 'danh-ghhvh-brzyl-santvz', 'دانه قهوه برزیل سانتوز', 'danh ghhvh brzyl santvz', '## درباره این قهوه

دانه قهوه برزیل سانتوز

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | برزیل |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'برزیل', 'متوسط', NULL, '{}', '[{"price": 1650000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-brzyl-santvz-1.jpg,/images/imported/danh-ghhvh-brzyl-santvz-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('74f0dcad-ac05-4a7b-94e1-d82b6f77ba51', 'ghhvh-250-grmy-dvn-kyshvt-60-rbvsta-40-arbyka', 'قهوه ۲۵۰ گرمی دون کیشوت ۶۰ ربوستا ۴۰ عربیکا', 'ghhvh 250 grmy dvn kyshvt 60 rbvsta 40 arbyka', '## درباره این قهوه

قهوه ۲۵۰ گرمی دون کیشوت ۶۰ درصد ربوستا ۴۰ درصد عربیکا طعم‌یادی قهوه دون‌کیشوت؛ جسور، قدرتمند و بی‌مصالحه قهوه دون‌کیشوت قهوه‌ای برای همه نیست؛ این انتخابِ کسانی است که به‌دنبال طعم‌های قوی، تلخ و عمیق هستند و از قهوه انتظار شخصیت، قدرت و جسارت دارند. این قهوه با طعم‌یاد شکلات تلخ ۹۰٪ و آجیل، فنجانی سنگین، پرحجم و بی‌پروا ارائه می‌دهد که از اولین جرعه تا آخرین پس‌مزه، حضور خود را با اقتدار اعلام می‌کند. نت‌های ابتدایی؛ شکلات تلخ ۹۰٪ 🍫 در اولین برخورد، طعم شکلات تلخ ۹۰٪ به‌صورت مستقیم و بدون واسطه نمایان می‌شود؛ تلخی عمیق، خالص و جدی که یادآور شکلات‌های بسیار تلخ و حرفه‌ای است.

این نت شکلاتی نه نرم و شیرین، بلکه قاطع، خشک و بالغ است و به‌خوبی نشان می‌دهد که دون‌کیشوت قهوه‌ای سازش‌ناپذیر است. نت‌های میانی؛ آجیل و ساختار طعمی 🌰 پس از تلخی اولیه، طعم آجیل به‌تدریج ظاهر می‌شود و ساختار طعمی قهوه را کامل‌تر می‌کند. این نت آجیلی، به تلخی شکلات عمق می‌بخشد و باعث می‌شود طعم‌ها تخت یا یک‌بعدی نباشند.

حضور آجیل، تعادل نسبی ایجاد می‌کند؛ تعادلی که نه برای ملایم شدن، بلکه برای پیچیده‌تر شدن طعم است. تلخی بالا؛ امضای شخصیتی دون‌کیشوت تلخی در قهوه دون‌کیشوت بالا و برجسته است، اما کنترل‌شده و حرفه‌ای. این تلخی آزاردهنده یا سوزان نیست، بلکه عمیق، ماندگار و لایه‌لایه است و دقیقاً همان چیزی است که دوست‌داران قهوه‌های جدی به‌دنبال آن هستند.

پس‌مزه‌ی تلخ شکلاتی این قهوه تا مدت‌ها در دهان باقی می‌ماند و تجربه‌ای قدرتمند از نوشیدن قهوه به‌جا می‌گذارد. تنواری بالا؛ فنجانی سنگین و پرقدرت یکی از مهم‌ترین ویژگی‌های دون‌کیشوت، تنواری (Body) بالای آن است. این ویژگی باعث می‌شود قهوه حس غلیظ، پر و سنگی.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۲۵۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 479000, "weight_g": 250}]', 25, false, false, '388f58da-794e-491e-b837-d5dbac336b6b', '{/images/imported/ghhvh-250-grmy-dvn-kyshvt-60-rbvsta-40-arbyka-1.jpg,/images/imported/ghhvh-250-grmy-dvn-kyshvt-60-rbvsta-40-arbyka-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('b079bf21-c0ab-4fce-825a-5d364049e90c', 'danh-ghhvh-rvbvsta-vytnam-shklaty', 'دانه قهوه روبوستا ویتنام شکلاتی', 'danh ghhvh rvbvsta vytnam shklaty', '## درباره این قهوه

دانه قهوه روبوستا ویتنام شکلاتی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ویتنام |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ویتنام', 'متوسط', NULL, '{}', '[{"price": 1220000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-rvbvsta-vytnam-shklaty-1.jpg,/images/imported/danh-ghhvh-rvbvsta-vytnam-shklaty-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('d562dd0a-ee7b-46b3-b859-a52857cce60c', 'kap-lath', 'کاپ لاته', 'kap lath', '## درباره این قهوه

کاپ لاته

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/kap-lath-1.jpg,/images/imported/kap-lath-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('8af3e621-bfbb-4034-ba5c-d9d95a5e242c', 'ghhvh-rabyn-hvd-100-rbvsta', 'قهوه رابین هود ۱۰۰٪ ربوستا', 'ghhvh rabyn hvd 100 rbvsta', '## درباره این قهوه

قهوه رابین هود ۱۰۰% ربوستا در بسته ۱ کیلوگرمی، تجربه ی عالی عطر و طعم قهوه ربوستا پس اگر به دنبال قیمت کمتر، چربی و قند کمتری هستید، با مصرف قهوه ی رابین هود می توانید از طعم آن لذت ببرید.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱۰۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 1549000, "weight_g": 100}]', 25, false, false, 'f4d6631c-4014-451c-8ca0-974ead0d0cb5', '{/images/imported/ghhvh-rabyn-hvd-100-rbvsta-1.jpg,/images/imported/ghhvh-rabyn-hvd-100-rbvsta-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('c98e7e5d-ed6a-4236-b128-9e153858aa5c', 'ghhvh-250-grmy-zvrv-80-rvbsta-20-arbyka', 'قهوه ۲۵۰ گرمی زورو ۸۰ روبستا ۲۰ عربیکا', 'ghhvh 250 grmy zvrv 80 rvbsta 20 arbyka', '## درباره این قهوه

قهوه ۲۵۰ گرمی زورو قهوه‌لند ۸۰ روبستا ۲۰ عربیکا، ترکیبی از مناطق(اسیا و امریکای جنوبی) برشته شده در کارخانه قهوه‌لند برای کسانی که قهوه را باطعم بسیار تلخ و کافین نسبتا بالا و طعم وعطر زیاد میپسندند. این قهوه برای دم اوری با ماشین اسپرسو و موکاپات مناسب میباشد. طعم‌یادی قهوه زورو؛ تند، تاریک و بی‌پروا قهوه زورو قهوه‌ای است برای سلیقه‌های جسور؛ قهوه‌ای که با طعم‌های ادویه‌ای، تلخی بالا و تنواری زیاد شناخته می‌شود و از همان جرعه‌ی اول، قدرت و جسارت خود را آشکار می‌کند.

این قهوه نه به‌دنبال ملایمت است و نه سازش؛ زورو قهوه‌ای است که حضورش را با اقتدار اعلام می‌کند و اثری ماندگار بر جای می‌گذارد. نت‌های ابتدایی؛ ادویه‌های تند و گرم 🌶️ در اولین برخورد، طعم ادویه‌ای به‌وضوح حس می‌شود؛ یادآور ادویه‌های گرم و تند که حس گرما و هیجان را به فنجان منتقل می‌کنند. این نت ادویه‌ای، طعمی خشک، نافذ و جدی دارد و باعث می‌شود قهوه زورو از همان ابتدا شخصیتی قاطع و متفاوت داشته باشد.

ادویه‌ها در این قهوه نقش تزئینی ندارند، بلکه هسته‌ی اصلی طعم را تشکیل می‌دهند و فنجان را از حالت یکنواخت خارج می‌کنند. تلخی بالا؛ امضای شخصیت زورو تلخی در قهوه زورو بالا و برجسته است؛ تلخی‌ای که کاملاً هدفمند و کنترل‌شده طراحی شده است. این تلخی، تند و سوزان نیست، بلکه عمیق، خشک و ماندگار است و به‌خوبی با طعم‌های ادویه‌ای هماهنگ می‌شود.

پس‌مزه‌ی تلخ این قهوه، طولانی و تأثیرگذار است و تا مدت‌.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۲۵۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 439000, "weight_g": 250}]', 25, false, false, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/ghhvh-250-grmy-zvrv-80-rvbsta-20-arbyka-1.jpg,/images/imported/ghhvh-250-grmy-zvrv-80-rvbsta-20-arbyka-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('420a9c7d-8c93-4990-ae44-99b9e2805b23', 'ghhvh-jvsh-msy-mdl-jzvh-6-nfrh', 'قهوه جوش مسی مدل جذوه ۶ نفره', 'ghhvh jvsh msy mdl jzvh 6 nfrh', '## درباره این قهوه

قهوه جوش مسی مدل جذوه ۶ نفره

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/ghhvh-jvsh-msy-mdl-jzvh-6-nfrh-1.jpg,/images/imported/ghhvh-jvsh-msy-mdl-jzvh-6-nfrh-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('b97f2287-7925-4ce0-af16-7c3a252ab4b3', 'kld-brv-toddy', 'کلد برو Toddy', 'kld brv toddy', '## درباره این قهوه

کلد برو Toddy | برای خرید کلد برو Toddy با کارشناسان فروش قهوه‌لند در تماس باشید

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 8500000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/kld-brv-toddy-1.jpg,/images/imported/kld-brv-toddy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'تادی', 'toddy');
INSERT INTO public.products VALUES ('a30cc6bb-23a1-4661-b62a-c20692c36826', 'danh-ghhvh-arbyka-nykaragvyh', 'دانه قهوه عربیکا نیکاراگوئه', 'danh ghhvh arbyka nykaragvyh', '## درباره این قهوه

دانه قهوه عربیکا نیکاراگوئه

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نیکاراگوئه |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نیکاراگوئه', 'متوسط', NULL, '{}', '[{"price": 3000002, "weight_g": 1000}]', 25, false, false, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/danh-ghhvh-arbyka-nykaragvyh-1.jpg,/images/imported/danh-ghhvh-arbyka-nykaragvyh-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('b3e92e0e-db69-4b14-8973-30e0cc57bf11', 'lyvan-kaghzy-shat-kvchk', 'لیوان کاغذی شات کوچک', 'lyvan kaghzy shat kvchk', '## درباره این قهوه

لیوان کاغذی شات کوچک

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 3000000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/lyvan-kaghzy-shat-kvchk-1.jpg,/images/imported/lyvan-kaghzy-shat-kvchk-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('33b85a30-ae61-40c6-9082-92b7ad0255d2', 'danh-ghhvh-rvbvsta-andvnzy-layt', 'دانه قهوه روبوستا اندونزی لایت', 'danh ghhvh rvbvsta andvnzy layt', '## درباره این قهوه

دانه قهوه روبوستا اندونزی لایت

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | روشن |
| خاستگاه | اندونزی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'اندونزی', 'روشن', NULL, '{}', '[{"price": 3000000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-rvbvsta-andvnzy-layt-1.jpg,/images/imported/danh-ghhvh-rvbvsta-andvnzy-layt-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('3bafc32f-fd02-48a2-b353-f9232c59aeae', 'danh-ghhvh-arbyka-brzyl-ryv', 'دانه قهوه عربیکا برزیل ریو', 'danh ghhvh arbyka brzyl ryv', '## درباره این قهوه

دانه قهوه عربیکا برزیل ریو

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | برزیل |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'برزیل', 'متوسط', NULL, '{}', '[{"price": 3000000, "weight_g": 1000}]', 25, false, false, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/danh-ghhvh-arbyka-brzyl-ryv-1.jpg,/images/imported/danh-ghhvh-arbyka-brzyl-ryv-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('084e19ec-33bd-4745-ac13-224805609f3b', 'lyvan-ykbar-msrf-2-shat-dvbl', 'لیوان یکبار مصرف ۲ شات دوبل', 'lyvan ykbar msrf 2 shat dvbl', '## درباره این قهوه

لیوان یکبار مصرف 2 شات دوبل

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 3000000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/lyvan-ykbar-msrf-2-shat-dvbl-1.jpg,/images/imported/lyvan-ykbar-msrf-2-shat-dvbl-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('8de7468f-cb69-4a8d-bf1c-63065c0a9631', 'ghhvh-py-by-pb', 'قهوه پی بی PB', 'ghhvh py by pb', '## درباره این قهوه

قهوه پی بی PB

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 3000000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/ghhvh-py-by-pb-1.jpg,/images/imported/ghhvh-py-by-pb-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('20a4946b-c130-45f6-9d06-32685b341fef', 'danh-ghhvh-rvbvsta-vytnam-shklaty-layt', 'دانه قهوه روبوستا ویتنام شکلاتی لایت', 'danh ghhvh rvbvsta vytnam shklaty layt', '## درباره این قهوه

دانه قهوه روبوستا ویتنام شکلاتی لایت

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | روشن |
| خاستگاه | ویتنام |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ویتنام', 'روشن', NULL, '{}', '[{"price": 3000000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-rvbvsta-vytnam-shklaty-layt-1.jpg,/images/imported/danh-ghhvh-rvbvsta-vytnam-shklaty-layt-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('dcbf17be-4f27-47b4-85c8-4b50a016e152', 'chay-macha-500-grmy', 'چای ماچا ۵۰۰ گرمی', 'chay macha 500 grmy', '## درباره این قهوه

چای ماچا ۵۰۰ گرمی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۵۰۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 6000000, "weight_g": 500}]', 25, false, false, '14f96c29-1445-4c6f-a786-29ea51540768', '{/images/imported/chay-macha-500-grmy-1.jpg,/images/imported/chay-macha-500-grmy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('a2ed91cd-104b-4117-a4eb-a8bd1016e7e9', 'danh-ghhvh-avganda-rvbvsta-1-kylvgrmy', 'دانه قهوه اوگاندا-روبوستا ۱ کیلوگرمی', 'danh ghhvh avganda rvbvsta 1 kylvgrmy', '## درباره این قهوه

دانه قهوه اوگاندا-روبوستا ۱ کیلوگرمی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | اوگاندا |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'اوگاندا', 'متوسط', NULL, '{}', '[{"price": 3000000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-avganda-rvbvsta-1-kylvgrmy-1.jpg,/images/imported/danh-ghhvh-avganda-rvbvsta-1-kylvgrmy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('5450aedd-6271-4b86-8794-2130e97c6a44', 'dan-ghhvh-brzyl-ryv-arbyka', 'دان قهوه برزیل ریو عربیکا', 'dan ghhvh brzyl ryv arbyka', '## درباره این قهوه

دان قهوه برزیل ریو عربیکا

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | برزیل |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'برزیل', 'متوسط', NULL, '{}', '[{"price": 1510000, "weight_g": 1000}]', 25, false, false, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/dan-ghhvh-brzyl-ryv-arbyka-1.jpg,/images/imported/dan-ghhvh-brzyl-ryv-arbyka-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('7a01f811-6eb7-446b-812a-e67f1275caa1', 'danh-ghhvh-klmbya', 'دانه قهوه کلمبیا', 'danh ghhvh klmbya', '## درباره این قهوه

خرید دانه قهوه کلمبیا | برای خرید دانه قهوه کلمبیا بصورت عمده میتوانید با قهوه‌لند در تماس باشید

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | کلمبیا |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'کلمبیا', 'متوسط', NULL, '{}', '[{"price": 2580000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-klmbya-1.jpg,/images/imported/danh-ghhvh-klmbya-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('17691b72-3036-45c0-90f9-00ba050e83cc', 'danh-ghhvh-plnt-arbyka', 'دانه قهوه پلنت عربیکا', 'danh ghhvh plnt arbyka', '## درباره این قهوه

دانه قهوه پلنت عربیکا | برای دانه قهوه پلنت عربیکا با قهوه‌لند کافه در ارتباط باشید هر بسته 250 گرمی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 2110000, "weight_g": 1000}]', 25, false, false, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/danh-ghhvh-plnt-arbyka-1.jpg,/images/imported/danh-ghhvh-plnt-arbyka-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('fce51d69-fb81-46f4-8a58-83ccd929b420', 'ghhvh-dvn-kyshvt-60-rbvsta-40-arbyka', 'قهوه دون کیشوت ۶۰ ربوستا ۴۰ عربیکا', 'ghhvh dvn kyshvt 60 rbvsta 40 arbyka', '## درباره این قهوه

قهوه دون کیشوت ۶۰ ربوستا ۴۰ عربیکا ۶۰ درصد ربوستا ۴۰ درصد عربیکا طعم‌یادی قهوه دون‌کیشوت؛ جسور، قدرتمند و بی‌مصالحه قهوه دون‌کیشوت قهوه‌ای برای همه نیست؛ این انتخابِ کسانی است که به‌دنبال طعم‌های قوی، تلخ و عمیق هستند و از قهوه انتظار شخصیت، قدرت و جسارت دارند. این قهوه با طعم‌یاد شکلات تلخ ۹۰٪ و آجیل، فنجانی سنگین، پرحجم و بی‌پروا ارائه می‌دهد که از اولین جرعه تا آخرین پس‌مزه، حضور خود را با اقتدار اعلام می‌کند. نت‌های ابتدایی؛ شکلات تلخ ۹۰٪ 🍫 در اولین برخورد، طعم شکلات تلخ ۹۰٪ به‌صورت مستقیم و بدون واسطه نمایان می‌شود؛ تلخی عمیق، خالص و جدی که یادآور شکلات‌های بسیار تلخ و حرفه‌ای است.

این نت شکلاتی نه نرم و شیرین، بلکه قاطع، خشک و بالغ است و به‌خوبی نشان می‌دهد که دون‌کیشوت قهوه‌ای سازش‌ناپذیر است. نت‌های میانی؛ آجیل و ساختار طعمی 🌰 پس از تلخی اولیه، طعم آجیل به‌تدریج ظاهر می‌شود و ساختار طعمی قهوه را کامل‌تر می‌کند. این نت آجیلی، به تلخی شکلات عمق می‌بخشد و باعث می‌شود طعم‌ها تخت یا یک‌بعدی نباشند.

حضور آجیل، تعادل نسبی ایجاد می‌کند؛ تعادلی که نه برای ملایم شدن، بلکه برای پیچیده‌تر شدن طعم است. تلخی بالا؛ امضای شخصیتی دون‌کیشوت تلخی در قهوه دون‌کیشوت بالا و برجسته است، اما کنترل‌شده و حرفه‌ای. این تلخی آزاردهنده یا سوزان نیست، بلکه عمیق، ماندگار و لایه‌لایه است و دقیقاً همان چیزی است که دوست‌داران قهوه‌های جدی به‌دنبال آن هستند.

پس‌مزه‌ی تلخ شکلاتی این قهوه تا مدت‌ها در دهان باقی می‌ماند و تجربه‌ای قدرتمند از نوشیدن قهوه به‌جا می‌گذارد. تنواری بالا؛ فنجانی سنگین و پرقدرت یکی از مهم‌ترین ویژگی‌های دون‌کیشوت، تنواری (Body) بالای آن است. این ویژگی باعث می‌شود قهوه حس غلیظ.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 1819000, "weight_g": 1000}]', 25, false, true, '388f58da-794e-491e-b837-d5dbac336b6b', '{/images/imported/ghhvh-dvn-kyshvt-60-rbvsta-40-arbyka-1.jpg,/images/imported/ghhvh-dvn-kyshvt-60-rbvsta-40-arbyka-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('2d56dbb2-9faa-4109-934b-e544a958f1cc', 'chay-macha-250-grmy', 'چای ماچا ۲۵۰ گرمی', 'chay macha 250 grmy', '## درباره این قهوه

چای ماچا ۲۵۰ گرمی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۲۵۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 3250000, "weight_g": 250}]', 25, false, false, '14f96c29-1445-4c6f-a786-29ea51540768', '{/images/imported/chay-macha-250-grmy-1.jpg,/images/imported/chay-macha-250-grmy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('143e954f-3b0e-462d-acf3-7bca2bae65f9', 'danh-ghhvh-rvbvsta-vytnam-dark', 'دانه قهوه روبوستا ویتنام دارک', 'danh ghhvh rvbvsta vytnam dark', '## درباره این قهوه

دانه قهوه روبوستا ویتنام دارک

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | تیره |
| خاستگاه | ویتنام |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ویتنام', 'تیره', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-rvbvsta-vytnam-dark-1.jpg,/images/imported/danh-ghhvh-rvbvsta-vytnam-dark-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('8176b840-359c-40e5-9566-5730c01c2c73', 'danh-ghhvh-rvbvsta-andvnzy-dark', 'دانه قهوه روبوستا اندونزی _ دارک', 'danh ghhvh rvbvsta andvnzy dark', '## درباره این قهوه

دانه قهوه روبوستا اندونزی _ دارک

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | تیره |
| خاستگاه | اندونزی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'اندونزی', 'تیره', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-rvbvsta-andvnzy-dark-1.jpg,/images/imported/danh-ghhvh-rvbvsta-andvnzy-dark-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('4b4c80ef-d0a2-4bf5-9d9a-eb4e8e4ab84c', 'danh-ghhvh-rvbvsta-vytnam-shklaty-rvshn', 'دانه قهوه روبوستا ویتنام شکلاتی روشن', 'danh ghhvh rvbvsta vytnam shklaty rvshn', '## درباره این قهوه

دانه قهوه روبوستا ویتنام شکلاتی روشن

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | روشن |
| خاستگاه | ویتنام |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ویتنام', 'روشن', NULL, '{}', '[{"price": 1220000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-rvbvsta-vytnam-shklaty-rvshn-1.jpg,/images/imported/danh-ghhvh-rvbvsta-vytnam-shklaty-rvshn-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('be9be34e-a92f-44c0-8266-2249d75b6bd5', 'pychr-mvta', 'پیچر موتا', 'pychr mvta', '## درباره این قهوه

پیچر موتا

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/pychr-mvta-1.jpg,/images/imported/pychr-mvta-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('f08cfc76-51bc-4305-8274-24d18d9cda1d', 'asyab-chvby-dsty', 'آسیاب چوبی دستی', 'asyab chvby dsty', '## درباره این قهوه

آسیاب چوبی دستی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/asyab-chvby-dsty-1.jpg,/images/imported/asyab-chvby-dsty-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('59ddb298-a4ea-47a4-a972-d6aef5332651', 'danh-ghvh-myks-50-drsd-arbyka-50-drsd-rbvsta', 'دانه قوه میکس ۵۰ درصد عربیکا ۵۰ درصد ربوستا', 'danh ghvh myks 50 drsd arbyka 50 drsd rbvsta', '## درباره این قهوه

دانه قوه میکس ۵۰ درصد عربیکا ۵۰ درصد ربوستا

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '388f58da-794e-491e-b837-d5dbac336b6b', '{/images/imported/danh-ghvh-myks-50-drsd-arbyka-50-drsd-rbvsta-1.jpg,/images/imported/danh-ghvh-myks-50-drsd-arbyka-50-drsd-rbvsta-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('873d9fb3-7831-4f61-a4fe-15d022ad7df6', 'danh-ghhvh-myks-80-drsd-rbvsta-20-drsd-arbyka', 'دانه قهوه میکس ۸۰ درصد ربوستا ۲۰ درصد عربیکا', 'danh ghhvh myks 80 drsd rbvsta 20 drsd arbyka', '## درباره این قهوه

دانه قهوه میکس 80 درصد ربوستا 20 درصد عربیکا | قهوه‌لند

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 1369000, "weight_g": 1000}]', 25, false, false, '388f58da-794e-491e-b837-d5dbac336b6b', '{/images/imported/danh-ghhvh-myks-80-drsd-rbvsta-20-drsd-arbyka-1.jpg,/images/imported/danh-ghhvh-myks-80-drsd-rbvsta-20-drsd-arbyka-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('9479a4fa-1b6e-4add-b344-ff4b4e8eb48c', 'danh-ghhvh-myks-shnl-ghrmzy', 'دانه قهوه میکس شنل قرمزی', 'danh ghhvh myks shnl ghrmzy', '## درباره این قهوه

دانه قهوه میکس شنل قرمزی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 2669000, "weight_g": 1000}]', 25, false, true, '388f58da-794e-491e-b837-d5dbac336b6b', '{/images/imported/danh-ghhvh-myks-shnl-ghrmzy-1.jpg,/images/imported/danh-ghhvh-myks-shnl-ghrmzy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('5bffd047-aa18-458c-afa5-b4e9eacddc2d', 'chay-syah-sylan-astrang-mvmnty', 'چای سیاه سیلان استرانگ مومنتی', 'chay syah sylan astrang mvmnty', '## درباره این قهوه

چای سیاه سیلان استرانگ مومنتی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '14f96c29-1445-4c6f-a786-29ea51540768', '{/images/imported/chay-syah-sylan-astrang-mvmnty-1.jpg,/images/imported/chay-syah-sylan-astrang-mvmnty-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'مومنتی', 'momentee');
INSERT INTO public.products VALUES ('22ce7bb0-4f5e-451d-848e-06c9c11cdb3f', 'hat-chaklt-prmyvm-ltra', 'هات چاکلت پرمیوم لترا', 'hat chaklt prmyvm ltra', '## درباره این قهوه

هات چاکلت پرمیوم لترا

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, 'b557c697-8931-4ab1-bd01-2f64bd8ba0ee', '{/images/imported/hat-chaklt-prmyvm-ltra-1.jpg,/images/imported/hat-chaklt-prmyvm-ltra-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'لترا', 'letra');
INSERT INTO public.products VALUES ('e2f06cff-1c92-4d52-9fa6-2718f05b22d4', 'pvdr-yk-kylvyy-bk-vash-avrganyk-pvly-kf', 'پودر یک کیلویی بک واش اورگانیک پولی کف', 'pvdr yk kylvyy bk vash avrganyk pvly kf', '## درباره این قهوه

پودر یک کیلویی بک واش اورگانیک پولی کف

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 1618000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/pvdr-yk-kylvyy-bk-vash-avrganyk-pvly-kf-1.png,/images/imported/pvdr-yk-kylvyy-bk-vash-avrganyk-pvly-kf-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'پولی کف', 'polykaf');
INSERT INTO public.products VALUES ('5a6c24a0-558c-4fe9-86d7-760cb9f70902', 'kmks-gtr', 'کمکس گتر', 'kmks gtr', '## درباره این قهوه

با استفاده از کمکس گتر و فیلتر کاغذی می توانید طعم خالص و واقعی قهوه را امتحان کنید و با روشی آسان از نوشیدن قهوه خود لذت ببرید

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 420000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/kmks-gtr-1.png,/images/imported/kmks-gtr-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'گتر', 'geter');
INSERT INTO public.products VALUES ('8d7c0826-fb24-4b2d-846f-505db39a9f37', 'maya-maya-shstshvy-nazl-yk-lytry-pvly-kf', 'مایع مایع شستشوی نازل یک لیتری پولی کف', 'maya maya shstshvy nazl yk lytry pvly kf', '## درباره این قهوه

مایع مایع شستشوی نازل یک لیتری پولی کف

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 1424000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/maya-maya-shstshvy-nazl-yk-lytry-pvly-kf-1.png,/images/imported/maya-maya-shstshvy-nazl-yk-lytry-pvly-kf-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'پولی کف', 'polykaf');
INSERT INTO public.products VALUES ('7e05bb84-b9d0-47f9-9845-67baecdc5997', 'ghvry-pyrks', 'قوری پیرکس', 'ghvry pyrks', '## درباره این قهوه

قوری پیرکس

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 400000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/ghvry-pyrks-1.jpg,/images/imported/ghvry-pyrks-2.png}', 0.0, '2026-11-28 07:56:56.817018+00', 'پیرکس', 'pyrex');
INSERT INTO public.products VALUES ('4ed3cfa8-2bc7-4dc6-893d-98fbbe27aa51', 'kapvchynv-arkvkafy', 'کاپوچینو ارکوکافی', 'kapvchynv arkvkafy', '## درباره این قهوه

کاپوچینو ارکوکافی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, 'b557c697-8931-4ab1-bd01-2f64bd8ba0ee', '{/images/imported/kapvchynv-arkvkafy-1.jpg,/images/imported/kapvchynv-arkvkafy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'ارکو کافی', 'arco-coffee');
INSERT INTO public.products VALUES ('ce2fc87d-8b8a-469e-9d1e-3bc23d49ed45', 'tmpr-rngy-gtr', 'تمپر رنگی گتر', 'tmpr rngy gtr', '## درباره این قهوه

تمپر رنگی گتر

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 250000, "weight_g": 1000}]', 25, true, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/tmpr-rngy-gtr-1.jpg,/images/imported/tmpr-rngy-gtr-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'گتر', 'geter');
INSERT INTO public.products VALUES ('90bf5130-6e8b-45a4-a7b3-1a9f2a0cc590', 'nak-baks-gtr', 'ناک باکس گتر', 'nak baks gtr', '## درباره این قهوه

ناک باکس گتر

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 250000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/nak-baks-gtr-1.jpg,/images/imported/nak-baks-gtr-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'گتر', 'geter');
INSERT INTO public.products VALUES ('d6bf20f7-7a69-42b7-812b-7232bd506450', 'tmpr-gtr-sayz-58', 'تمپر گتر سایز ۵۸', 'tmpr gtr sayz 58', '## درباره این قهوه

تمپر گتر سایز ۵۸

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/tmpr-gtr-sayz-58-1.jpg,/images/imported/tmpr-gtr-sayz-58-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'گتر', 'geter');
INSERT INTO public.products VALUES ('fc6defa6-e0e3-47c4-8a60-9377fa49e5b8', 'nak-baks-bzrg-bvmbr', 'ناک باکس بزرگ بومبر', 'nak baks bzrg bvmbr', '## درباره این قهوه

ناک باکس بزرگ بومبر

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/nak-baks-bzrg-bvmbr-1.jpg,/images/imported/nak-baks-bzrg-bvmbr-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'بومبر', 'bomber');
INSERT INTO public.products VALUES ('4516e6db-9deb-48a2-90ef-a29ea181ccbc', 'danh-ghhvh-rbvsta-100-kvly-ghrmz', 'دانه قهوه ربوستا ۱۰۰٪ کولی (قرمز)', 'danh ghhvh rbvsta 100 kvly ghrmz', '## درباره این قهوه

دانه قهوه ربوستا ۱۰۰% کولی (قرمز)

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱۰۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 1250000, "weight_g": 100}]', 25, false, false, 'f4d6631c-4014-451c-8ca0-974ead0d0cb5', '{/images/imported/danh-ghhvh-rbvsta-100-kvly-ghrmz-1.png,/images/imported/danh-ghhvh-rbvsta-100-kvly-ghrmz-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'کولی', 'koli');
INSERT INTO public.products VALUES ('bcc3818a-826e-4c65-a1a7-c8a954db7a37', 'danh-ghhvh-przydnt-mvkarabya-1-kylvgrm', 'دانه قهوه پرزیدنت موکارابیا - ۱ کیلوگرم', 'danh ghhvh przydnt mvkarabya 1 kylvgrm', '## درباره این قهوه

دانه قهوه پرزیدنت موکارابیا - ۱ کیلوگرم

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 3000004, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-przydnt-mvkarabya-1-kylvgrm-1.jpg,/images/imported/danh-ghhvh-przydnt-mvkarabya-1-kylvgrm-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'موکارابیا', 'mokarabia');
INSERT INTO public.products VALUES ('c1a178d3-8ce9-4305-b4af-a90189cfb088', 'kafy-myks-ltra-sadh-2-kylvgrmy', 'کافی میکس لترا ساده ۲ کیلوگرمی', 'kafy myks ltra sadh 2 kylvgrmy', '## درباره این قهوه

کافی میکس لترا ساده 2 کیلوگرمی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, 'b557c697-8931-4ab1-bd01-2f64bd8ba0ee', '{/images/imported/kafy-myks-ltra-sadh-2-kylvgrmy-1.jpg,/images/imported/kafy-myks-ltra-sadh-2-kylvgrmy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'لترا', 'letra');
INSERT INTO public.products VALUES ('9c262ee4-c20d-4b6d-b0e1-68915e9b0aef', 'danh-ghhvh-70-rvbvsta-kvly-sbz', 'دانه قهوه ۷۰٪ روبوستا کولی ( سبز)', 'danh ghhvh 70 rvbvsta kvly sbz', '## درباره این قهوه

دانه قهوه ۷۰% روبوستا کولی ( سبز)

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 1310000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-70-rvbvsta-kvly-sbz-1.png,/images/imported/danh-ghhvh-70-rvbvsta-kvly-sbz-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'کولی', 'koli');
INSERT INTO public.products VALUES ('3a4cd803-b8e9-422b-b359-009c5c897ad4', 'danh-ghhvh-90-rvbvsta-kvly-zrd', 'دانه قهوه ۹۰٪ روبوستا کولی (زرد)', 'danh ghhvh 90 rvbvsta kvly zrd', '## درباره این قهوه

دانه قهوه ۹۰% روبوستا کولی (زرد)

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 1290000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-90-rvbvsta-kvly-zrd-1.png,/images/imported/danh-ghhvh-90-rvbvsta-kvly-zrd-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'کولی', 'koli');
INSERT INTO public.products VALUES ('7c297c94-6952-4b89-b991-b70ac32804cc', 'nak-baks-bvmr', 'ناک باکس بومر', 'nak baks bvmr', '## درباره این قهوه

ناک باکس بومر

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/nak-baks-bvmr-1.jpg,/images/imported/nak-baks-bvmr-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'بومبر', 'bomber');
INSERT INTO public.products VALUES ('fbad6fcd-23cb-48ba-9da8-7f35ef5a1280', 'maya-shstshvy-yk-lytry-avrganyk-pvly-kf', 'مایع شستشوی یک لیتری اورگانیک پولی کف', 'maya shstshvy yk lytry avrganyk pvly kf', '## درباره این قهوه

مایع شستشوی یک لیتری اورگانیک پولی کف

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 1441000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/maya-shstshvy-yk-lytry-avrganyk-pvly-kf-1.png,/images/imported/maya-shstshvy-yk-lytry-avrganyk-pvly-kf-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'پولی کف', 'polykaf');
INSERT INTO public.products VALUES ('36cb422d-bd7d-446c-a837-b786975eff68', 'pvdr-900-grmy-bk-vash-pvly-kf', 'پودر ۹۰۰ گرمی بک واش پولی کف', 'pvdr 900 grmy bk vash pvly kf', '## درباره این قهوه

پودر ۹۰۰ گرمی بک واش پولی کف

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 1488000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/pvdr-900-grmy-bk-vash-pvly-kf-1.png,/images/imported/pvdr-900-grmy-bk-vash-pvly-kf-2.png}', 0.0, '2026-11-28 07:56:56.817018+00', 'پولی کف', 'polykaf');
INSERT INTO public.products VALUES ('9822ae04-8635-4d71-945f-7501fbac366a', 'ktl-brghy-flv-mdl-stagg-ekg', 'کتل برقی فلو مدل Stagg EKG', 'ktl brghy flv mdl stagg ekg', '## درباره این قهوه

کتل برقی فلو مدل Stagg EKG

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 23900000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/ktl-brghy-flv-mdl-stagg-ekg-1.jpg,/images/imported/ktl-brghy-flv-mdl-stagg-ekg-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'فلو', 'fellow');
INSERT INTO public.products VALUES ('304b7ad7-3f8c-480f-8e43-2f78b5edc37b', 'fyltr-kaghzy-kldbrv-tady', 'فیلتر کاغذی کلدبرو تادی', 'fyltr kaghzy kldbrv tady', '## درباره این قهوه

فیلتر کاغذی کلدبرو تادی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 3750000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/fyltr-kaghzy-kldbrv-tady-1.jpg,/images/imported/fyltr-kaghzy-kldbrv-tady-2.png}', 0.0, '2026-11-28 07:56:56.817018+00', 'تادی', 'toddy');
INSERT INTO public.products VALUES ('61d2625c-a994-4538-af2f-2e1ba74d3320', 'danh-ghhvh-rychard-fvl-kafyyn', 'دانه قهوه ریچارد فول کافئین', 'danh ghhvh rychard fvl kafyyn', '## درباره این قهوه

دانه قهوه ریچارد فول کافئین

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 1275000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-rychard-fvl-kafyyn-1.jpg,/images/imported/danh-ghhvh-rychard-fvl-kafyyn-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('7d8810c8-561a-4aad-92fa-67b7b94117c0', 'hat-chaklt-santvs', 'هات چاکلت سانتوس', 'hat chaklt santvs', '## درباره این قهوه

هات چاکلت سانتوس

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, 'b557c697-8931-4ab1-bd01-2f64bd8ba0ee', '{/images/imported/hat-chaklt-santvs-1.jpg,/images/imported/hat-chaklt-santvs-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('b22bf934-9b5e-4260-a7a2-43cb8c0cf22c', 'macha-50-grmy', 'ماچا ۵۰ گرمی', 'macha 50 grmy', '## درباره این قهوه

ماچا ۵۰ گرمی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۵۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 72000050, "weight_g": 50}]', 25, true, false, '14f96c29-1445-4c6f-a786-29ea51540768', '{/images/imported/macha-50-grmy-1.jpg,/images/imported/macha-50-grmy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('530674e0-ce9b-4f02-b618-c7cf64c3da22', 'chay-macha-100-grmy', 'چای ماچا ۱۰۰ گرمی', 'chay macha 100 grmy', '## درباره این قهوه

چای ماچا ۱۰۰ گرمی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱۰۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 1390000, "weight_g": 100}]', 25, false, false, '14f96c29-1445-4c6f-a786-29ea51540768', '{/images/imported/chay-macha-100-grmy-1.jpg,/images/imported/chay-macha-100-grmy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('0af3e153-3c9e-4aa9-9245-8ecccced333c', 'danh-ghhvh-gbry-70-drsd-rbvsta', 'دانه قهوه گبری ۷۰ درصد ربوستا', 'danh ghhvh gbry 70 drsd rbvsta', '## درباره این قهوه

دانه قهوه گبری ۷۰ درصد ربوستا

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 1510000, "weight_g": 1000}]', 25, false, false, 'f4d6631c-4014-451c-8ca0-974ead0d0cb5', '{/images/imported/danh-ghhvh-gbry-70-drsd-rbvsta-1.jpg,/images/imported/danh-ghhvh-gbry-70-drsd-rbvsta-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('15817ad6-17e2-4aec-9342-395cfe635266', 'chay-macha-1-kylvgrmy', 'چای ماچا ۱ کیلوگرمی', 'chay macha 1 kylvgrmy', '## درباره این قهوه

چای ماچا ۱ کیلوگرمی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 1050000, "weight_g": 1000}]', 25, false, false, '14f96c29-1445-4c6f-a786-29ea51540768', '{/images/imported/chay-macha-1-kylvgrmy-1.jpg,/images/imported/chay-macha-1-kylvgrmy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('dafba716-53dc-452b-be31-533a3f62225d', 'mvkapat', 'موکاپات', 'mvkapat', '## درباره این قهوه

موکاپات یکی از وسیله های کوچک و قابل حمل برادی تهیه اسپرسو است که در مقایسه با دستگاه اسپرسوساز، کیفیت بسیار بالایی دارد.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/mvkapat-1.jpg,/images/imported/mvkapat-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('ab21cb23-1f69-48a6-ace5-83e73ca6d895', 'rsvb-zday-ykhsaz-mashyn-zrfshvyy-v-stvh-flzy', 'رسوب زدای یخساز ، ماشین ظرفشویی و سطوح فلزی', 'rsvb zday ykhsaz mashyn zrfshvyy v stvh flzy', '## درباره این قهوه

رسوب زدای یخساز، ماشین ظرفشویی و سطوح فلزی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 420000, "weight_g": 1000}]', 25, true, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/rsvb-zday-ykhsaz-mashyn-zrfshvyy-v-stvh-flzy-1.jpg,/images/imported/rsvb-zday-ykhsaz-mashyn-zrfshvyy-v-stvh-flzy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('507dcf26-93c5-4441-b119-8fb06d4f49f9', 'aspry-tmyz-knndh-asyab-ghhvh-hvpr', 'اسپری تمیز کننده اسیاب قهوه هوپر', 'aspry tmyz knndh asyab ghhvh hvpr', '## درباره این قهوه

اسپری تمیز کننده اسیاب قهوه هوپر

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/aspry-tmyz-knndh-asyab-ghhvh-hvpr-1.jpg,/images/imported/aspry-tmyz-knndh-asyab-ghhvh-hvpr-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('39f831fd-f747-4d17-be82-6956bb4043db', 'pychr-trh-mvtv', 'پیچر طرح موتو', 'pychr trh mvtv', '## درباره این قهوه

پیچر طرح موتو

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 480000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/pychr-trh-mvtv-1.jpg,/images/imported/pychr-trh-mvtv-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('8285a0ba-a2b6-4459-8dd1-480560bf2f5f', 'flask-astyl-drb-chvby', 'فلاسک استیل درب چوبی', 'flask astyl drb chvby', '## درباره این قهوه

خرید فلاسک استیل درب چوبی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/flask-astyl-drb-chvby-1.jpg,/images/imported/flask-astyl-drb-chvby-2.png}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('7597adb8-616a-4ca4-a47e-dbeb2b915d27', 'flask-astyl-asprt', 'فلاسک استیل اسپرت', 'flask astyl asprt', '## درباره این قهوه

فلاسک استیل اسپرت

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/flask-astyl-asprt-1.jpg,/images/imported/flask-astyl-asprt-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('b97e9826-d58a-4a88-9618-c3dd9d26d7b0', 'frnch-prs', 'فرنچ پرس', 'frnch prs', '## درباره این قهوه

فرنچ پرس

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/frnch-prs-1.jpg,/images/imported/frnch-prs-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('3e98293f-a69b-4ab0-938d-56da77204a6f', 'nak-baks', 'ناک باکس', 'nak baks', '## درباره این قهوه

ناک باکس یکی از ضروری تری لوازم اکسسوری در کنار دستگاه اسپرسوساز شما به شما می رود که از این طریق می توانید استفاده بهینه ای از تفاله قهوه خود کنید

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/nak-baks-1.jpg,/images/imported/nak-baks-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('5e809575-b78f-4e17-98bd-bc48159b9362', 'tmpr-ghhvh', 'تمپر قهوه', 'tmpr ghhvh', '## درباره این قهوه

تمپر قهوه

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/tmpr-ghhvh-1.jpg,/images/imported/tmpr-ghhvh-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('48879270-f36a-4144-ac2b-17055583f661', 'asyab-dsty-ghhvh-payh-chvby', 'اسیاب دستی قهوه پایه چوبی', 'asyab dsty ghhvh payh chvby', '## درباره این قهوه

اسیاب دستی قهوه پایه چوبی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 7693000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/asyab-dsty-ghhvh-payh-chvby-1.jpg,/images/imported/asyab-dsty-ghhvh-payh-chvby-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('2c0256ac-acf4-418a-8038-0a635bdd7d76', 'ghhvh-jvsh-msy-mdl-jzvh-3-nfrh', 'قهوه جوش مسی مدل جذوه ۳ نفره', 'ghhvh jvsh msy mdl jzvh 3 nfrh', '## درباره این قهوه

قهوه جوش مسی مدل جذوه ۳ نفره

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/ghhvh-jvsh-msy-mdl-jzvh-3-nfrh-1.jpg,/images/imported/ghhvh-jvsh-msy-mdl-jzvh-3-nfrh-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('b8797fd7-63b7-4147-b755-2100e00a54cb', 'ghhvh-jvsh-msy-4-nfrh', 'قهوه جوش مسی ۴ نفره', 'ghhvh jvsh msy 4 nfrh', '## درباره این قهوه

قهوه جوش مسی ۴ نفره

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/ghhvh-jvsh-msy-4-nfrh-1.jpg,/images/imported/ghhvh-jvsh-msy-4-nfrh-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('0b79bd60-07f0-4191-a3fe-2b8135d3a40b', 'danh-ghhvh-rvbvsta-chryaa', 'دانه قهوه روبوستا چریAA', 'danh ghhvh rvbvsta chryaa', '## درباره این قهوه

دانه قهوه روبوستا چریAA

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ترکیبی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ترکیبی', 'متوسط', NULL, '{}', '[{"price": 3000000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-rvbvsta-chryaa-1.jpg,/images/imported/danh-ghhvh-rvbvsta-chryaa-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('9d353e23-3c5c-423b-8e6b-14b65f5ac879', 'ghhvh-shnl-ghrmzy-100-arbyka', 'قهوه شنل قرمزی ۱۰۰٪ عربیکا', 'ghhvh shnl ghrmzy 100 arbyka', '## درباره این قهوه

دانه قهوه شنل قرمزی ۱۰۰% عربیکا، ۱ کیلوگرمی، ترش ترین قهوه‌لند، با طعم بی نظیر خود تمامی انتظارات شما را از یک فنجان قهوه لذیذ برآورده می کند.

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱۰۰ گرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 2669000, "weight_g": 100}]', 25, false, false, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/ghhvh-shnl-ghrmzy-100-arbyka-1.jpg,/images/imported/ghhvh-shnl-ghrmzy-100-arbyka-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('932f9d86-35ae-467e-aec5-669788f7cb9c', 'danh-100-arbyka-klmbya-santvs', 'دانه ۱۰۰٪ عربیکا کلمبیا سانتوس', 'danh 100 arbyka klmbya santvs', '## درباره این قهوه

دانه 100% عربیکا کلمبیا سانتوس

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | کلمبیا |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'کلمبیا', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/danh-100-arbyka-klmbya-santvs-1.jpg,/images/imported/danh-100-arbyka-klmbya-santvs-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('6dfb533e-a9ab-40be-be25-24455d7d9b54', 'lyvan-ykbar-msrf-220-sy-sy', 'لیوان یکبار مصرف ۲۲۰ سی سی', 'lyvan ykbar msrf 220 sy sy', '## درباره این قهوه

لیوان یکبار مصرف 220 سی سی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 2550255, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/lyvan-ykbar-msrf-220-sy-sy-1.jpg,/images/imported/lyvan-ykbar-msrf-220-sy-sy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('d65204cc-12ab-4b7f-a611-56c182a06f47', 'rkv-kafy-3-1', 'رکو کافی ۳*۱', 'rkv kafy 3 1', '## درباره این قهوه

رکو کافی 3*1

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, 'b557c697-8931-4ab1-bd01-2f64bd8ba0ee', '{/images/imported/rkv-kafy-3-1-1.jpg,/images/imported/rkv-kafy-3-1-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('e4b5954e-6adf-4e78-a120-f7f4903d4a68', 'hat-chaklt-dark-1-kylv-grmy', 'هات چاکلت دارک ۱ کیلو گرمی', 'hat chaklt dark 1 kylv grmy', '## درباره این قهوه

هات چاکلت دارک 1 کیلو گرمی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | تیره |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'تیره', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, 'b557c697-8931-4ab1-bd01-2f64bd8ba0ee', '{/images/imported/hat-chaklt-dark-1-kylv-grmy-1.jpg,/images/imported/hat-chaklt-dark-1-kylv-grmy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('58573f2d-b94f-4138-92a2-ae9557be0a99', 'bskt-sayz-85', 'بسکت سایز ۸۵', 'bskt sayz 85', '## درباره این قهوه

بسکت سایز 85

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 18000085, "weight_g": 1000}]', 25, true, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/bskt-sayz-85-1.jpg,/images/imported/bskt-sayz-85-2.png}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('cafb63f8-455c-4d0c-a67b-13ebb05319b0', 'srvr-700-myl-shyshh-ay', 'سرور ۷۰۰ میل شیشه ای', 'srvr 700 myl shyshh ay', '## درباره این قهوه

سرور 700 میل شیشه ای

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 5390007, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/srvr-700-myl-shyshh-ay-1.jpg,/images/imported/srvr-700-myl-shyshh-ay-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('95a18d3a-bc23-4dd8-8cdf-ed6aeaec9539', 'srvr-1000-myl-shyshh-ay', 'سرور ۱۰۰۰ میل شیشه ای', 'srvr 1000 myl shyshh ay', '## درباره این قهوه

سرور 1000 میل شیشه ای

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 5500001, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/srvr-1000-myl-shyshh-ay-1.jpg,/images/imported/srvr-1000-myl-shyshh-ay-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('b562759d-9d43-4e38-8b65-5a300be2811b', 'fnjan-v60-ghhvh', 'فنجان v۶۰ قهوه', 'fnjan v60 ghhvh', '## درباره این قهوه

فنجان v60 قهوه

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 42500060, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/fnjan-v60-ghhvh-1.jpg,/images/imported/fnjan-v60-ghhvh-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('4dc583b8-4933-40ba-9d4c-0cc8f40395fe', 'asyab-sramyky-grd-513', 'آسیاب سرامیکی گرد ۵۱۳', 'asyab sramyky grd 513', '## درباره این قهوه

آسیاب سرامیکی گرد 513

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/asyab-sramyky-grd-513-1.jpg,/images/imported/asyab-sramyky-grd-513-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('09e2c855-6e0a-442c-b473-36b74d3a80d1', 'ghhvh-jvsh-v-asprsv-saz-dsty-mdl-2-cup', 'قهوه جوش و اسپرسو ساز دستی مدل ۲ Cup', 'ghhvh jvsh v asprsv saz dsty mdl 2 cup', '## درباره این قهوه

قهوه جوش و اسپرسو ساز دستی مدل 2 Cup

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/ghhvh-jvsh-v-asprsv-saz-dsty-mdl-2-cup-1.jpg,/images/imported/ghhvh-jvsh-v-asprsv-saz-dsty-mdl-2-cup-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('fe8a69a5-944f-4962-a4a8-a3f9a4c5e07d', 'ghhvh-jvsh-v-asprsv-saz-dsty-mdl-3-cup', 'قهوه جوش و اسپرسو ساز دستی مدل ۳ Cup', 'ghhvh jvsh v asprsv saz dsty mdl 3 cup', '## درباره این قهوه

قهوه جوش و اسپرسو ساز دستی مدل 3 Cup

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 150000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/ghhvh-jvsh-v-asprsv-saz-dsty-mdl-3-cup-1.jpg,/images/imported/ghhvh-jvsh-v-asprsv-saz-dsty-mdl-3-cup-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('f28acb5e-d7ee-471f-af6a-215dff349ef2', 'frnch-prs-shyshh-ay-klasyk-350ml', 'فرنچ ‌پرس شیشه ای کلاسیک ۳۵۰ml', 'frnch prs shyshh ay klasyk 350ml', '## درباره این قهوه

فرنچ ‌پرس شیشه ای کلاسیک 350ml

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/frnch-prs-shyshh-ay-klasyk-350ml-1.jpg,/images/imported/frnch-prs-shyshh-ay-klasyk-350ml-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('0efb2805-e98b-412f-8974-f164c0fa48f3', 'frnch-prs-shyshh-ay-klasyk-350ml-2', 'فرنچ ‌پرس شیشه ای کلاسیک ۳۵۰ml', 'frnch prs shyshh ay klasyk 350ml 2', '## درباره این قهوه

فرنچ ‌پرس شیشه ای کلاسیک 350ml

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 450000, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/frnch-prs-shyshh-ay-klasyk-350ml-2-1.jpg,/images/imported/frnch-prs-shyshh-ay-klasyk-350ml-2-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('de65fcde-1556-46a2-ad81-57f0e055b580', 'lyvan-ykbar-msrf-360-sy-sy', 'لیوان یکبار مصرف ۳۶۰ سی سی', 'lyvan ykbar msrf 360 sy sy', '## درباره این قهوه

لیوان یکبار مصرف 360 سی سی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 3000007, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/lyvan-ykbar-msrf-360-sy-sy-1.jpg,/images/imported/lyvan-ykbar-msrf-360-sy-sy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('b473581e-97eb-4d7c-ac5b-016378c76b01', 'lyvan-ykbar-msrf-180-sy-sy', 'لیوان یکبار مصرف ۱۸۰ سی سی', 'lyvan ykbar msrf 180 sy sy', '## درباره این قهوه

لیوان یکبار مصرف 180 سی سی

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | نامشخص |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'نامشخص', 'متوسط', NULL, '{}', '[{"price": 3000000, "weight_g": 1000}]', 25, false, false, '4d34496b-2bda-4685-a1b6-9bd1166fb659', '{/images/imported/lyvan-ykbar-msrf-180-sy-sy-1.jpg,/images/imported/lyvan-ykbar-msrf-180-sy-sy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('f793cf34-864a-4404-9132-1898bcaa9920', 'danh-ghhvh-andvnzy-1kylvgrmy', 'دانه قهوه اندونزی ۱کیلوگرمی', 'danh ghhvh andvnzy 1kylvgrmy', '## درباره این قهوه

دانه قهوه اندونزی | برای خرید دانه قهوه اندونزی بصورت عمده میتوانید با کارشناسان ما در ارتباط باشید ( قهوه‌لند )

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | اندونزی |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'اندونزی', 'متوسط', NULL, '{}', '[{"price": 12800001, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-andvnzy-1kylvgrmy-1.jpg,/images/imported/danh-ghhvh-andvnzy-1kylvgrmy-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('d66fde33-f1a1-4d45-b66f-dc705cc93f99', 'danh-ghhvh-vytnam-rvbsta-1-kylvgrm', 'دانه قهوه ویتنام روبستا ۱ کیلوگرم', 'danh ghhvh vytnam rvbsta 1 kylvgrm', '## درباره این قهوه

دانه قهوه ویتنام روبستا ۱ کیلوگرم

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | ویتنام |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'ویتنام', 'متوسط', NULL, '{}', '[{"price": 12200001, "weight_g": 1000}]', 25, false, false, '6fccf1bd-1459-45d8-aa2b-57832177aa52', '{/images/imported/danh-ghhvh-vytnam-rvbsta-1-kylvgrm-1.jpg,/images/imported/danh-ghhvh-vytnam-rvbsta-1-kylvgrm-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');
INSERT INTO public.products VALUES ('ee1c36d1-17a7-457a-9b5f-ddbee16919bf', 'danh-ghhvh-arbyka-tanzanya', 'دانه قهوه عربیکا تانزانیا', 'danh ghhvh arbyka tanzanya', '## درباره این قهوه

دانه قهوه عربیکا تانزانیا

## مشخصات در یک نگاه

| ویژگی | مقدار |
| --- | --- |
| درجه رُست | متوسط |
| خاستگاه | تانزانیا |
| روش فرآوری | — |
| وزن‌های موجود | ۱ کیلوگرم |
| نت‌های طعمی | — |

## نگهداری و استفاده

- بسته را پس از باز کردن در ظرف درب‌دار و دور از نور و رطوبت نگه دارید.
- برای حفظ عطر، قهوه را به‌اندازه مصرف یک تا دو هفته آسیاب کنید.
- بهترین زمان مصرف تا ۸ هفته پس از تاریخ رُست است.', 'تانزانیا', 'متوسط', NULL, '{}', '[{"price": 2310000, "weight_g": 1000}]', 25, false, false, '827cca48-1df7-4c3d-b9d3-5bff90c804e0', '{/images/imported/danh-ghhvh-arbyka-tanzanya-1.jpg,/images/imported/danh-ghhvh-arbyka-tanzanya-2.jpg}', 0.0, '2026-11-28 07:56:56.817018+00', 'قهوه‌لند', 'ghahveland');


--
-- Data for Name: tags; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.tags VALUES ('10eba707-c58c-4784-b036-07797a531148', 'تک‌خاستگاه', 'single-origin', '2026-11-28 06:28:16.87483+00');
INSERT INTO public.tags VALUES ('7aa53dc5-8cba-44c1-8429-40b8710b057f', 'اسپرسو', 'espresso', '2026-11-28 06:28:16.87483+00');
INSERT INTO public.tags VALUES ('529373ae-313c-4b07-9866-27234a813382', 'فیلتر', 'filter', '2026-11-28 06:28:16.87483+00');
INSERT INTO public.tags VALUES ('ec5b560c-9f80-498c-a7c3-78d1638ed733', 'میوه‌ای', 'fruity', '2026-11-28 06:28:16.87483+00');
INSERT INTO public.tags VALUES ('3fdf37b1-5c80-419f-9d8e-742de7504c16', 'شکلاتی', 'chocolatey', '2026-11-28 06:28:16.87483+00');
INSERT INTO public.tags VALUES ('2ad45c55-4d23-4dd3-8b96-7e84586bba1a', 'میکس', 'blend', '2026-11-28 06:28:16.87483+00');
INSERT INTO public.tags VALUES ('7c794d0d-0802-4dfc-8795-4656fdcc20de', 'دیکف', 'decaf', '2026-11-28 06:28:16.87483+00');
INSERT INTO public.tags VALUES ('4fefafa9-8196-4adb-9a09-83432edd9f25', 'ارگانیک', 'organic', '2026-11-28 06:28:16.87483+00');


--
-- Data for Name: product_tags; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- PostgreSQL database dump complete
--

-- ===========================================================================
--  Recent additions (mirrors 20261128000012_site_content.sql and
--  20261128000013_tickets.sql). Kept at the end so this single file always
--  produces a database that matches the current app code.
-- ===========================================================================

-- 1) Editable page copy (hero, about, FAQ, contact)
ALTER TABLE public.contact_messages
    ADD COLUMN IF NOT EXISTS status text DEFAULT 'open'::text NOT NULL,
    ADD COLUMN IF NOT EXISTS reply text,
    ADD COLUMN IF NOT EXISTS replied_at timestamp with time zone,
    ADD COLUMN IF NOT EXISTS updated_at timestamp with time zone DEFAULT now() NOT NULL;

ALTER TABLE ONLY public.contact_messages
    DROP CONSTRAINT IF EXISTS contact_messages_status_check;
ALTER TABLE ONLY public.contact_messages
    ADD CONSTRAINT contact_messages_status_check
    CHECK (status = ANY (ARRAY['open'::text, 'answered'::text, 'closed'::text]));

CREATE INDEX IF NOT EXISTS contact_messages_status_idx
    ON public.contact_messages USING btree (status, created_at DESC);

CREATE POLICY "contact update admin" ON public.contact_messages
    FOR UPDATE USING (public.is_admin()) WITH CHECK (public.is_admin());

CREATE POLICY "contact delete admin" ON public.contact_messages
    FOR DELETE USING (public.is_admin());

CREATE TABLE IF NOT EXISTS public.site_content (
    key text NOT NULL,
    data jsonb DEFAULT '{}'::jsonb NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE public.site_content ENABLE ROW LEVEL SECURITY;

CREATE POLICY "site content public read" ON public.site_content
    FOR SELECT USING (true);

CREATE POLICY "site content admin write" ON public.site_content
    USING (public.is_admin()) WITH CHECK (public.is_admin());

GRANT ALL ON public.site_content TO anon, authenticated, service_role;

CREATE FUNCTION public.submit_ticket(p_name text, p_email text, p_phone text, p_subject text, p_body text)
    RETURNS text
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
DECLARE
  v_id uuid;
BEGIN
  IF coalesce(trim(p_name), '') = '' OR coalesce(trim(p_body), '') = '' THEN
    RAISE EXCEPTION 'name and body are required';
  END IF;

  INSERT INTO public.contact_messages (name, email, phone, subject, body)
  VALUES (
    trim(p_name),
    nullif(trim(coalesce(p_email, '')), ''),
    nullif(trim(coalesce(p_phone, '')), ''),
    coalesce(nullif(trim(coalesce(p_subject, '')), ''), 'سایر'),
    trim(p_body)
  )
  RETURNING id INTO v_id;

  RETURN v_id::text;
END;
$$;

GRANT EXECUTE ON FUNCTION public.submit_ticket(text, text, text, text, text)
    TO anon, authenticated, service_role;

commit;
