-- GhahveLand payment & order helpers
-- =====================================================

-- Atomically mark an order as paid and decrement product stock.
-- Returns true if the order existed and was in pending_payment state.
create or replace function public.mark_order_paid(p_authority text, p_ref_id text)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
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
