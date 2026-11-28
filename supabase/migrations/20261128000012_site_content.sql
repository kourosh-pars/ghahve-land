-- Editable page copy (hero, about, FAQ, contact) managed from the admin panel.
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
