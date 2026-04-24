# Database Schema

Auth is handled by Supabase Auth — no custom password/session code. Users live in `auth.users`; the `profiles` table extends them with role + tenant.

Row Level Security (RLS) enforces tenant isolation at the database. Every tenant-scoped table has a `tenant_id` column and an RLS policy checking `auth.jwt() ->> 'tenant_id'`. Super admins bypass RLS via the service role key.

## Core Tables

```sql
-- Tenant record
create table tenants (
  id          uuid primary key default gen_random_uuid(),
  slug        text unique not null,        -- GitHub repo prefix
  name        text not null,
  domain      text unique not null,        -- "client1.com"
  github_repo text,                        -- "your-org/client1-site"
  plan        text default 'basic',
  created_at  timestamptz default now()
);

-- Extends auth.users
create table profiles (
  id          uuid primary key references auth.users(id),
  tenant_id   uuid references tenants(id), -- null = super/agency admin
  role        text not null default 'client_user'
              check (role in ('super_admin','agency_admin','client_user')),
  full_name   text,
  created_at  timestamptz default now()
);

create table site_settings (
  id                  uuid primary key default gen_random_uuid(),
  tenant_id           uuid unique references tenants(id),
  site_name           text,
  logo_url            text,
  primary_color       text,
  meta_description    text,
  google_analytics_id text,
  created_at          timestamptz default now()
);

-- Pages: structured content stored as JSON sections.
create table pages (
  id          uuid primary key default gen_random_uuid(),
  tenant_id   uuid references tenants(id),
  slug        text not null,
  parent_id   uuid references pages(id),
  title       text not null,
  meta_title  text,
  meta_desc   text,
  sections    jsonb default '[]',          -- [{type, heading, body, image_url}]
  published   boolean default false,
  created_at  timestamptz default now(),
  updated_at  timestamptz default now(),
  unique (tenant_id, slug)
);

create table posts (
  id           uuid primary key default gen_random_uuid(),
  tenant_id    uuid references tenants(id),
  slug         text not null,
  title        text not null,
  content      jsonb,                       -- rich text + code blocks
  excerpt      text,
  cover_image  text,
  published    boolean default false,
  published_at timestamptz,
  created_at   timestamptz default now(),
  updated_at   timestamptz default now(),
  unique (tenant_id, slug)
);

create table campaigns (
  id          uuid primary key default gen_random_uuid(),
  tenant_id   uuid references tenants(id),
  name        text,
  subject     text,
  body        jsonb,
  status      text default 'draft' check (status in ('draft','scheduled','sent')),
  sent_at     timestamptz,
  created_at  timestamptz default now()
);

-- Media metadata; files live in Supabase Storage.
create table media (
  id           uuid primary key default gen_random_uuid(),
  tenant_id    uuid references tenants(id),
  filename     text,
  storage_path text,
  public_url   text,
  mime_type    text,
  size         int,
  created_at   timestamptz default now()
);
```

Module-specific tables live in their respective module specs:
- Booking → `plan/modules/booking.md`
- Payments + invoicing → `plan/modules/payments-invoicing.md`
- Contacts + conversations → `plan/modules/crm-conversations.md`
- AI billing → `plan/modules/ai-billing.md`

## RLS Pattern (applied to every tenant-scoped table)

```sql
alter table pages enable row level security;
create policy "tenant isolation" on pages
  using (tenant_id = (auth.jwt() ->> 'tenant_id')::uuid);
```

Defense in depth: every server-side query also includes an explicit `tenant_id` filter, even though RLS would catch it.
