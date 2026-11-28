-- Normalize product titles to Persian digits for typographic consistency.
update public.products
set name = translate(name, '0123456789%', '۰۱۲۳۴۵۶۷۸۹٪')
where name ~ '[0-9%]';
