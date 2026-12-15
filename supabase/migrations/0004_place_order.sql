create or replace function public.place_order(
  p_items jsonb,
  p_shipping_name text,
  p_shipping_address text,
  p_shipping_city text,
  p_shipping_postal_code text,
  p_shipping_country text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_order_id uuid;
  v_total integer := 0;
  v_item record;
  v_variant record;
begin
  if v_user_id is null then
    raise exception 'NOT_AUTHENTICATED';
  end if;

  if p_items is null
     or jsonb_typeof(p_items) <> 'array'
     or jsonb_array_length(p_items) = 0 then
    raise exception 'EMPTY_CART';
  end if;

  if btrim(coalesce(p_shipping_name, '')) = ''
     or btrim(coalesce(p_shipping_address, '')) = ''
     or btrim(coalesce(p_shipping_city, '')) = ''
     or btrim(coalesce(p_shipping_postal_code, '')) = ''
     or btrim(coalesce(p_shipping_country, '')) = '' then
    raise exception 'INVALID_SHIPPING';
  end if;

  insert into public.orders (
    user_id, status, shipping_name, shipping_address,
    shipping_city, shipping_postal_code, shipping_country
  )
  values (
    v_user_id, 'paid', p_shipping_name, p_shipping_address,
    p_shipping_city, p_shipping_postal_code, p_shipping_country
  )
  returning id into v_order_id;

  -- One row per variant (duplicates are merged), in a fixed order so two
  -- orders can never lock the same rows in opposite order.
  for v_item in
    select
      (line ->> 'variantId')::uuid as variant_id,
      sum((line ->> 'quantity')::integer)::integer as quantity,
      max((line ->> 'expectedPriceCents')::integer) as expected_price
    from jsonb_array_elements(p_items) as line
    group by 1
    order by 1
  loop
    -- The upper limit must match MAX_PER_LINE in src/lib/cart.ts
    if v_item.quantity < 1
       or v_item.quantity > 10
       or v_item.expected_price is null then
      raise exception 'INVALID_ITEM';
    end if;

    -- Lock the variant row, so two buyers can't both take the last item
    select v.id, v.label, v.price_cents, v.stock, p.name as product_name
      into v_variant
      from public.product_variants v
      join public.products p on p.id = v.product_id
     where v.id = v_item.variant_id
       for update of v;

    if not found then
      raise exception 'VARIANT_NOT_FOUND' using detail = v_item.variant_id::text;
    end if;

    -- The browser's price is only used to notice a stale cart.
    -- The price that is charged always comes from the database.
    if v_variant.price_cents <> v_item.expected_price then
      raise exception 'PRICE_CHANGED' using detail = v_item.variant_id::text;
    end if;

    if v_variant.stock < v_item.quantity then
      raise exception 'OUT_OF_STOCK' using detail = v_item.variant_id::text;
    end if;

    update public.product_variants
       set stock = stock - v_item.quantity
     where id = v_variant.id;

    insert into public.order_items (
      order_id, variant_id, product_name, variant_label,
      unit_price_cents, quantity
    )
    values (
      v_order_id, v_variant.id, v_variant.product_name, v_variant.label,
      v_variant.price_cents, v_item.quantity
    );

    v_total := v_total + v_variant.price_cents * v_item.quantity;
  end loop;

  update public.orders set total_cents = v_total where id = v_order_id;

  return v_order_id;
end;
$$;

revoke all on function public.place_order(jsonb, text, text, text, text, text)
  from public, anon;
grant execute on function public.place_order(jsonb, text, text, text, text, text)
  to authenticated;