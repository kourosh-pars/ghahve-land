-- ===========================================================================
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

commit;

-- ===========================================================================
--  Sanity check — expect 8 rows with the right columns / 1 function
-- ===========================================================================
select table_name, string_agg(column_name, ', ' order by ordinal_position) as columns
from information_schema.columns
where table_schema = 'public'
  and table_name in ('site_content', 'contact_messages')
group by table_name;

select p.proname as function_name, pg_get_function_identity_arguments(p.oid) as args
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public' and p.proname = 'submit_ticket';

select tablename, policyname, cmd
from pg_policies
where schemaname = 'public'
  and tablename in ('site_content', 'contact_messages')
order by tablename, policyname;
