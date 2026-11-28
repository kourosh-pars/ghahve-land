# Moving the local Supabase database to Supabase Cloud

This folder contains a complete export of the local (self-hosted) database so
the live Vercel deployment can talk to a hosted Supabase project.

| File                        | What it is                                                                                                                                                                                                                                              |
| --------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `ghahveland_full.sql`       | **Everything you need in one file**: all `public` tables, indexes, functions, triggers, RLS policies, storage buckets + policies, the signup trigger, plus the full catalog data (8 categories, 8 tags, 15 brands, 122 products).                       |
| `01_schema.sql`             | Schema only (same DDL, no data) — for reference.                                                                                                                                                                                                        |
| `02_catalog_data.sql`       | Catalog data only (plain `INSERT` statements) — for reference.                                                                                                                                                                                          |
| `03_user_data_optional.sql` | Profiles / orders / order items / cart / reviews / contact messages. **Optional** — see the note below.                                                                                                                                                 |
| `04_new_changes.sql`        | **Incremental, idempotent.** Adds everything introduced after the first import: `site_content` (editable page copy), the ticket columns/policies on `contact_messages`, and the `submit_ticket()` RPC. Run this on a project that already has the data. |
| `99_rollback.sql`           | **Undo.** Drops every object the export creates (12 tables, 7 functions, the storage policies and the signup trigger) and clears the migration history. Bucket deletion is manual — Cloud blocks SQL deletes there. Use it on a project you imported into by mistake. |

Nothing secret is included: no auth users, no passwords, no API keys.

> **SQL-Editor safe:** all data is written as `INSERT` statements (there are no
> `COPY … FROM stdin` blocks), so the file runs in Dashboard → SQL Editor as
> well as in `psql`.
>
> **Re-runnable:** the script starts by dropping the app's tables/functions in
> `public`, so if a run is interrupted you can simply execute it again. Don't run
> it on a database whose data you want to keep.

---

## Choose ONE import path

### Path A — `db push` (recommended)

The migrations in `supabase/migrations/` already contain the schema **and** the
catalog data, so you don't need the dump at all:

```bash
npx supabase login
npx supabase link --project-ref <your-project-ref>
npx supabase db push          # applies every migration to the cloud project
```

This also creates the `products` + `brands` storage buckets, the storage
policies, the `on_auth_user_created` trigger and the `mark_order_paid()` RPC.

### Path B — run the SQL file

Use this if you prefer a plain SQL import / the dashboard SQL editor.

1. Copy the **connection string** from Supabase Dashboard →
   Project Settings → Database → _Connection string_ (use the **Session pooler**
   URI on port `5432` or `6543`).
2. Run:

```bash
psql "<connection-string>" -v ON_ERROR_STOP=1 -f supabase/export/ghahveland_full.sql
```

Or paste the file contents into Dashboard → **SQL Editor**. If the editor
reports a timeout, run it in three parts, each in its own query:

1. everything from the top down to the line
   `-- Catalog data (categories, tags, brands, 122 products)` (schema + policies),
2. everything after that line (the `INSERT` statements),
3. the final `commit;`.

The export installs `pg_trgm` into the `extensions` schema if it isn't enabled
yet — it powers the Persian product search indexes.

> ⚠️ Don't mix the two paths. If you import the SQL file, the
> `supabase_migrations` history stays empty and a later `db push` will fail with
> "relation already exists". Pick one and stick with it.

After **either** path, verify:

```sql
select
  (select count(*) from public.products)   as products,   -- 122
  (select count(*) from public.categories) as categories, -- 8
  (select count(*) from public.brands)     as brands,     -- 15
  (select count(*) from public.tags)       as tags;       -- 8
```

---

## Already imported? Apply the new changes only

If your cloud project already runs the export above, **don't** re-run the full
file (it drops and recreates the app tables). Run the incremental one instead:

```bash
psql "<connection-string>" -v ON_ERROR_STOP=1 -f supabase/export/04_new_changes.sql
```

or paste `04_new_changes.sql` into Dashboard → **SQL Editor**. It is idempotent,
so re-running it is harmless, and it adds:

