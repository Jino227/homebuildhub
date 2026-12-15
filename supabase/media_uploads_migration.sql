-- Add product and SEO image uploads to an existing HomeBuildHub Supabase project.
-- Run in Supabase Dashboard > SQL Editor while signed in as a project owner.

alter table public.products add column if not exists image_path text;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'storefront-images',
  'storefront-images',
  true,
  8388608,
  array['image/jpeg','image/png','image/webp','image/avif']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Admins can manage storefront images" on storage.objects;
create policy "Admins can manage storefront images" on storage.objects
for all to authenticated
using (
  bucket_id = 'storefront-images'
  and (auth.jwt()->'app_metadata'->>'role') = 'admin'
)
with check (
  bucket_id = 'storefront-images'
  and (auth.jwt()->'app_metadata'->>'role') = 'admin'
);
