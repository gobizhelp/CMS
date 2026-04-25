-- Phase 1B: media bucket + per-tenant path isolation policies.
-- Files live under <tenant_id>/<path>. Storage RLS pins the first
-- folder segment to the caller's tenant_id JWT claim.

insert into storage.buckets (id, name, public)
values ('media', 'media', true)
on conflict (id) do nothing;

drop policy if exists "media: read"   on storage.objects;
drop policy if exists "media: insert" on storage.objects;
drop policy if exists "media: update" on storage.objects;
drop policy if exists "media: delete" on storage.objects;

create policy "media: read"
  on storage.objects for select
  using (
    bucket_id = 'media' and (
      public.is_super_admin()
      or (storage.foldername(name))[1] = public.jwt_tenant_id()::text
    )
  );

create policy "media: insert"
  on storage.objects for insert
  with check (
    bucket_id = 'media' and (
      public.is_super_admin()
      or (storage.foldername(name))[1] = public.jwt_tenant_id()::text
    )
  );

create policy "media: update"
  on storage.objects for update
  using (
    bucket_id = 'media' and (
      public.is_super_admin()
      or (storage.foldername(name))[1] = public.jwt_tenant_id()::text
    )
  )
  with check (
    bucket_id = 'media' and (
      public.is_super_admin()
      or (storage.foldername(name))[1] = public.jwt_tenant_id()::text
    )
  );

create policy "media: delete"
  on storage.objects for delete
  using (
    bucket_id = 'media' and (
      public.is_super_admin()
      or (storage.foldername(name))[1] = public.jwt_tenant_id()::text
    )
  );