| Object                                                      | What it is                                                                             |
| ----------------------------------------------------------- | -------------------------------------------------------------------------------------- |
| `public.site_content`                                       | Editable hero / about / FAQ / contact copy used by `/admin/content`                    |
| `contact_messages.status / reply / replied_at / updated_at` | Turns the contact form into a ticketing thread                                         |
| `contact_messages_status_check` + index                     | Allowed states: `open`, `answered`, `closed`                                           |
| `contact update admin` / `contact delete admin`             | Admin-only RLS policies for the ticket inbox                                           |
| `public.submit_ticket(name, email, phone, subject, body)`   | Anon-safe RPC that creates the ticket and returns its id (the visitor's tracking code) |

Verify afterwards:

```sql
select to_regclass('public.site_content') as site_content,
       to_regprocedure('public.submit_ticket(text,text,text,text,text)') as submit_ticket,
       (select count(*) from information_schema.columns
         where table_schema = 'public' and table_name = 'contact_messages') as contact_columns; -- 12
```

With the CLI you'd instead just run `npx supabase db push`: the same two
migrations (`20261128000012_site_content`, `20261128000013_tickets`) are
applied automatically.

---

## Imported into the wrong project? Undo it

`99_rollback.sql` removes everything these files create — all 12 `public`
tables, the 7 functions, the storage policies, the `on_auth_user_created`
trigger, and the `20261128*` rows in `supabase_migrations.schema_migrations`.
It is idempotent, so running it on an already-clean project is a no-op.

```bash
psql "<WRONG-project-connection-string>" -v ON_ERROR_STOP=1 -f supabase/export/99_rollback.sql
```

or paste it into that project's SQL Editor. Afterwards:

- **Delete the buckets from the Dashboard** (Storage → bucket → ⋯ → *Delete
  bucket*) for `products` and `brands`. Supabase Cloud blocks SQL deletes on
  `storage.objects` / `storage.buckets` on purpose (`storage.protect_delete()`
  → error `42501`), so the script can't do it. Via the API:
  `await supabase.storage.emptyBucket('products'); await supabase.storage.deleteBucket('products');`
- auth users you created there are **not** deleted — see the commented
  `delete from auth.users ...` block at the end of the file.

---

## Create your admin account

1. Dashboard → **Authentication → Users → Add user** (or sign up through the
   deployed site with the email you want to use).
2. Promote it:

```sql
update public.profiles
   set is_admin = true
 where id = '<user-uuid>';
```

A profile row is created automatically by the `on_auth_user_created` trigger.

---

## Vercel environment variables

| Variable                        | Value                                                                                    |
| ------------------------------- | ---------------------------------------------------------------------------------------- |
| `NEXT_PUBLIC_SUPABASE_URL`      | `https://<project-ref>.supabase.co`                                                      |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Project Settings → API → **anon public**                                                 |
| `SUPABASE_SERVICE_ROLE_KEY`     | Project Settings → API → **service_role** (server only — never expose it to the browser) |
| `NEXT_PUBLIC_SITE_URL`          | `https://your-domain.example` (no trailing slash)                                        |
| `ZARINPAL_MERCHANT_ID`          | your merchant id                                                                         |
| `ZARINPAL_SANDBOX`              | `false` in production                                                                    |
| `ADMIN_API_TOKEN`               | optional shared token that `/api/admin/*` also requires                                  |

`NEXT_PUBLIC_SITE_URL` is used for the Zarinpal callback
(`${NEXT_PUBLIC_SITE_URL}/payment/result`) and for absolute URLs in
`sitemap.xml` / metadata — set it before the first deploy.

> `NEXT_PUBLIC_SUPABASE_URL` is also read at build time by `next.config.ts` to
> allow `next/image` to load from your storage host. After changing it, trigger a
> **redeploy** (not just a restart) so the new host is baked into the build.

## Supabase Auth settings

Dashboard → **Authentication → URL Configuration**, mirroring
`supabase/config.jsonc`:

- **Site URL**: `https://your-domain.example`
- **Redirect URLs**: `https://your-domain.example/**` (and
  `http://localhost:3000/**` if you want to keep testing locally)
- **Providers → Email**: turn _Confirm email_ off if you want the same signup
  behaviour as local (the app doesn't gate on confirmation).

## Storage

- All product photos live in this repo (`public/images/imported/*.jpg`), so they
  are served by Vercel — nothing to copy.
- The `products` and `brands` buckets are created by the import (or by
  `db push`) with the same admin-only write policies as local.
- Files you uploaded through the admin panel in local development are **not**
  included in the SQL dump (they live on disk). Re-upload brand logos / product
  images once from the live admin panel.

## Zarinpal

- Set `ZARINPAL_SANDBOX=false` and your real `ZARINPAL_MERCHANT_ID`.
- The callback URL is derived from `NEXT_PUBLIC_SITE_URL`; make sure the domain
  matches what you registered with Zarinpal.
- `mark_order_paid()` (SECURITY DEFINER) marks the order paid and decrements
  stock atomically — it's included in both import paths.

## What is NOT in the export

- **Auth users & passwords** — recreate them (see above). Passwords can't be
  copied between projects.
- **Storage files** — only the bucket definitions/policies are included.
- **Realtime publication / Vault secrets** — not used by this app.

### The optional user-data file

`03_user_data_optional.sql` contains the local profiles, orders, order items,
cart rows, reviews and contact messages. It references `auth.users`, so it only
imports if the **same user UUIDs** exist in the cloud project:

```ts
// node script using the service role key
await supabase.auth.admin.createUser({
  id: "b41b13f0-72eb-4fbd-be77-f0ced94f7234", // uuid from the dump
  email: "customer@example.com",
  password: "temporary-password",
  email_confirm: true,
});
```

Then:

```bash
psql "<connection-string>" -f supabase/export/03_user_data_optional.sql
```

For a production launch it's usually cleaner to **skip this file** and let real
customers create their own accounts and orders.
