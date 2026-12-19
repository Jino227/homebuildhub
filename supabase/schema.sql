-- HomeBuildHub starter schema. Run this in Supabase SQL Editor before adding credentials to .env.
create extension if not exists pgcrypto;

create table if not exists public.products (
  id text primary key default gen_random_uuid()::text,
  name text not null,
  name_ta text,
  brand text,
  category text not null,
  unit text,
  price numeric(12,2) not null default 0,
  stock integer not null default 0 check (stock >= 0),
  image_url text,
  image_path text,
  tag text,
  tone text,
  description text,
  icon text,
  sizes jsonb not null default '[]'::jsonb,
  active boolean not null default true,
  updated_at timestamptz not null default now()
);

alter table public.products add column if not exists name_ta text;
alter table public.products add column if not exists stock integer not null default 0;
alter table public.products add column if not exists image_url text;
alter table public.products add column if not exists image_path text;
alter table public.products add column if not exists sizes jsonb not null default '[]'::jsonb;

create table if not exists public.requests (
  id uuid primary key default gen_random_uuid(),
  reference text unique not null,
  type text not null,
  kind text not null default 'service' check (kind in ('service','order')),
  name text not null,
  phone text not null,
  pincode text not null,
  address text,
  location jsonb,
  description text,
  note text,
  preferred_date date,
  preferred_time text,
  status text not null default 'New' check (status in ('New','Contacted','Confirmed','Complete','Cancelled')),
  items jsonb not null default '[]'::jsonb,
  attachments jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.store_settings (
  key text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create table if not exists public.custom_categories (
  id text primary key,
  name text not null,
  image_url text,
  image_path text,
  active boolean not null default true,
  updated_at timestamptz not null default now()
);

alter table public.custom_categories add column if not exists image_url text;
alter table public.custom_categories add column if not exists image_path text;

-- Additive migrations keep this script safe to rerun on an earlier HomeBuildHub setup.
alter table public.requests add column if not exists location jsonb;
alter table public.requests add column if not exists preferred_time text;
alter table public.requests add column if not exists items jsonb not null default '[]'::jsonb;
alter table public.requests add column if not exists attachments jsonb not null default '[]'::jsonb;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('request-uploads', 'request-uploads', false, 15728640, array['image/jpeg','image/png','image/webp','application/pdf'])
on conflict (id) do nothing;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('storefront-images', 'storefront-images', true, 8388608, array['image/jpeg','image/png','image/webp','image/avif'])
on conflict (id) do update set public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

alter table public.products enable row level security;
alter table public.requests enable row level security;
alter table public.store_settings enable row level security;
alter table public.custom_categories enable row level security;
-- Supabase enables RLS on storage.objects by default; Storage owns this table.

drop policy if exists "Anyone can browse active products" on public.products;
create policy "Anyone can browse active products" on public.products for select to anon, authenticated using (active = true);
drop policy if exists "Authenticated team can manage products" on public.products;
create policy "Authenticated team can manage products" on public.products for all to authenticated using ((auth.jwt()->'app_metadata'->>'role') = 'admin') with check ((auth.jwt()->'app_metadata'->>'role') = 'admin');

drop policy if exists "Customers can submit requests" on public.requests;
create policy "Customers can submit requests" on public.requests for insert to anon, authenticated with check (true);
drop policy if exists "Authenticated team can manage requests" on public.requests;
create policy "Authenticated team can manage requests" on public.requests for all to authenticated using ((auth.jwt()->'app_metadata'->>'role') = 'admin') with check ((auth.jwt()->'app_metadata'->>'role') = 'admin');

drop policy if exists "Authenticated team can manage settings" on public.store_settings;
create policy "Authenticated team can manage settings" on public.store_settings for all to authenticated using ((auth.jwt()->'app_metadata'->>'role') = 'admin') with check ((auth.jwt()->'app_metadata'->>'role') = 'admin');
drop policy if exists "Anyone can browse active categories" on public.custom_categories;
create policy "Anyone can browse active categories" on public.custom_categories for select to anon, authenticated using (true);
drop policy if exists "Authenticated team can manage categories" on public.custom_categories;
create policy "Authenticated team can manage categories" on public.custom_categories for all to authenticated using ((auth.jwt()->'app_metadata'->>'role') = 'admin') with check ((auth.jwt()->'app_metadata'->>'role') = 'admin');

drop policy if exists "Customers can upload request attachments" on storage.objects;
create policy "Customers can upload request attachments" on storage.objects for insert to anon, authenticated with check (bucket_id = 'request-uploads');
drop policy if exists "Authenticated team can view request attachments" on storage.objects;
create policy "Authenticated team can view request attachments" on storage.objects for select to authenticated using (bucket_id = 'request-uploads' and (auth.jwt()->'app_metadata'->>'role') = 'admin');

drop policy if exists "Admins can manage storefront images" on storage.objects;
create policy "Admins can manage storefront images" on storage.objects for all to authenticated
using (bucket_id = 'storefront-images' and (auth.jwt()->'app_metadata'->>'role') = 'admin')
with check (bucket_id = 'storefront-images' and (auth.jwt()->'app_metadata'->>'role') = 'admin');

-- Create the admin user in Supabase Auth, then assign app_metadata.role = 'admin'.
