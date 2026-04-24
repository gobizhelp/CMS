# Testing, Branching, Changelog & CLAUDE.md

How to keep changes compartmentalized so one feature doesn't break another.

## Environments

| Environment | Purpose | Supabase | Vercel |
|---|---|---|---|
| `local` | Day-to-day development | Supabase CLI local instance | `next dev` |
| `preview` | Per-PR/branch testing | Shared staging Supabase project | Vercel preview (auto on PR) |
| `production` | Live | Production Supabase project | Vercel production |

Vercel auto-creates a preview URL per branch (`https://cms-git-branch-name.vercel.app`). Use it to test end-to-end against staging Supabase before merging.

## Test Layout

```
/tests
├── /unit                         # No DB, no network
│   ├── bookingService.test.ts    # Slot calculation
│   ├── invoiceService.test.ts    # Numbering, totals
│   ├── github.test.ts            # HTML commit builder
│   └── tenant.test.ts            # Hostname → tenant resolution
├── /integration                  # API routes against local Supabase
│   ├── pages.test.ts             # Page CRUD + publish → GitHub commit
│   ├── booking.test.ts           # Slot fetch + appointment creation
│   └── webhooks.test.ts          # Twilio/Resend inbound
└── /e2e                          # Playwright
    ├── auth.spec.ts              # Login, tenant isolation
    ├── site-editor.spec.ts       # Edit → publish → verify GitHub commit
    └── invoice-pay.spec.ts       # Create → pay → PAID
```

Tools:
- **Vitest** — unit + integration (TS-native, fast).
- **Playwright** — E2E browser flows.
- **Supabase CLI** — `supabase start` for integration tests.
- **MSW** — mock GitHub, Stripe, Twilio, Resend in unit/integration.

## Compartmentalization Pattern

Each module is self-contained:
- One API route file: `app/api/{module}/route.ts`.
- One service lib if logic is non-trivial: `lib/{module}Service.ts`.
- One migration file per schema change.
- Tests live alongside the module.

Changing `lib/bookingService.ts` should not require touching invoices, media, or the site editor.

## Branch / PR Workflow

```
main (production)
  └── feature/booking-calendar    → preview URL → merge when tests pass
  └── feature/invoice-pdf         → preview URL → merge when tests pass
  └── fix/tenant-rls-bug          → hotfix
```

- Never push directly to `main`.
- Vercel previews are how we test UI changes safely.
- Supabase migrations run against production manually after merge (reviewed first).

## CHANGELOG.md

[Keep a Changelog](https://keepachangelog.com) format. Updated on every meaningful PR.

```markdown
## [Unreleased]
### Added
- Booking widget embeddable JS snippet
### Fixed
- Tenant RLS policy on campaigns table

## [0.2.0] - 2026-04-24
### Added
- Invoice editor with auto-increment numbering per tenant
- Stripe webhook handler for payment events
```

## Conventional Commits

Format: `type(scope): description`

| Type | When |
|---|---|
| `feat` | New feature |
| `fix` | Bug fix |
| `chore` | Deps, config |
| `test` | Adding/fixing tests |
| `docs` | Docs only |
| `refactor` | Code change, no behavior change |
| `security` | Security fix |

Examples:
```
feat(bookings): add availability slot API with blackout date support
fix(invoices): correct tax rounding on line items
security(webhooks): add Twilio signature verification
```

## CLAUDE.md (created in Phase 1A)

Repo-root file telling Claude (and humans) the rules.

```markdown
# CMS — Claude Coding Guide

## Architecture
- Next.js App Router. All API logic in `app/api/*/route.ts`. No Express.
- Supabase for DB. Service-role client only in API routes; never in client components.
- Tenant-scoped DB queries MUST include `tenant_id` filter (defense in depth, even with RLS).
- GitHub API (lib/github.ts) handles all HTML commits; never write HTML to disk.

## Patterns to always follow
- Validate API inputs with Zod before touching DB.
- Verify webhook signatures (Stripe, Twilio, Resend) before processing.
- Never expose SUPABASE_SERVICE_ROLE_KEY or any secret to the browser.
- New DB tables: tenant_id FK + RLS policy + migration in supabase/migrations.
- Every new API route: auth check + tenant resolution + input validation.
- Rate-limit public routes (booking widget, /pay, webhooks).

## What NOT to do
- No Prisma — Supabase client directly.
- No filesystem writes — Vercel functions are stateless.
- No new env vars without adding them to .env.local.example.
- No new deps without justification — check if a lib/* already covers it.

## Testing
- Unit tests for service logic in /tests/unit.
- Integration tests for API routes — local Supabase (`supabase start`).
- Run `vitest run` before pushing.

## Commit format
feat|fix|chore|test|docs|refactor|security(scope): description
```
