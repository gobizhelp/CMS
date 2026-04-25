-- Phase 1B: extensions, JWT helpers, tenants table.

create extension if not exists pgcrypto;

-- Reads the tenant_id custom claim injected by the access token hook (Phase 1C).
-- Returns null when the JWT has no tenant_id (e.g. super admin sessions).
create or replace function public.jwt_tenant_id()
returns uuid
language sql
stable
as $$
  select nullif(auth.jwt() ->> 'tenant_id', '')::uuid
$$;

-- True when the caller's JWT carries role=super_admin.
create or replace function public.is_super_admin()
returns boolean
language sql
stable
as $$
  select coalesce(auth.jwt() ->> 'role', '') = 'super_admin'
$$;

create table public.tenants (
  id          uuid primary key default gen_random_uuid(),
  slug        text unique not null,
  name        text not null,
  domain      text unique not null,
  github_repo text,
  plan        text not null default 'basic',
  created_at  timestamptz not null default now()
);

create index tenants_domain_idx on public.tenants (domain);
