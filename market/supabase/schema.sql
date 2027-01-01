-- SPIDER MARKET starter schema (Supabase / PostgreSQL)
-- Run in Supabase SQL Editor. Never put service_role keys in browser code.

create table if not exists public.seller_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  store_name text not null,
  country text,
  created_at timestamptz not null default now()
);

create table if not exists public.market_products (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (char_length(title) between 2 and 120),
  category text not null,
  description text not null default '',
  price_usd numeric(12,2) not null check (price_usd > 0),
  status text not null default 'draft' check (status in ('draft','active','paused','removed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists market_products_active_created_idx
  on public.market_products (status, created_at desc);
create index if not exists market_products_seller_idx
  on public.market_products (seller_id, created_at desc);

alter table public.seller_profiles enable row level security;
alter table public.market_products enable row level security;

create policy "Seller can read own profile"
on public.seller_profiles for select to authenticated
using (auth.uid() = user_id);

create policy "Seller can create own profile"
on public.seller_profiles for insert to authenticated
with check (auth.uid() = user_id);

create policy "Seller can update own profile"
on public.seller_profiles for update to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create policy "Anyone can read active products"
on public.market_products for select to anon, authenticated
using (status = 'active');

create policy "Seller can read own products"
on public.market_products for select to authenticated
using (auth.uid() = seller_id);

create policy "Seller can create own products"
on public.market_products for insert to authenticated
with check (auth.uid() = seller_id and status = 'draft');

create policy "Seller can update own products"
on public.market_products for update to authenticated
using (auth.uid() = seller_id)
with check (auth.uid() = seller_id);

create policy "Seller can delete own products"
on public.market_products for delete to authenticated
using (auth.uid() = seller_id);

-- Important: new products start as drafts. Public publishing/moderation workflow
-- should be implemented before allowing sellers to set status='active'.
