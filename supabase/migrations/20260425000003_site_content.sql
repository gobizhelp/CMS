-- Phase 1B: core CMS content tables (site settings, pages, posts, campaigns, media).
-- Module-specific tables (booking, payments, invoicing, contacts, conversations,
-- AI billing) ship with their respective phases.

create table public.site_settings (
  id                  uuid primary key default gen_random_uuid(),
  tenant_id           uuid not null unique references public.tenants(id) on delete cascade,
  site_name           text,
  logo_url            text,
  primary_color       text,
  meta_description    text,
  google_analytics_id text,
  created_at          timestamptz not null default now()
);

create table public.pages (
  id          uuid primary key default gen_random_uuid(),
  tenant_id   uuid not null references public.tenants(id) on delete cascade,
  slug        text not null,
  parent_id   uuid references public.pages(id) on delete set null,
  title       text not null,
  meta_title  text,
  meta_desc   text,
  sections    jsonb not null default '[]'::jsonb,
  published   boolean not null default false,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  unique (tenant_id, slug)
);

create index pages_tenant_idx on public.pages (tenant_id);
create index pages_parent_idx on public.pages (parent_id);

create table public.posts (
  id           uuid primary key default gen_random_uuid(),
  tenant_id    uuid not null references public.tenants(id) on delete cascade,
  slug         text not null,
  title        text not null,
  content      jsonb,
  excerpt      text,
  cover_image  text,
  published    boolean not null default false,
  published_at timestamptz,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  unique (tenant_id, slug)
);

create index posts_tenant_idx on public.posts (tenant_id);

create table public.campaigns (
  id           uuid primary key default gen_random_uuid(),
  tenant_id    uuid not null references public.tenants(id) on delete cascade,
  name         text,
  subject      text,
  body         jsonb,
  status       text not null default 'draft' check (status in ('draft','scheduled','sent')),
  scheduled_at timestamptz,
  sent_at      timestamptz,
  created_at   timestamptz not null default now()
);

create index campaigns_tenant_idx on public.campaigns (tenant_id);

create table public.media (
  id           uuid primary key default gen_random_uuid(),
  tenant_id    uuid not null references public.tenants(id) on delete cascade,
  filename     text,
  storage_path text,
  public_url   text,
  mime_type    text,
  size         int,
  created_at   timestamptz not null default now()
);

create index media_tenant_idx on public.media (tenant_id);

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger pages_touch_updated_at before update on public.pages
  for each row execute function public.touch_updated_at();

create trigger posts_touch_updated_at before update on public.posts
  for each row execute function public.touch_updated_at();
