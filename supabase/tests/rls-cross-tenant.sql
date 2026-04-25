-- Cross-tenant RLS smoke test.
-- Two tenants, one user per tenant. After switching to a non-bypassrls role
-- and setting tenant A's JWT claims, tenant B's pages must be invisible and
-- writes targeting tenant B must be rejected.

-- 1. Test role that does NOT bypass RLS.
do $$
begin
  if not exists (select 1 from pg_roles where rolname = 'cms_test_user') then
    create role cms_test_user nologin nobypassrls;
  end if;
end$$;

grant usage on schema public, storage, auth to cms_test_user;
grant select, insert, update, delete on all tables in schema public  to cms_test_user;
grant select, insert, update, delete on all tables in schema storage to cms_test_user;
grant execute on all functions in schema public to cms_test_user;
grant execute on all functions in schema auth   to cms_test_user;

-- 2. Seed two tenants + two users (as superuser → bypasses RLS).
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-000000000001', 'a@example.com'),
  ('00000000-0000-0000-0000-000000000002', 'b@example.com');

insert into public.tenants (id, slug, name, domain) values
  ('11111111-1111-1111-1111-111111111111', 'tenant-a', 'Tenant A', 'a.example.com'),
  ('22222222-2222-2222-2222-222222222222', 'tenant-b', 'Tenant B', 'b.example.com');

update public.profiles set tenant_id = '11111111-1111-1111-1111-111111111111'
  where id = '00000000-0000-0000-0000-000000000001';
update public.profiles set tenant_id = '22222222-2222-2222-2222-222222222222'
  where id = '00000000-0000-0000-0000-000000000002';

insert into public.pages (tenant_id, slug, title) values
  ('11111111-1111-1111-1111-111111111111', 'a-home', 'Tenant A Home'),
  ('22222222-2222-2222-2222-222222222222', 'b-home', 'Tenant B Home');

-- 3a. Read isolation: tenant A's JWT sees only tenant A's page.
begin;
  set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000001","tenant_id":"11111111-1111-1111-1111-111111111111","role":"client_user"}';
  set local role cms_test_user;

  do $$
  declare
    visible int;
  begin
    select count(*) into visible from public.pages;
    if visible <> 1 then
      raise exception 'expected 1 visible page for tenant A, got %', visible;
    end if;
  end$$;
commit;

-- 3b. Write isolation: tenant A's JWT cannot insert a row tagged for tenant B.
begin;
  set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000001","tenant_id":"11111111-1111-1111-1111-111111111111","role":"client_user"}';
  set local role cms_test_user;

  do $$
  begin
    begin
      insert into public.pages (tenant_id, slug, title)
      values ('22222222-2222-2222-2222-222222222222', 'leak', 'Cross-tenant write');
      raise exception 'cross-tenant write was not blocked';
    exception
      when others then
        if sqlerrm = 'cross-tenant write was not blocked' then raise; end if;
        -- otherwise: insufficient_privilege / RLS rejection — expected.
    end;
  end$$;
commit;

-- 3c. Super admin claim sees both tenants' pages.
begin;
  set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000099","role":"super_admin"}';
  set local role cms_test_user;

  do $$
  declare
    visible int;
  begin
    select count(*) into visible from public.pages;
    if visible <> 2 then
      raise exception 'expected 2 visible pages for super admin, got %', visible;
    end if;
  end$$;
commit;

\echo '✔ RLS cross-tenant smoke test passed.'
