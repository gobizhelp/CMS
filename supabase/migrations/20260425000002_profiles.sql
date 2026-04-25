-- Phase 1B: profiles extend auth.users with role + tenant.
-- Auth wiring (custom access token hook to inject tenant_id into JWT) lands in 1C.

create table public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  tenant_id   uuid references public.tenants(id) on delete set null,
  role        text not null default 'client_user'
              check (role in ('super_admin','agency_admin','client_user')),
  full_name   text,
  created_at  timestamptz not null default now()
);

create index profiles_tenant_idx on public.profiles (tenant_id);

-- Auto-create a profile row when a user signs up via Supabase Auth.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, new.raw_user_meta_data->>'full_name')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_user();
