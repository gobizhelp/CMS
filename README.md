# CMS

A white-label, multi-tenant CMS that powers many client websites from a single codebase. Each client signs in at `/admin` on their own domain (via Vercel rewrite to this app); the agency manages every tenant from a separate hub URL. Static HTML per client is committed to GitHub and deployed by Vercel; the CMS is the dynamic surface for `/admin`, `/api`, and `/pay`.

For the full architecture, schemas, and phased plan, see [`PLAN.md`](./PLAN.md) and [`plan/`](./plan).

## Local Development

```bash
pnpm install
pnpm dev
# http://localhost:3000
```

## Tests

```bash
pnpm test          # Vitest (unit + integration)
pnpm test:watch    # Vitest watch mode
pnpm test:e2e      # Playwright (first run: pnpm exec playwright install --with-deps chromium)
pnpm lint          # ESLint
```

`pnpm test` exits 0 with no tests collected; this is intentional during early phases.

## Layout

| Path | Purpose |
|---|---|
| `app/` | Next.js App Router pages + API routes |
| `lib/` | Server-side helpers (Supabase, GitHub, AI, validation, etc.) |
| `tests/{unit,integration,e2e}` | Test suites |
| `supabase/migrations/` | SQL migrations + RLS (added in Phase 1B) |
| `plan/` | Implementation plan, split per phase + per module |

## Environment Variables

Copy `.env.local.example` to `.env.local` and fill in values for the phases you're working on.

## Conventional Commits

Every commit must follow `type(scope): description`:

| Type | When |
|---|---|
| `feat` | New feature |
| `fix` | Bug fix |
| `chore` | Deps / config |
| `test` | Adding or fixing tests |
| `docs` | Documentation only |
| `refactor` | Code change with no behavior change |
| `security` | Security fix |

Examples:
```
feat(bookings): add availability slot API with blackout date support
fix(invoices): correct tax rounding on line items
security(webhooks): add Twilio signature verification
```

See [`plan/testing-and-conventions.md`](./plan/testing-and-conventions.md) for the full convention guide.
