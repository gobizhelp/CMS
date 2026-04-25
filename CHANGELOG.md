# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project follows [Conventional Commits](https://www.conventionalcommits.org/).

## [Unreleased]

### Added
- Project scaffold: Next.js 16 (App Router) + TypeScript + TailwindCSS 4.
- Test toolchain: Vitest + Testing Library (unit/integration); Playwright (e2e).
- Zod input validation helper at `lib/validate.ts`.
- Developer documentation: `PLAN.md`, `plan/**`, `CLAUDE.md`, `AGENTS.md`, `README.md`.
- `.env.local.example` listing every environment variable needed across phases.
- Supabase migrations for core tables: `tenants`, `profiles`, `site_settings`,
  `pages`, `posts`, `campaigns`, `media`, with `tenant_id` FKs and indexes.
- Row-level security policies on every tenant-scoped table; `jwt_tenant_id()`
  + `is_super_admin()` helpers for use in policies.
- `media` Supabase Storage bucket with path-prefix per-tenant isolation.
- `handle_new_user()` trigger auto-creates a `profiles` row when a user signs
  up (FK to `auth.users`).
- `supabase/config.toml` for `supabase start` / `supabase db reset`.
- Vanilla-Postgres test path: `tests/db/auth-storage-stubs.sql`,
  `supabase/tests/rls-cross-tenant.sql`, and `pnpm test:db` (validates
  migrations apply clean + cross-tenant RLS blocks reads and writes).
