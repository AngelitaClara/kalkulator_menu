-- Supabase schema for Kalkulator Menu.
-- Run this in Supabase SQL Editor for a fresh project.

create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  email text unique not null,
  role text not null default 'kasir',
  business_name text not null default 'Kalkulator Menu',
  created_at timestamptz not null default now()
);

create table if not exists public.categories (
  id bigint primary key generated always as identity,
  user_id uuid references public.users(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now(),
  unique(user_id, name)
);

create table if not exists public.menu_items (
  id text primary key,
  user_id uuid references public.users(id) on delete cascade,
  name text not null,
  price bigint not null,
  category text not null,
  image_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.order_history (
  id bigint primary key generated always as identity,
  user_id uuid references public.users(id) on delete cascade,
  items jsonb not null,
  subtotal bigint not null,
  tax bigint not null,
  total bigint not null,
  order_date timestamptz not null default now(),
  customer_name text
);

alter table public.users enable row level security;
alter table public.categories enable row level security;
alter table public.menu_items enable row level security;
alter table public.order_history enable row level security;

grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.users to authenticated;
grant select, insert, update, delete on public.categories to authenticated;
grant select, insert, update, delete on public.menu_items to authenticated;
grant select, insert, update, delete on public.order_history to authenticated;
grant usage, select on all sequences in schema public to authenticated;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.users (id, email, role, business_name)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'role', 'kasir'),
    coalesce(new.raw_user_meta_data->>'business_name', 'Kalkulator Menu')
  )
  on conflict (id) do update set
    email = excluded.email,
    role = excluded.role,
    business_name = excluded.business_name;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

drop policy if exists "Users can read own profile" on public.users;
create policy "Users can read own profile"
  on public.users for select
  using (auth.uid() = id);

drop policy if exists "Users can update own profile" on public.users;
create policy "Users can update own profile"
  on public.users for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

drop policy if exists "Users can read own categories" on public.categories;
create policy "Users can read own categories"
  on public.categories for select
  using (auth.uid() = user_id or user_id is null);

drop policy if exists "Users can manage own categories" on public.categories;
create policy "Users can manage own categories"
  on public.categories for all
  using (auth.uid() = user_id or user_id is null)
  with check (auth.uid() = user_id or user_id is null);

drop policy if exists "Users can read own menu items" on public.menu_items;
create policy "Users can read own menu items"
  on public.menu_items for select
  using (auth.uid() = user_id or user_id is null);

drop policy if exists "Users can manage own menu items" on public.menu_items;
create policy "Users can manage own menu items"
  on public.menu_items for all
  using (auth.uid() = user_id or user_id is null)
  with check (auth.uid() = user_id or user_id is null);

drop policy if exists "Users can read own order history" on public.order_history;
create policy "Users can read own order history"
  on public.order_history for select
  using (auth.uid() = user_id or user_id is null);

drop policy if exists "Users can manage own order history" on public.order_history;
create policy "Users can manage own order history"
  on public.order_history for all
  using (auth.uid() = user_id or user_id is null)
  with check (auth.uid() = user_id or user_id is null);

insert into storage.buckets (id, name, public)
values ('menu-images', 'menu-images', true)
on conflict (id) do update set public = excluded.public;

drop policy if exists "Public can read menu images" on storage.objects;
create policy "Public can read menu images"
  on storage.objects for select
  using (bucket_id = 'menu-images');

drop policy if exists "Authenticated can upload menu images" on storage.objects;
create policy "Authenticated can upload menu images"
  on storage.objects for insert
  with check (bucket_id = 'menu-images' and auth.uid() is not null);
