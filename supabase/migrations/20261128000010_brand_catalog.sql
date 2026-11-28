-- Brands become first-class records: editable in the admin panel, with logos.
-- products.brand_slug already holds the brand key, so we link it by slug.

create table if not exists public.brands (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  logo_url text,
  description text not null default '',
  website text,
  sort int not null default 0,
  created_at timestamptz not null default now()
);

alter table public.brands enable row level security;

drop policy if exists "brands public read" on public.brands;
create policy "brands public read" on public.brands
  for select using (true);

drop policy if exists "brands admin write" on public.brands;
create policy "brands admin write" on public.brands
  for all using (public.is_admin()) with check (public.is_admin());

create index if not exists brands_sort_idx on public.brands (sort);

-- seed one row per brand currently used by the catalog
insert into public.brands (name, slug)
select distinct brand, brand_slug from public.products where brand_slug <> ''
on conflict (slug) do nothing;

insert into public.brands (name, slug)
values ('قهوه‌لند', 'ghahveland')
on conflict (slug) do nothing;

-- link products to brands (renaming a brand slug ripples through products)
alter table public.products
  drop constraint if exists products_brand_fk;
alter table public.products
  add constraint products_brand_fk
  foreign key (brand_slug) references public.brands (slug)
  on update cascade on delete restrict;

-- keep the denormalised product.brand label in sync with the brand record
create or replace function public.sync_product_brand_name()
returns trigger
language plpgsql
as $$
begin
  update public.products
     set brand = new.name
   where brand_slug in (new.slug, old.slug);
  return new;
end;
$$;

drop trigger if exists brands_sync_product_name on public.brands;
create trigger brands_sync_product_name
after update of name, slug on public.brands
for each row execute function public.sync_product_brand_name();

-- storage bucket for brand logos
insert into storage.buckets (id, name, public)
values ('brands', 'brands', true)
on conflict (id) do update set public = excluded.public;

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
