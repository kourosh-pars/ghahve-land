-- Track every order status change so admins can see a full timeline.
alter table public.orders
  add column if not exists status_history jsonb not null default '[]'::jsonb;

-- backfill existing orders with their current state
update public.orders
set status_history = jsonb_build_array(
  jsonb_build_object('status', status, 'at', created_at)
)
where status_history = '[]'::jsonb;

create or replace function public.log_order_status()
returns trigger
language plpgsql
as $$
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

drop trigger if exists orders_log_status on public.orders;
create trigger orders_log_status
before insert or update of status on public.orders
for each row execute function public.log_order_status();

create index if not exists orders_status_idx on public.orders (status);
