# Phase 10 — AI Usage Billing

**Goal:** Tenants pay for AI usage via prepaid credits; balance enforced atomically; revenue surfaced in the hub.
**Depends on:** Phase 6 (Stripe), Phase 9 (AI provider clients).
**Module spec:** `plan/modules/ai-billing.md`.

---

## 10A — Schema & Atomic Deduction

The data + locking primitive.

- [ ] Migrations for `ai_credits`, `ai_usage_log`, `ai_credit_packs`, `ai_credit_purchases`.
- [ ] SQL function `deduct_ai_credits(p_tenant_id, p_amount)` (atomic, fails if insufficient).
- [ ] `lib/aiCredits.ts`: `deductCredits()` calls the RPC; `InsufficientCreditsError` mapped to HTTP 402.
- [ ] Concurrency test: 10 simultaneous deducts on a balance of 5 credits → exactly 5 succeed.

**Done when:** The concurrency test passes; balance never goes negative.

---

## 10B — Usage Logging & Cost Calculation

Record every call; refund overestimates.

- [ ] Per-call flow in every AI route: estimate → deduct → call API → recompute exact cost → refund the diff → log.
- [ ] `logUsage()` writes `ai_usage_log` row with model, tokens, credits, feature.
- [ ] Centralize the wrapper so each AI route (Phase 9 endpoints) routes through it.
- [ ] Cost rate config table or constants — adjustable.

**Done when:** Every Phase-9 AI surface writes a log row and updates the balance correctly.

---

## 10C — Stripe Credit Packs

Purchase flow.

- [ ] Stripe products/prices created in dashboard; `stripe_price_id` rows seeded into `ai_credit_packs`.
- [ ] `POST /api/ai/credits/checkout` — creates a Stripe Checkout session for the chosen pack; returns redirect URL.
- [ ] Stripe webhook (extending Phase 6 handler) listens for `checkout.session.completed` with metadata `{tenantId, packId}`.
- [ ] On webhook: insert `ai_credit_purchases`; bump `ai_credits.balance`.

**Done when:** Sandbox checkout flow completes and the balance updates from the webhook (not the redirect URL — redirects are unreliable).

---

## 10D — Purchase UI & Usage Dashboard

Tenant-facing surface.

- [ ] Settings → AI & Credits page.
- [ ] Pack picker (cards with price/credits, "Buy" button).
- [ ] Balance display.
- [ ] Usage table for current month: per-feature credit totals.
- [ ] Full usage history page.

**Done when:** Tenant can view balance, click Buy, complete Checkout, and see updated balance + new purchase row.

---

## 10E — Low-balance Alerts

Resend email when balance crosses threshold.

- [ ] Trigger inside `deductCredits` when post-decrement balance < threshold AND `last_low_alert_at < now() - interval '24h'`.
- [ ] Send Resend email to tenant owner (configurable threshold default 100).
- [ ] Stamp `last_low_alert_at`.

**Done when:** Spending balance below threshold sends one email; further deducts that day don't send more.

---

## 10F — Super Admin Revenue View

Hub-side reporting.

- [ ] `/hub/ai-revenue` page (super_admin only).
- [ ] Aggregate: total credits sold this month ($), total AI cost incurred (~$ from `ai_usage_log`), margin.
- [ ] Per-tenant breakdown table.
- [ ] CSV export.

**Done when:** Numbers reconcile against Stripe dashboard for credits sold; AI cost approximates `usage_log` rate cards.
