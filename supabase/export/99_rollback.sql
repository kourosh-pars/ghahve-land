-- ===========================================================================
--  GhahveLand — FULL ROLLBACK (undo an accidental import)
--
--  ⚠️  IRREVERSIBLE. This removes every object the export created in the
--     target Supabase project: all `public` tables, functions, the storage
--     policies and the auth signup trigger. Run it only on the project you
--     imported into by mistake.
--
--  HOW TO RUN
--    Dashboard → SQL Editor → paste this whole file → Run
--    or: psql "$WRONG_PROJECT_DB_URL" -v ON_ERROR_STOP=1 -f supabase/export/99_rollback.sql
--
--  It is idempotent: running it on a project that is already clean is a no-op.
--
--  NOT removed automatically:
--    • the `products` / `brands` buckets — Supabase Cloud blocks direct
--      deletes on storage tables (error 42501). Remove them in the Dashboard
--      (Storage → bucket → ⋯ → Delete bucket) AFTER running this script.
--    • auth users you created / signed up (they live in auth.users)
--    • the `pg_trgm` extension (harmless, other projects may use it)
-- ===========================================================================

begin;

-- ---------------------------------------------------------------------------
--  1) Signup trigger on auth.users (must go before public.handle_new_user())
-- ---------------------------------------------------------------------------
drop trigger if exists on_auth_user_created on auth.users;

-- ---------------------------------------------------------------------------
--  2) Storage policies
--     ⚠️ The bucket rows themselves can NOT be deleted with SQL on Supabase
--     Cloud — `storage.protect_delete()` raises 42501 ("Direct deletion from
--     storage tables is not allowed"). Delete the buckets from the Dashboard
--     (Storage → bucket → ⋯ → Delete bucket) or with the Storage API:
--        await supabase.storage.emptyBucket('products')
--        await supabase.storage.deleteBucket('products')   // repeat for 'brands'
-- ---------------------------------------------------------------------------
drop policy if exists "products bucket public read" on storage.objects;
drop policy if exists "products bucket admin insert" on storage.objects;
drop policy if exists "products bucket admin update" on storage.objects;
drop policy if exists "products bucket admin delete" on storage.objects;
drop policy if exists "brands bucket public read" on storage.objects;
drop policy if exists "brands bucket admin insert" on storage.objects;
drop policy if exists "brands bucket admin update" on storage.objects;
drop policy if exists "brands bucket admin delete" on storage.objects;

-- ---------------------------------------------------------------------------
--  3) Public functions (functions first: policies/tables reference some)
-- ---------------------------------------------------------------------------
drop function if exists public.submit_ticket(text, text, text, text, text) cascade;
drop function if exists public.sync_product_brand_name() cascade;
drop function if exists public.refresh_product_rating() cascade;
drop function if exists public.log_order_status() cascade;
drop function if exists public.mark_order_paid(text, text) cascade;
drop function if exists public.is_admin() cascade;
drop function if exists public.handle_new_user() cascade;

-- ---------------------------------------------------------------------------
--  4) Public tables (cascade also removes indexes, triggers, policies)
-- ---------------------------------------------------------------------------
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

-- ---------------------------------------------------------------------------
--  5) Migration history — so a later `supabase db push` re-applies cleanly
--     (only the rows for this project's app migrations are removed)
-- ---------------------------------------------------------------------------
do $$
begin
  if to_regclass('supabase_migrations.schema_migrations') is not null then
    delete from supabase_migrations.schema_migrations
    where version::text like '202611280000%';
  end if;
end $$;

commit;

-- ===========================================================================
--  Verification — everything below should be 0 / empty
-- ===========================================================================
select count(*) as remaining_public_tables
from information_schema.tables
where table_schema = 'public' and table_type = 'BASE TABLE';

select p.proname as remaining_function
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
order by 1;

select id as remaining_bucket from storage.buckets where id in ('products', 'brands');
-- ^ these two rows stay until you delete the buckets in Storage → Delete bucket.
--   Storage deletes are blocked in SQL on purpose (storage.protect_delete()).

-- ===========================================================================
--  OPTIONAL — only if you also want to wipe the accounts created in that
--  project (the export itself never creates users). Uncomment and run.
-- ===========================================================================
-- delete from auth.users where email in ('someone@example.com');
--
-- ===========================================================================
--  OPTIONAL — remove the pg_trgm extension as well. Leave it if unsure: it is
--  harmless and no other object depends on it after the teardown above.
-- ===========================================================================
-- drop extension if exists pg_trgm cascade;
