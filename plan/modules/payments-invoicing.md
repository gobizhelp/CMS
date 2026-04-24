# Payments & Invoicing

Stripe and Square as initial providers, with a service abstraction so adding PayPal etc. later doesn't rewrite payment logic.

## Architecture

- Each tenant connects their own Stripe/Square account (OAuth/API key) — money goes directly to them.
- Optionally, platform-level Stripe Connect to take a cut (configurable).
- Payment intents created server-side; keys never leave the server.

## Payment Tables

```sql
create table payment_providers (
  id           uuid primary key default gen_random_uuid(),
  tenant_id    uuid references tenants(id),
  provider     text not null check (provider in ('stripe','square')),
  access_token text not null,              -- encrypted at rest
  account_id   text not null,              -- Stripe account / Square merchant
  active       boolean default true,
  created_at   timestamptz default now(),
  unique (tenant_id, provider)
);

create table transactions (
  id              uuid primary key default gen_random_uuid(),
  tenant_id       uuid references tenants(id),
  invoice_id      uuid references invoices(id),
  provider        text not null,
  provider_txn_id text not null,           -- Stripe PaymentIntent / Square Payment
  amount          numeric not null,
  currency        text default 'usd',
  status          text not null check (status in ('pending','succeeded','failed','refunded')),
  created_at      timestamptz default now()
);
```

## Payment Service Abstraction

`lib/paymentService.ts` exposes a unified interface; underlying clients live in `lib/stripe.ts` and `lib/square.ts`.

```ts
createPaymentIntent({ tenantId, amount, currency, metadata })
capturePayment({ tenantId, paymentIntentId })
refundPayment({ tenantId, transactionId })
```

## Invoice Tables

```sql
create table invoices (
  id             uuid primary key default gen_random_uuid(),
  tenant_id      uuid references tenants(id),
  invoice_number text not null,            -- e.g. "INV-0042"
  contact_id     uuid references contacts(id),
  customer_name  text not null,
  customer_email text not null,
  line_items     jsonb not null,           -- [{description, qty, unit_price, total}]
  subtotal       numeric not null,
  tax            numeric default 0,
  total          numeric not null,
  status         text default 'draft'
                 check (status in ('draft','sent','paid','overdue','cancelled')),
  due_date       date,
  paid_at        timestamptz,
  notes          text,
  created_at     timestamptz default now(),
  updated_at     timestamptz default now(),
  unique (tenant_id, invoice_number)
);
```

Invoice number is auto-incremented per tenant (e.g. via a `invoice_counters` table or sequence-per-tenant pattern).

## Invoice Flow

1. Admin creates an invoice (manual or auto from a completed appointment).
2. System assigns invoice number per tenant.
3. Admin clicks "Send" → customer gets a Resend email with link to `client1.com/pay/INV-0042`.
4. Customer pays via Stripe or Square on the hosted page.
5. Webhook updates invoice → `paid`; transaction recorded.

`/pay/[invoiceId]` is a **dynamic** Next.js route — exception to the static-site rule. The client `vercel.json` rewrite for `/pay/*` routes it to the CMS.

## Admin UI

```
Sidebar: [...] [Invoices ▼]
                  ├── Invoice list
                  ├── New invoice
                  └── Payment settings
```
