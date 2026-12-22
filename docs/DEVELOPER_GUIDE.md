# HomeBuildHub Developer Guide

This guide describes the current Vite + React implementation and the steps required to run it locally, connect Supabase, manage an admin account, and deploy it.

## Stack and commands

- React 19 with Vite 8; JavaScript modules and JSX.
- Supabase JS client for authentication, database access, and Storage.
- React Leaflet / Leaflet for the site-location picker; Lucide for icons.
- `npm run dev` starts the local Vite server.
- `npm run build` creates the production bundle in `dist/`.
- `npm run preview` serves the built bundle locally.
- `npm run lint` runs Oxlint.

Use Node.js 22 or newer. Run `npm install` after checking out the project.

## Environment configuration

The client reads these Vite variables from `.env`:

```env
VITE_SUPABASE_PROJECT_ID=YOUR_PROJECT_ID
VITE_SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```

`VITE_SUPABASE_ANON_KEY` is accepted as a compatibility fallback. Vite variables are included in browser code; **never place a Supabase service-role/secret key in a `VITE_` variable or client source**. `.env` is ignored by Git; `.env.example` contains placeholders only. Restart Vite after changing environment values.

Without a Supabase URL and publishable key, the app runs in local demo mode using browser `localStorage`.

## Supabase project setup

1. Create a Supabase project.
2. For a new project, run [`../supabase/schema.sql`](../supabase/schema.sql) in the Supabase SQL Editor. This provisions `products`, `requests`, `custom_categories`, and `store_settings`; their RLS policies; and the `request-uploads` and `storefront-images` buckets.
3. If the original schema was already applied before storefront image uploads were added, run [`../supabase/media_uploads_migration.sql`](../supabase/media_uploads_migration.sql). It safely adds `products.image_path`, the public image bucket, and its admin policy. It is idempotent and can also be run after the latest full schema.
4. In **Authentication → Users**, create an admin account and set its password. Then run [`../supabase/make-admin.sql`](../supabase/make-admin.sql) to grant `app_metadata.role = 'admin'` to `sam@yopmail.com`. Change the email in the SQL file if the admin account differs.
5. Set the three `VITE_SUPABASE_*` values in `.env`, restart Vite, and visit `/admin/login` to sign in.

Do not run `ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY`; Supabase Storage already enables RLS on that managed table. The schema creates policies on it without changing table ownership.

## Routes and deployment

- `/` — customer storefront.
- `/admin/login` — admin sign-in; no admin link is shown to customers.
- `/admin` — admin workspace after successful sign-in.

Route handling is implemented in `src/App.jsx` with the browser History API, not React Router. Configure the production static host to rewrite unknown application paths to `index.html`; otherwise direct navigation or refresh on `/admin/login` may return a host-level 404. The admin role is checked both by the login UI and the database/storage RLS policies.

For Netlify, `public/_redirects` provides the SPA fallback. Set the build command to `npm run build`, the publish directory to `dist`, and add `VITE_SUPABASE_URL` plus `VITE_SUPABASE_PUBLISHABLE_KEY` in the site's environment variables. Redeploy after adding or changing environment variables; local `.env` values are not automatically sent to Netlify.

## Main source files

- `src/App.jsx` — storefront sections, modals, product cards, admin login/workspace, SEO metadata, and route changes.
- `src/store.jsx` — Supabase client, local state, database loading/saving, request submission, and cart persistence.
- `src/media.js` — public URL resolution for uploaded storefront image paths.
- `src/MapPicker.jsx` — lazy-loaded map selector for a site location.
- `src/styles.css` — storefront, admin, and responsive styling.
- `src/brand-theme.css` — HomeBuildHub's separate coastal-blue/teal and marigold visual theme.
- `public/homebuildhub-logo.svg` and `public/favicon.svg` — full wordmark and browser icon.
- `supabase/schema.sql` — fresh-project schema and policies.
- `supabase/media_uploads_migration.sql` — additive media migration for existing projects.
- `supabase/make-admin.sql` — assigns the admin app-metadata role to the configured email.

## Data flow and persistence

### Customer-facing data

- Active products and custom categories are read from Supabase when configured. If the database has no active products, the client keeps its seeded demo catalogue in local state; it does not automatically seed those demo products into the database.
- Quote and service requests are inserted into `public.requests`. Anonymous customers can submit requests under the included RLS insert policy.
- Request files are uploaded to the private `request-uploads` bucket. The admin uses short-lived signed URLs to view them.
- Cart contents use versioned `localStorage` (`hbh-cart-v2`). Customer profile data and browser-visible request history are device-local; there is no customer authentication or secure cross-device tracking yet.
- The customer flow does not process online payments. The team follows up to confirm availability, price, and payment arrangements.

### Admin data

- Product creates/edits upsert rows into `public.products`; product deletion hard-deletes the row. Image path changes remove the previous stored product image after the database save succeeds.
- Custom categories are created and hard-deleted in `public.custom_categories`. Built-in categories cannot be removed from the admin UI.
- Request status changes update `public.requests`. The current admin UI does not provide a request-delete action.
- Store profile and SEO settings are stored in `public.store_settings` under `store` and `seo` keys.
- Product photos and SEO social-sharing images are uploaded to the public `storefront-images` bucket. The bucket permits public reads so product images can appear in customer pages; the RLS policy permits writes/deletes only to authenticated admins. Supported formats are JPEG, PNG, WebP, and AVIF, up to 8 MB.

## Admin and security notes

- Create admin users in Supabase Auth; there is no in-app admin registration or default password.
- The account must have `app_metadata.role = 'admin'`. Do not put this role in editable user metadata.
- Keep the publishable key in the browser, and keep all service-role/secret keys server-side only.
- `request-uploads` is private. Do not make it public to simplify viewing customer files.
- Product/SEO images in `storefront-images` are intentionally public to customers; do not upload private/customer documents there.
- Customer requests currently allow anonymous inserts and no public selects. Do not add public request reads to enable tracking; add customer authentication and ownership checks first.

## Before production

- Replace demo products, sample brand names, shade examples, and indicative rate-board values with approved business information.
- Configure service area, support phone, WhatsApp, team notification email, canonical URL, and social image in admin settings.
- Confirm Supabase RLS and the admin account on the production project; never copy a secret/service-role key into the web app.
- Configure SPA history fallback on the hosting provider and test `/admin/login` after deploy.
- Add a sitemap, Search Console verification, and analytics for the production domain if required.
- Customer profiles and request history are local only. Build authenticated customer ownership before promising account-based tracking.

## Languages and service area

The customer language selector supports English (`en`), Tamil (`ta`) and Malayalam (`ml`); the preference is saved in `localStorage`. Store contact defaults are in `src/store.jsx` and can be edited in Admin → Settings. Current defaults: phone and WhatsApp `7550296755`, notification/contact email `hubhomebuild@gmail.com`, and Kanyakumari plus Thiruvananthapuram districts. Quote form pincode validation accepts `629xxx` and `695xxx`. The admin Orders & quotes table provides a `tel:` link to call each customer.
