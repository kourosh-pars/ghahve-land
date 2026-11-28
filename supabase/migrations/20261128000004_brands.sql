-- Brands for products (used by the "popular brands" section and filters)
alter table public.products
  add column if not exists brand text not null default 'قهوه‌لند',
  add column if not exists brand_slug text not null default 'ghahveland';

-- Map known supplier brands from product titles. Order matters: more specific first.
update public.products set brand = 'موکارابیا', brand_slug = 'mokarabia'
  where name ilike '%موکارابیا%';
update public.products set brand = 'لترا', brand_slug = 'letra'
  where name ilike '%لترا%';
update public.products set brand = 'کولی', brand_slug = 'koli'
  where name ilike '%کولی%';
update public.products set brand = 'ارکو کافی', brand_slug = 'arco-coffee'
  where name ilike '%ارکو%';
update public.products set brand = 'تام کینز', brand_slug = 'tam-kinz'
  where name ilike '%تام کینز%';
update public.products set brand = 'گتر', brand_slug = 'geter'
  where name ilike '%گتر%';
update public.products set brand = 'بومبر', brand_slug = 'bomber'
  where name ilike '%بومبر%' or name ilike '%بومر%';
update public.products set brand = 'پولی کف', brand_slug = 'polykaf'
  where name ilike '%پولی کف%';
update public.products set brand = 'مومنتی', brand_slug = 'momentee'
  where name ilike '%مومنتی%';
update public.products set brand = 'رویال جازمین', brand_slug = 'royal-jasmine'
  where name ilike '%رویال جازمین%';
update public.products set brand = 'پرشین برکفست', brand_slug = 'persian-breakfast'
  where name ilike '%پرشین برکفست%';
update public.products set brand = 'فلو', brand_slug = 'fellow'
  where name ilike '%stagg%' or name ilike '%فلو%';
update public.products set brand = 'تادی', brand_slug = 'toddy'
  where name ilike '%toddy%' or name ilike '%تادی%';
update public.products set brand = 'پیرکس', brand_slug = 'pyrex'
  where name ilike '%پیرکس%';

create index if not exists products_brand_idx on public.products (brand_slug);

-- jsonb containment lookups for the weight filters (250/500/1000 g)
create index if not exists products_prices_gin
  on public.products using gin (prices jsonb_path_ops);
