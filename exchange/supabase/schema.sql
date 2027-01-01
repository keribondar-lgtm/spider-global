-- SPIDER EXCHANGE: starter schema for Supabase
-- Run in Supabase SQL Editor. Never expose the service_role key in the browser.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Spider Member',
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "Profiles are readable by owner"
on public.profiles for select
to authenticated
using (auth.uid() = id);

create policy "Owners can update their display name"
on public.profiles for update
to authenticated
using (auth.uid() = id)
with check (auth.uid() = id);

create table if not exists public.wallets (
  user_id uuid primary key references auth.users(id) on delete cascade,
  asset_code text not null default 'SPDR',
  balance numeric(24,8) not null default 0 check (balance >= 0),
  updated_at timestamptz not null default now()
);

alter table public.wallets enable row level security;

create policy "Wallets are readable by owner"
on public.wallets for select
to authenticated
using (auth.uid() = user_id);

-- No client insert/update/delete policies for wallets or ledger.
-- Balance changes must later be performed by trusted server-side code.

create table if not exists public.ledger_entries (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  asset_code text not null,
  amount numeric(24,8) not null,
  entry_type text not null check (entry_type in ('deposit','withdrawal','trade','adjustment')),
  status text not null default 'pending' check (status in ('pending','completed','rejected')),
  created_at timestamptz not null default now()
);

alter table public.ledger_entries enable row level security;

create policy "Ledger is readable by owner"
on public.ledger_entries for select
to authenticated
using (auth.uid() = user_id);

create or replace function public.handle_new_spider_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'display_name', 'Spider Member'));

  insert into public.wallets (user_id, asset_code, balance)
  values (new.id, 'SPDR', 0);

  return new;
end;
$$;

drop trigger if exists on_spider_user_created on auth.users;
create trigger on_spider_user_created
after insert on auth.users
for each row execute procedure public.handle_new_spider_user();
