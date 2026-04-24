# AI Usage Billing

You front the Anthropic/OpenAI API costs. The AI billing module passes those costs to tenants via a **prepaid credit wallet** — simple, predictable, no surprise invoices.

## Model

Tenants buy credit packs upfront via Stripe. Every AI call deducts credits based on actual token usage. Out of credits → AI features locked until top-up.

Why prepaid (vs. postpaid metered):
- No chasing unpaid invoices or failed cards.
- Tenants control spend — no bill shock.
- Simpler than Stripe usage records + monthly invoices.
- You always collect before serving costs.

## Credit Rates

Credits are an internal unit (e.g. 1 credit = $0.01). Markup over actual API cost is yours to set.

| Model | Input / 1M | Output / 1M | Approx credits |
|---|---|---|---|
| `claude-sonnet-4-6` | $3 | $15 | 1 credit / ~500 tokens |
| `claude-opus-4-7` | $15 | $75 | 1 credit / ~100 tokens |
| `gpt-4o` | $5 | $15 | 1 credit / ~300 tokens |

Rates stored in a config table — adjustable without code changes.

## Tables

```sql
create table ai_credits (
  tenant_id          uuid primary key references tenants(id),
  balance            int not null default 0,
  last_low_alert_at  timestamptz,
  updated_at         timestamptz default now()
);

create table ai_usage_log (
  id              uuid primary key default gen_random_uuid(),
  tenant_id       uuid references tenants(id),
  model           text not null,
  input_tokens    int not null,
  output_tokens   int not null,
  credits_charged int not null,
  feature         text,                    -- "agent" | "improve_copy" | "blog_draft" | ...
  created_at      timestamptz default now()
);

create table ai_credit_packs (
  id              uuid primary key default gen_random_uuid(),
  name            text not null,           -- "Starter" | "Pro" | "Business"
  credits         int not null,
  price_cents     int not null,
  stripe_price_id text not null,
  active          boolean default true
);

create table ai_credit_purchases (
  id                uuid primary key default gen_random_uuid(),
  tenant_id         uuid references tenants(id),
  pack_id           uuid references ai_credit_packs(id),
  credits           int not null,
  stripe_payment_id text not null,
  created_at        timestamptz default now()
);
```

## Atomic Deduction

```sql
create function deduct_ai_credits(p_tenant_id uuid, p_amount int) returns void as $$
begin
  update ai_credits
  set balance = balance - p_amount, updated_at = now()
  where tenant_id = p_tenant_id and balance >= p_amount;

  if not found then
    raise exception 'insufficient_credits';
  end if;
end;
$$ language plpgsql;
```

```ts
// lib/aiCredits.ts
export async function deductCredits(tenantId: string, estimated: number) {
  const { error } = await supabase.rpc('deduct_ai_credits', {
    p_tenant_id: tenantId, p_amount: estimated,
  });
  if (error) throw new InsufficientCreditsError();
}

export async function logUsage(p: {
  tenantId: string; model: string;
  inputTokens: number; outputTokens: number;
  creditsCharged: number; feature: string;
}) {
  await supabase.from('ai_usage_log').insert(p);
}
```

## Per-Call Flow

1. Estimate credits (model + rough token count).
2. `deductCredits(tenantId, estimate)` — rejects with HTTP 402 if insufficient.
3. Call Anthropic / OpenAI.
4. Read actual token usage from response.
5. Compute exact charge; refund the difference if estimate was over.
6. `logUsage(...)` for the dashboard.

## Credit Purchase Flow

```
Tenant → Settings → AI & Credits → Buy Credits → pick pack
       ↓
Stripe Checkout (one-time)
       ↓
Stripe webhook → /api/webhooks/stripe
       ↓
ai_credit_purchases insert + ai_credits.balance += pack.credits
       ↓
UI shows updated balance
```

- Stripe products/prices created once in the Stripe dashboard.
- `stripe_price_id` stored in `ai_credit_packs` — no hardcoding.
- Webhook signature verified before crediting.

## Low-Balance Alert

Resend email when balance drops below threshold (default 100). Debounced to once per 24h via `last_low_alert_at` on `ai_credits`.

## Admin UI

**Tenant → Settings → AI & Credits:**
```
Credits remaining: 1,240
[Buy 500 — $5]  [Buy 2,000 — $15]  [Buy 10,000 — $50]

Usage this month:
  Agent (command bar)     680
  Improve Copy            120
  Blog Draft              80
  ─────────────────────
  Total                   880  (~$8.80)

[View full usage history]
```

**Super Admin Hub → AI Revenue:**
```
Total credits sold this month:  24,500 ($245)
Total AI cost incurred:         ~$87
Margin:                         ~$158 (64%)

[Per-tenant breakdown]
```
