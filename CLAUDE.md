@AGENTS.md

# CMS — Claude Coding Guide

See `PLAN.md` and `plan/**` for the full implementation plan, phase-by-phase.

## Architecture
- Next.js App Router. All API logic in `app/api/*/route.ts`. No Express.
- Supabase for DB. Service-role client only in API routes; never in client components.
- Tenant-scoped DB queries MUST include a `tenant_id` filter (defense in depth, even with RLS).
- GitHub API (`lib/github.ts`) handles all HTML commits; never write HTML to disk.

## Patterns to always follow
- Validate API inputs with Zod (use `lib/validate.ts:parseJson`) before touching the DB.
- Verify webhook signatures (Stripe, Twilio, Resend) before processing.
- Never expose `SUPABASE_SERVICE_ROLE_KEY` or any secret to the browser.
- New DB tables: `tenant_id` FK + RLS policy + migration in `supabase/migrations/`.
- Every new API route: auth check + tenant resolution + input validation.
- Rate-limit public routes (booking widget, `/pay`, webhooks).

## What NOT to do
- No Prisma — use the Supabase client directly.
- No filesystem writes — Vercel functions are stateless.
- No new env vars without adding them to `.env.local.example`.
- No new deps without justification — check if a `lib/*` already covers it.

## Testing
- Unit tests for service logic in `tests/unit`.
- Integration tests for API routes in `tests/integration` against local Supabase (`supabase start`).
- E2E browser flows in `tests/e2e` via Playwright.
- Run `pnpm test` (Vitest) before pushing.

## Commit format
Conventional Commits: `feat|fix|chore|test|docs|refactor|security(scope): description`.
See `plan/testing-and-conventions.md` for examples.
