create type order_status as enum ('pending', 'paid', 'shipped', 'delivered', 'cancelled');

create table orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  status order_status not null default 'pending',
  total_cents integer not null default 0 check (total_cents >= 0),
  shipping_name text not null,
  shipping_address text not null,
  shipping_city text not null,
  shipping_postal_code text not null,
  shipping_country text not null,
  created_at timestamptz not null default now()
);

create table order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references orders (id) on delete cascade,
  variant_id uuid not null references product_variants (id),
  product_name text not null,
  variant_label text not null,
  unit_price_cents integer not null check (unit_price_cents >= 0),
  quantity integer not null check (quantity > 0)
);

create index orders_user_id_created_at_idx on orders (user_id, created_at desc);
create index order_items_order_id_idx on order_items (order_id);

alter table orders enable row level security;
alter table order_items enable row level security;

create policy "Users can read their own orders"
  on orders for select to authenticated
  using (user_id = (select auth.uid()));

create policy "Users can read items of their own orders"
  on order_items for select to authenticated
  using (
    exists (
      select 1 from orders
      where orders.id = order_items.order_id
        and orders.user_id = (select auth.uid())
    )
  );

grant select on orders, order_items to authenticated;