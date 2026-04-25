-- Minimal stubs for Supabase's auth + storage schemas, so the migrations in
-- supabase/migrations can be applied against a vanilla Postgres for syntax
-- + RLS testing. Real Supabase ships these schemas pre-populated; never apply
-- this file there.

create schema if not exists auth;
create schema if not exists storage;

create table if not exists auth.users (
  id                  uuid primary key default gen_random_uuid(),
  email               text,
  raw_user_meta_data  jsonb not null default '{}'::jsonb,
  created_at          timestamptz not null default now()
);

create or replace function auth.uid()
returns uuid
language sql
stable
as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;

create or replace function auth.jwt()
returns jsonb
language sql
stable
as $$
  select coalesce(nullif(current_setting('request.jwt.claims', true), ''), '{}')::jsonb
$$;

create table if not exists storage.buckets (
  id          text primary key,
  name        text not null,
  public      boolean not null default false,
  created_at  timestamptz not null default now()
);

create table if not exists storage.objects (
  id          uuid primary key default gen_random_uuid(),
  bucket_id   text references storage.buckets(id),
  name        text not null,
  owner       uuid,
  metadata    jsonb,
  created_at  timestamptz not null default now()
);

-- storage.foldername returns the folder segments of a path, excluding the file.
-- E.g. 'tenant-a/img/cover.png' → {'tenant-a','img'}; 'cover.png' → {}.
create or replace function storage.foldername(_name text)
returns text[]
language sql
immutable
as $$
  select case
    when array_length(string_to_array(_name, '/'), 1) <= 1 then array[]::text[]
    else (string_to_array(_name, '/'))[1:array_length(string_to_array(_name, '/'), 1) - 1]
  end
$$;
