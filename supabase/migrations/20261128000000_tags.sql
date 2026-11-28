-- GhahveLand tags (product labels/filters)
-- =====================================================

create table public.tags (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  created_at timestamptz not null default now()
);

create table public.product_tags (
  product_id uuid not null references public.products (id) on delete cascade,
  tag_id uuid not null references public.tags (id) on delete cascade,
  primary key (product_id, tag_id)
);

-- -------------------------------------------------------------
-- RLS: public read, admin write
-- -------------------------------------------------------------
alter table public.tags enable row level security;
alter table public.product_tags enable row level security;

create policy "tags public read" on public.tags for select using (true);
create policy "tags admin write" on public.tags for all
  using (public.is_admin()) with check (public.is_admin());

create policy "product_tags public read" on public.product_tags for select using (true);
create policy "product_tags admin write" on public.product_tags for all
  using (public.is_admin()) with check (public.is_admin());

-- -------------------------------------------------------------
-- Seed tags + assignments
-- -------------------------------------------------------------
insert into public.tags (name, slug) values
  ('تک‌خاستگاه', 'single-origin'),
  ('اسپرسو', 'espresso'),
  ('فیلتر', 'filter'),
  ('میوه‌ای', 'fruity'),
  ('شکلاتی', 'chocolatey'),
  ('میکس', 'blend'),
  ('دیکف', 'decaf'),
  ('ارگانیک', 'organic')
on conflict (slug) do nothing;

insert into public.product_tags (product_id, tag_id)
select p.id, t.id from public.products p, public.tags t
where (p.slug = 'ethiopia-yirgacheffe' and t.slug in ('single-origin', 'filter', 'fruity', 'organic'))
   or (p.slug = 'kenya-aa' and t.slug in ('single-origin', 'filter', 'fruity'))
   or (p.slug = 'costa-rica-tarrazu' and t.slug in ('single-origin', 'filter', 'fruity'))
   or (p.slug = 'colombia-supremo' and t.slug in ('single-origin', 'espresso', 'filter', 'chocolatey'))
   or (p.slug = 'brazil-santos' and t.slug in ('single-origin', 'espresso', 'chocolatey'))
   or (p.slug = 'sumatra-mandheling' and t.slug in ('single-origin', 'espresso', 'chocolatey'))
   or (p.slug = 'guatemala-antigua' and t.slug in ('single-origin', 'filter', 'chocolatey'))
   or (p.slug = 'india-monsoon-malabar' and t.slug in ('single-origin', 'espresso'))
   or (p.slug = 'vietnam-robusta' and t.slug in ('single-origin', 'espresso', 'chocolatey'))
   or (p.slug = 'uganda-robusta' and t.slug in ('single-origin', 'espresso', 'chocolatey'))
   or (p.slug = 'espresso-blend' and t.slug in ('blend', 'espresso', 'chocolatey'))
   or (p.slug = 'arabica-house-blend' and t.slug in ('blend', 'filter', 'espresso'))
on conflict (product_id, tag_id) do nothing;
