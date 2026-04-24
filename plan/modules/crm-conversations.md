# CRM: Contacts & Conversations

Every tenant gets a contact database — people who've booked, paid, filled out a form, or been imported manually. Contacts are the connective tissue between bookings, invoices, email campaigns, and conversations.

## Contacts

```sql
create table contacts (
  id          uuid primary key default gen_random_uuid(),
  tenant_id   uuid references tenants(id),
  first_name  text not null,
  last_name   text,
  email       text,
  phone       text,                        -- E.164 (+15551234567)
  tags        text[] default '{}',
  source      text,                        -- "booking" | "form" | "import" | "manual"
  notes       text,
  created_at  timestamptz default now(),
  updated_at  timestamptz default now(),
  unique (tenant_id, email)
);
```

Behaviors:
- Auto-created when a visitor books an appointment or pays an invoice.
- Tagged for campaign segmentation (e.g. "VIP", "newsletter").
- Duplicate detection on ingest: same `(tenant_id, email)` → merge.

### Contacts UI
```
Sidebar: [...] [Contacts]
- List: search, filter by tag.
- Detail: activity timeline (bookings, invoices, messages, campaign sends).
```

## Unified Conversation Inbox (Email + SMS)

A single inbox where the business owner sees inbound/outbound email + SMS, threaded by contact.

### How It Works
- **Email** — each tenant gets an inbound address via Resend inbound parse.
- **SMS** — each tenant provisions a Twilio phone number; inbound messages arrive via webhook.
- Messages stored in DB, surfaced in the admin inbox grouped by contact.
- Replies go out via Resend (email) or Twilio (SMS).

### Tables

```sql
create table conversations (
  id              uuid primary key default gen_random_uuid(),
  tenant_id       uuid references tenants(id),
  contact_id      uuid references contacts(id),
  channel         text not null check (channel in ('email','sms')),
  last_message_at timestamptz,
  created_at      timestamptz default now()
);

create table messages (
  id              uuid primary key default gen_random_uuid(),
  conversation_id uuid references conversations(id),
  direction       text not null check (direction in ('inbound','outbound')),
  body            text not null,
  from_addr       text not null,
  to_addr         text not null,
  provider_msg_id text,                    -- Resend / Twilio ID
  status          text default 'sent'
                  check (status in ('queued','sent','delivered','failed')),
  sent_at         timestamptz default now()
);

create table messaging_providers (
  id              uuid primary key default gen_random_uuid(),
  tenant_id       uuid references tenants(id),
  channel         text not null check (channel in ('email','sms')),
  twilio_number   text,
  resend_inbound  text,
  credentials     jsonb,                   -- encrypted at rest
  active          boolean default true,
  created_at      timestamptz default now()
);
```

### Webhooks
- `POST /api/webhooks/resend` — inbound email parse → thread into conversation.
- `POST /api/webhooks/twilio` — inbound SMS → thread into conversation.

Both verify provider signatures before processing.

### Admin UI
```
Conversations:
├── All (unified)
├── Email
└── SMS

Conversation detail:
├── Contact info sidebar
├── Message thread (chat-style)
└── Reply box (channel selector + send)
```
