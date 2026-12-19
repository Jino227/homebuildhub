-- Run this once in the Supabase SQL Editor for databases created before category images were added.
alter table public.custom_categories
  add column if not exists image_url text,
  add column if not exists image_path text;

-- Make the new columns available to the Supabase REST API immediately.
notify pgrst, 'reload schema';
