-- Phase 1B: row-level security on every public table that holds tenant data.
-- Service-role key bypasses RLS. Super admins are recognised via the role
-- claim (set in 1C) and granted blanket access. Everyone else is scoped
-- to the tenant_id claim on their JWT.

alter table public.tenants enable row level security;

create policy "tenants: read own or super admin"
  on public.tenants for select
  using (public.is_super_admin() or id = public.jwt_tenant_id());

create policy "tenants: super admin write"
  on public.tenants for all
  using (public.is_super_admin())
  with check (public.is_super_admin());

alter table public.profiles enable row level security;

create policy "profiles: read own or super admin"
  on public.profiles for select
  using (public.is_super_admin() or id = auth.uid());

create policy "profiles: update own"
  on public.profiles for update
  using (id = auth.uid())
  with check (id = auth.uid());

create policy "profiles: super admin write"
  on public.profiles for all
  using (public.is_super_admin())
  with check (public.is_super_admin());

-- Tenant-scoped tables share the same isolation policy.
alter table public.site_settings enable row level security;
create policy "site_settings: tenant isolation"
  on public.site_settings for all
  using (public.is_super_admin() or tenant_id = public.jwt_tenant_id())
  with check (public.is_super_admin() or tenant_id = public.jwt_tenant_id());

alter table public.pages enable row level security;
create policy "pages: tenant isolation"
  on public.pages for all
  using (public.is_super_admin() or tenant_id = public.jwt_tenant_id())
  with check (public.is_super_admin() or tenant_id = public.jwt_tenant_id());

alter table public.posts enable row level security;
create policy "posts: tenant isolation"
  on public.posts for all
  using (public.is_super_admin() or tenant_id = public.jwt_tenant_id())
  with check (public.is_super_admin() or tenant_id = public.jwt_tenant_id());

alter table public.campaigns enable row level security;
create policy "campaigns: tenant isolation"
  on public.campaigns for all
  using (public.is_super_admin() or tenant_id = public.jwt_tenant_id())
  with check (public.is_super_admin() or tenant_id = public.jwt_tenant_id());

alter table public.media enable row level security;
create policy "media: tenant isolation"
  on public.media for all
  using (public.is_super_admin() or tenant_id = public.jwt_tenant_id())
  with check (public.is_super_admin() or tenant_id = public.jwt_tenant_id());
