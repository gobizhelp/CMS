# Phase 6 — Payments & Invoicing

**Goal:** Connect Stripe/Square per tenant; create invoices; customer pays via a hosted page.
**Depends on:** Phase 1, Phase 2. Optional integration with Phase 5 (auto-generate invoice from appointment).
**Module spec:** `plan/modules/payments-invoicing.md`.

---

## 6A — Provider Connect

Per-tenant credentials, OAuth where possible.

- [ ] Stripe OAuth flow (Stripe Connect express) for connecting a tenant's account.
- [ ] Square OAuth flow.
- [ ] `payment_providers` rows store credentials encrypted at rest (Supabase `pgcrypto` or app-layer KMS).
- [ ] Provider settings UI in `/admin/invoices/payment-settings`.
- [ ] Disconnect action.

**Done when:** A tenant connects their Stripe sandbox account; the row shows `active: true`.

---

## 6B — Payment Service Abstraction

One interface, two providers.

- [ ] `lib/stripe.ts` — Stripe client thin wrapper.
- [ ] `lib/square.ts` — Square client thin wrapper.
- [ ] `lib/paymentService.ts` — `createPaymentIntent`, `capturePayment`, `refundPayment` dispatching by provider.
- [ ] Unit tests with MSW mocking the Stripe + Square APIs.

**Done when:** Tests show that swapping provider in a tenant config doesn't change the calling code.

---

## 6C — Webhook Handlers

Inbound events from providers.

- [ ] `/api/webhooks/stripe` with signature verification (`stripe.webhooks.constructEvent`).
- [ ] `/api/webhooks/square` with signature verification.
- [ ] Map events to internal updates: payment_succeeded → invoice paid, refund → transaction refunded.
- [ ] Idempotency: log provider event ID; ignore duplicates.

**Done when:** Replaying a Stripe test webhook updates the matching invoice exactly once.

---

## 6D — Invoice Editor

Compose and save invoices.

- [ ] Invoice editor: line items (qty, unit price, total), tax, total.
- [ ] Auto-incremented `invoice_number` per tenant (format `INV-0001`).
- [ ] Draft / Sent / Paid / Overdue / Cancelled status flow.
- [ ] List view with filters.

**Done when:** I can save a draft invoice and reload to see the same numbers.

---

## 6E — Hosted Payment Page

The dynamic exception to the static-site rule.

- [ ] `app/pay/[invoiceId]/page.tsx` — public, no auth, Server Component reading invoice + tenant branding.
- [ ] Provider client renders the appropriate checkout (Stripe Payment Element / Square SDK).
- [ ] Confirmation screen after payment.
- [ ] Send action on the invoice editor: emails the customer via Resend with link to `client1.com/pay/INV-xxxx`.
- [ ] Verify the `/pay/*` rewrite is in `client-site-template/vercel.json`.

**Done when:** I send a sandbox invoice; clicking the link in the email loads the hosted page; paying with a test card flips the invoice to `paid` via webhook.

---

## 6F — Auto-generate from Appointments + Transaction History

Tie Phases 5 and 6 together.

- [ ] On `appointments.status` → `completed`, generate a draft invoice from the service price.
- [ ] Link invoice → appointment via `appointments.invoice_id`.
- [ ] Transaction history view per tenant with filters.

**Done when:** Marking an appointment complete creates a draft invoice automatically; the contact's history shows both records.
