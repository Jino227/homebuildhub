# HomeBuildHub

A responsive materials and home-services storefront with an admin workspace for a construction business. Customers build a materials list and request a quote; payment is arranged manually after the team confirms pricing.

## Guides

- [Customer guide (English and Tamil)](docs/USER_GUIDE.md)
- [Developer guide](docs/DEVELOPER_GUIDE.md)

## Start locally

1. Install Node.js 22 or newer.
2. Run `npm install`.
3. Copy the Supabase project URL and anon key into `.env` (the file is already present):

   ```env
   VITE_SUPABASE_PROJECT_ID=YOUR_PROJECT_ID
   VITE_SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co
   VITE_SUPABASE_PUBLISHABLE_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
   ```

   For a local preview without Supabase, leave both values blank. The app uses browser-local demo data in that mode.

4. Run `npm run dev` and open the local URL shown by Vite.

## Admin route

- Admin sign-in is at `/admin/login` (for local development, `http://localhost:5173/admin/login`). There is no admin login link in the customer storefront.
- After successful sign-in, the workspace route is `/admin`. Netlify's SPA fallback is in `public/_redirects` and is copied into `dist/` during the build.
- In Netlify, use build command `npm run build` and publish directory `dist`. Add `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY` under **Site configuration → Environment variables**, then redeploy after changing them.

## Supabase setup

1. Create a Supabase project.
2. For a new Supabase project, run [`supabase/schema.sql`](supabase/schema.sql) in the Supabase SQL Editor. It creates the product, request, category and settings tables; Row Level Security policies; the private request attachment bucket; and the public storefront image bucket used for product and social-sharing image uploads.
   If you already ran the earlier schema before image uploads were added, run [`supabase/media_uploads_migration.sql`](supabase/media_uploads_migration.sql) instead to add the image bucket, its admin-only upload/delete policy, and the product image path column.
3. Create the admin account in Supabase Authentication. Admin accounts are created in Supabase, not through the public storefront. Then assign the admin role to that account in the SQL Editor (replace the email):

   ```sql
   update auth.users
   set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role":"admin"}'::jsonb
   where email = 'admin@yourdomain.in';
   ```

   Team access checks this role, and the database policies require it for backoffice reads and writes.
4. Add the Supabase project URL and publishable key to `.env`, then restart Vite. Never put a service-role key in a `VITE_` variable or in browser code.

The storefront can read active materials and submit customer requests. Authenticated team members can manage products, requests, categories and store settings. Request attachments use a private bucket and are opened through short-lived signed links. Product and social-sharing images are uploaded to the public `storefront-images` bucket; only admins can upload, replace, or delete them.

## Included

- Responsive customer storefront with product search, category browsing, product details, quantities and a persistent build list.
- Quote requests, list/photo/PDF attachment upload, customer details, dates and preferred time slots.
- Home-service enquiry flows for construction, renovation, painting, waterproofing, electrical, plumbing, interiors, packers and movers, gates/fabrication, labour, engineer visits, fire systems and medical installations.
- Colour studio and room-dimension paint-area estimate.
- Customer profile saved on the current device, plus local request history.
- Team workspace for request/order status, customer overview, product and category management, product/SEO image uploads, editable store/SEO settings, and manual-payment preferences.
- Search metadata, Open Graph tags and LocalBusiness structured data starter.

## Before launch

- Replace the demo materials, prices and brand names with your real inventory and current rates.
- Set your service area, support number, WhatsApp number, team notification email, canonical domain and social preview image in the workspace.
- Set the production domain, deploy the `dist` output from `npm run build`, and add sitemap/Search Console/analytics integrations for that domain.
- The profile and customer request history are device-local in this starter. For cross-device order tracking, add customer authentication and a verified customer-to-request ownership flow before exposing request reads.

## Commands

- `npm run dev` — local development server
- `npm run build` — production build
- `npm run preview` — serve the production build locally
