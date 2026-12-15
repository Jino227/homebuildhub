-- Grant the HomeBuildHub workspace admin role to this existing Supabase Auth user.
-- Run in Supabase Dashboard > SQL Editor after creating the user under Authentication > Users.
update auth.users
set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb)
  || '{"role":"admin"}'::jsonb
where lower(email) = lower('sam@yopmail.com');

-- Verify that exactly the intended account has the role:
select email, raw_app_meta_data ->> 'role' as role
from auth.users
where lower(email) = lower('sam@yopmail.com');
