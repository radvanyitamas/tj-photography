# TJ Photography

Astro portfolio site for wedding and family photographer Toth Janos.

## Local development

```sh
npm install
npm run dev
```

## Build and preview

```sh
npm run build
npm run preview
```

The static production site is generated in `dist/`.

## GitHub Pages

The `main` branch is deployed automatically through GitHub Actions. Once Pages is
enabled for the repository, the site is available at:

https://radvanyitamas.github.io/tj-photography/

## Gallery administration

The admin page is available at `/tj-photography/admin/`. Album data and images are
managed through Supabase; the browser never receives a service-role key.

1. In the Supabase SQL Editor, run [`supabase/schema.sql`](./supabase/schema.sql).
   It creates the RLS-protected tables/storage bucket and seeds the six current
   demo albums with placeholder images. Re-run it after updates to apply the
   500 KiB per-image Storage limit; existing album records are not overwritten.
2. Create the admin user in **Authentication → Users** with an email and a new,
   strong password. Do not reuse a password shared in chat.
3. Add that user's email to `public.gallery_admins` in the SQL Editor:

   ```sql
   insert into public.gallery_admins (user_id)
   select id from auth.users where email = 'admin@example.com'
   on conflict do nothing;
   ```

4. Set the repository Actions variables `PUBLIC_SUPABASE_URL` and
   `PUBLIC_SUPABASE_ANON_KEY` to the project's URL and publishable/anon key, then
   rerun the Pages workflow. Never put a `service_role` key in these variables.
5. For local builds, copy `.env.example` to `.env` and set the same two public
   values.

Supabase row-level security grants public read access to published album/photo
records and restricts album, photo, and Storage changes to users listed in
`public.gallery_admins`.
