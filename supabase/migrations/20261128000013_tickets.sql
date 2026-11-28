-- Contact form becomes a lightweight ticket system with an admin inbox.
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

-- Public RPC used by the contact page: creates the ticket and returns its id so
-- the visitor gets a tracking code (anon cannot select rows back).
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
  to anon, authenticated;
