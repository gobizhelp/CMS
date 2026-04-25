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
pnpm test:db       # Apply migrations + cross-tenant RLS smoke against a temp Postgres
pnpm lint          # ESLint
```

`pnpm test` exits 0 with no tests collected; this is intentional during early phases.

### Database

Two paths for working with the schema:

**Recommended (full local stack):** install the Supabase CLI and run

```bash
supabase start          # spins up Postgres + Auth + Storage in Docker
supabase db reset       # applies every migration in supabase/migrations/
```

**Lightweight (no Docker):** the repo ships a vanilla-Postgres harness that
applies the migrations against a temp database and runs the cross-tenant RLS
smoke test. Requires `psql` and superuser access (defaults to `sudo -u postgres`):

```bash
pnpm test:db
# Override the psql invocation if needed:
PSQL='psql -U postgres -h localhost' pnpm test:db
```

This path uses `tests/db/auth-storage-stubs.sql` to provide minimal fakes for
Supabase's `auth.*` and `storage.*` schemas — never apply the stubs to a real
Supabase project.

## Layout

| Path | Purpose |
|---|---|
| `app/` | Next.js App Router pages + API routes |
| `lib/` | Server-side helpers (Supabase, GitHub, AI, validation, etc.) |
| `tests/{unit,integration,e2e}` | Test suites |
| `tests/db/` | Vanilla-Postgres validation harness (stubs + run-local.sh) |
| `supabase/migrations/` | SQL migrations + RLS |
| `supabase/tests/` | DB-level test SQL (cross-tenant RLS, etc.) |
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
