# Booking & Calendar Module

Clients accept appointments for their services. Because the public site is static HTML, the booking widget is delivered as an embeddable JS snippet (Calendly-style) that calls the API dynamically.

## How It Works

1. Client creates services (name, duration, price, buffer).
2. Client sets availability (days/hours) + blackout dates.
3. CMS generates a `<script>` snippet — client drops it into a page section in the editor.
4. Widget renders on the static page, fetches real-time availability from the API, submits bookings.
5. Confirmed appointments appear in the admin calendar.
6. Confirmation emails sent to both the client and the customer via Resend.

## Tables

```sql
create table services (
  id            uuid primary key default gen_random_uuid(),
  tenant_id     uuid references tenants(id),
  name          text not null,
  description   text,
  duration_mins int not null,
  price         numeric,
  currency      text default 'usd',
  active        boolean default true,
  created_at    timestamptz default now()
);

create table availability (
  id          uuid primary key default gen_random_uuid(),
  tenant_id   uuid references tenants(id),
  day_of_week int not null,                -- 0=Sun, 6=Sat
  start_time  text not null,               -- "09:00"
  end_time    text not null                -- "17:00"
);

create table blackout_dates (
  id        uuid primary key default gen_random_uuid(),
  tenant_id uuid references tenants(id),
  date      date not null,
  reason    text
);

create table appointments (
  id             uuid primary key default gen_random_uuid(),
  tenant_id      uuid references tenants(id),
  service_id     uuid references services(id),
  contact_id     uuid references contacts(id),
  customer_name  text not null,
  customer_email text not null,
  customer_phone text,
  start_time     timestamptz not null,
  end_time       timestamptz not null,
  status         text default 'pending'
                 check (status in ('pending','confirmed','cancelled','completed')),
  notes          text,
  invoice_id     uuid references invoices(id),
  created_at     timestamptz default now()
);
```

All tables get the standard tenant-isolation RLS policy.

## Admin UI

```
Sidebar: [...] [Bookings ▼]
                   ├── Calendar
                   ├── Appointments
                   └── Services
```

## Public Endpoints (no auth, tenant-scoped, rate-limited)

- `GET  /api/booking/slots?service_id=...&date=...` — available time slots
- `POST /api/booking/create` — submit a booking; auto-creates contact if needed
