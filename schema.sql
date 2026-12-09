-- MiniForest production database schema (Supabase / PostgreSQL)
-- Jalankan di Supabase SQL Editor setelah membuat project.
-- Buat user admin melalui Supabase Auth, lalu atur role = 'admin' di public.profiles.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  role text not null default 'customer' check (role in ('customer','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  description text,
  size_gram integer not null default 15 check (size_gram = 15),
  price_idr integer not null default 20000 check (price_idr >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.inventory (
  product_id uuid primary key references public.products(id) on delete cascade,
  stock integer not null default 0 check (stock >= 0),
  updated_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  order_number text not null unique,
  customer_name text not null,
  whatsapp text not null,
  email text,
  shipping_address text not null,
  shipping_method text not null,
  shipping_cost_idr integer not null default 0 check (shipping_cost_idr >= 0),
  payment_method text not null,
  notes text,
  subtotal_idr integer not null check (subtotal_idr >= 0),
  discount_idr integer not null default 0 check (discount_idr >= 0),
  total_idr integer not null check (total_idr >= 0),
  payment_status text not null default 'pending'
    check (payment_status in ('pending','awaiting_verification','confirmed','failed','refunded')),
  order_status text not null default 'new'
    check (order_status in ('new','awaiting_payment','confirmed','processing','packed','shipped','completed','cancelled')),
  source text not null default 'website',
  created_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  product_name_snapshot text not null,
  size_gram_snapshot integer not null default 15,
  unit_price_idr integer not null check (unit_price_idr >= 0),
  quantity integer not null check (quantity > 0),
  subtotal_idr integer not null check (subtotal_idr >= 0)
);

create table if not exists public.qr_visits (
  id bigint generated always as identity primary key,
  source text not null default 'qrcode',
  visited_at timestamptz not null default now()
);

insert into public.products(name, description, size_gram, price_idr)
values
 ('Sakura','Aroma floral yang lembut dan menyenangkan.',15,20000),
 ('Orange','Aroma jeruk yang segar dan ceria.',15,20000),
 ('Vanilla','Aroma vanila yang lembut dan hangat.',15,20000)
on conflict (name) do update set price_idr = excluded.price_idr, size_gram = excluded.size_gram;

insert into public.inventory(product_id, stock)
select id, 0 from public.products
on conflict (product_id) do nothing;

alter table public.profiles enable row level security;
alter table public.products enable row level security;
alter table public.inventory enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.qr_visits enable row level security;

-- Public can read active catalogue and stock only.
create policy "public read active products" on public.products
for select using (is_active = true);

create policy "public read inventory" on public.inventory
for select using (true);

-- Admin-only management policies.
create policy "admin manage products" on public.products
for all using (
  exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
) with check (
  exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
);

create policy "admin manage inventory" on public.inventory
for all using (
  exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
) with check (
  exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
);

create policy "admin read profiles" on public.profiles
for select using (
  id = auth.uid() or exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
);

create policy "admin update profiles" on public.profiles
for update using (
  exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
);

create policy "admin manage orders" on public.orders
for all using (
  exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
) with check (
  exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
);

create policy "admin manage order items" on public.order_items
for all using (
  exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
) with check (
  exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
);

create policy "admin read qr visits" on public.qr_visits
for select using (
  exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
);

-- NOTE:
-- For production order creation, use a server-side Edge Function / API route with
-- service-role credentials stored only on the server. Validate product IDs, price,
-- stock, quantities and totals on the server; decrement stock transactionally.
-- Never expose the Supabase service_role key in browser code.
