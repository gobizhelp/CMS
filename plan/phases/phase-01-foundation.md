# Phase 1 — Foundation & DX Setup

**Goal:** Everything that has to exist before any feature work can start. App scaffold, database, auth, tenant resolution, GitHub/Vercel wiring.
**Depends on:** nothing.

Split into four small sub-phases so each lands as its own PR.

---

## 1A — Project Scaffold & Documentation

The empty repo, ready for a developer (or Claude) to start working.

- [ ] `create-next-app` with App Router + TypeScript + TailwindCSS.
- [ ] `CLAUDE.md` written (see `plan/testing-and-conventions.md`) — architecture rules, patterns, security gates.
- [ ] `CHANGELOG.md` initialized; conventional-commit format documented in `README.md`.
- [ ] Vitest + Playwright installed; `/tests/{unit,integration,e2e}` directories scaffolded.
- [ ] `.env.local.example` with every variable name (no values).
- [ ] Zod installed; placeholder validation wrapper in `lib/validate.ts`.

**Done when:** `next dev` runs, `vitest run` finds zero tests but exits 0, `playwright test` runs the placeholder smoke spec.

---

## 1B — Supabase: Projects & Migrations

Database, RLS, storage — but no auth wiring yet.

- [ ] Create production Supabase project.
- [ ] Create staging Supabase project (used by Vercel preview deployments).
- [ ] Supabase CLI installed; `supabase start` works locally.
- [ ] Migrations under `/supabase/migrations` for all core tables (see `plan/database-schema.md`).
- [ ] RLS policies on every tenant-scoped table.
- [ ] Storage buckets: per-tenant media folders.

**Done when:** `supabase db reset` against local applies all migrations clean; querying as a user with mismatched `tenant_id` returns zero rows.

---

## 1C — Auth & Tenant Resolution

The most security-sensitive sub-phase. Get this wrong and tenants leak into each other.

- [ ] Supabase Auth wired into Next.js: server client, browser client, session middleware.
- [ ] `auth.users` linked to `profiles` (role + tenant_id) via trigger or signup flow.
- [ ] JWT custom claim: `tenant_id` injected at sign-in.
- [ ] `middleware.ts`: read `X-Forwarded-Host`, look up tenant in Supabase, attach to request.
- [ ] Helpers in `lib/auth.ts`: `requireRole()`, `withTenant()` — for API routes.
- [ ] One smoke test: a `client_user` JWT cannot read another tenant's `pages` row (RLS check).

**Done when:** the smoke test passes; visiting `localhost:3000` with a forged `X-Forwarded-Host` doesn't surface another tenant's data.

---

## 1D — GitHub & Vercel Integration

The publishing pipeline that turns Supabase rows into deployed HTML.

- [ ] GitHub App or PAT created; permissions scoped to `contents:write` on the org's site repos.
- [ ] `lib/github.ts` skeleton (no real commits yet — just a wrapper around `octokit` with auth).
- [ ] `client-site-template` repo created on GitHub with `vercel.json` rewrites and a placeholder `index.html`.
- [ ] First test client tenant created in Supabase, pointing to a test client-site repo.
- [ ] Vercel project connected to the CMS repo; preview deployments confirmed working on a branch push.
- [ ] Vercel project connected to one test client repo; custom domain wired; rewrite to CMS confirmed by hitting `/admin` and seeing a CMS response.

**Done when:** `testclient.example.com/admin` loads the CMS, middleware identifies the tenant, and the CMS shows a (still empty) admin shell.
