# Security Guardrails & Verification Checklist

## Security Guardrails

Apply to every line of code in this project.

| Area | Rule |
|---|---|
| Secrets | `.env.local` / Vercel env vars only. Never in code or committed files. |
| Supabase service key | Server-side API routes only. Never in client components or browser. |
| Webhook verification | Always verify signatures: Stripe (`webhooks.constructEvent`), Twilio (`validateRequest`), Resend (HMAC header). |
| Input validation | Zod schema on every API route — reject malformed input before it touches DB. |
| Tenant isolation | RLS at DB + explicit `tenant_id` filter in every query (defense in depth). |
| Rate limiting | Public routes (`/api/booking/*`, `/pay/*`, `/api/webhooks/*`) get rate limiting (Upstash or Vercel). |
| CORS | Allow only known origins on routes serving public widgets. |
| CSP | Set `Content-Security-Policy` headers in `next.config.ts`. |
| SQL injection | Not possible via Supabase JS client (parameterized) — avoid raw SQL strings. |
| Auth on every route | Every admin API route checks Supabase session + role first. |
| No PII in logs | Strip emails/phones from `console.log` and error messages. |
| GitHub token scope | App or PAT scoped to `contents:write` on org repos only — minimum permissions. |

## Verification Checklist (end-to-end smoke tests)

### Multi-tenancy
- [ ] `client1.com/admin` loads the CMS; user sees only client1's data (RLS confirmed in Supabase logs).
- [ ] `manage.yourdomain.com` shows all tenants (super_admin bypasses RLS).
- [ ] A `client_user` JWT cannot access another tenant's Supabase rows (RLS blocks).

### Site publishing
- [ ] Editing + publishing a page commits the right HTML file to the right client repo.
- [ ] Vercel detects the push and deploys; `client1.com/about` shows updated content.

### Booking
- [ ] Booking widget JS snippet loads on a static HTML page and fetches real-time slots.
- [ ] Appointment records are scoped to the correct `tenant_id`.

### Payments
- [ ] Stripe payment on `/pay/INV-xxxx` → webhook → invoice marked PAID, transaction recorded.
- [ ] Square payment flows through the abstraction without changing invoice logic.

### Conversations
- [ ] Inbound SMS to tenant's Twilio number appears in their conversation inbox.
- [ ] Inbound email via Resend inbound parse appears in their conversation inbox.
- [ ] Admin reply sends via correct channel.

### AI agent + billing
- [ ] AI "Improve" button rewrites copy via Claude.
- [ ] Agent processes a natural-language prompt and takes actions across multiple modules.
- [ ] Tenant with zero credits gets HTTP 402; agent shows "Top up credits" prompt.
- [ ] Stripe Checkout → payment → webhook → balance increases.
- [ ] Concurrent AI calls don't overdraft the balance (atomic decrement).
- [ ] Usage dashboard shows per-feature breakdown for the current month.

## Critical Files (once built)

| File | Purpose |
|---|---|
| `middleware.ts` | Tenant resolution from hostname (core of multi-tenancy) |
| `lib/github.ts` | GitHub API client for committing HTML files (core of publishing) |
| `lib/supabase.ts` | Supabase server/browser clients + RLS-aware helpers |
| `supabase/migrations/` | All SQL + RLS (source of truth for the data model) |
| `lib/paymentService.ts` | Stripe + Square abstraction |
| `lib/anthropic.ts`, `lib/openai.ts` | AI provider clients |
| `lib/agentTools.ts` | Tool registry for the AI agent |
| `app/api/ai/agent/route.ts` | Streaming agent endpoint |
| `lib/aiCredits.ts` | Atomic credit deduction + usage logging |
| `app/api/webhooks/{stripe,twilio,resend}/route.ts` | Inbound webhooks |
| `app/pay/[invoiceId]/page.tsx` | Public hosted payment page |
| `CLAUDE.md` | AI coding guidance (read at session start) |
| `CHANGELOG.md` | Feature + change history |
