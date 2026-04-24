# Phase 5 — Booking & Calendar

**Goal:** Customers can book appointments via a widget on a static page; agency admin sees them on a calendar.
**Depends on:** Phase 1, Phase 2.
**Module spec:** `plan/modules/booking.md`.

---

## 5A — Services & Availability

Configure what can be booked and when.

- [ ] `services` CRUD UI (name, description, duration, price, buffer, active flag).
- [ ] Availability rule UI: weekly schedule grid (day-of-week × start/end).
- [ ] Blackout dates UI: pick a date + reason.
- [ ] All routes tenant-scoped + Zod-validated.

**Done when:** I can configure a tenant with 2 services, M–F 9–5 availability, and a blackout next Tuesday.

---

## 5B — Public Booking API

The server-side that the widget will call.

- [ ] `GET /api/booking/slots?service_id=...&date=...` — computes slots from availability − blackouts − existing appointments.
- [ ] `POST /api/booking/create` — validates slot still available, creates appointment, auto-creates contact.
- [ ] Public (no auth), tenant-scoped via `X-Forwarded-Host`.
- [ ] Rate limited (Upstash or Vercel) — guard against abuse.

**Done when:** `curl` against the public endpoint returns correct slots; double-booking the same slot returns 409.

---

## 5C — Embeddable Widget

Vanilla-JS snippet client drops on the static site.

- [ ] `/widget/booking.js` — single bundle, no React dependency.
- [ ] Renders into `<div id="cms-booking">` with service picker, date picker, slot list, form.
- [ ] Calls 5B endpoints.
- [ ] CSS-scoped (BEM or shadow DOM) so client site styles don't bleed in.
- [ ] Snippet generator in `/admin/bookings/embed` shows the `<script>` tag to copy.

**Done when:** Pasting the snippet on a plain HTML page produces a working booking flow against the staging tenant.

---

## 5D — Admin Calendar

Visualize and manage appointments.

- [ ] Month / week / day views (use a library — FullCalendar or react-big-calendar).
- [ ] Appointment list view with filters (status, service, date range).
- [ ] Click appointment → detail panel: customer info, status changes, notes, link to invoice.
- [ ] Manual create / edit / cancel from admin.

**Done when:** Bookings made via the widget appear in real time (or on refresh) in the calendar.

---

## 5E — Confirmation Notifications

Close the loop with email.

- [ ] React Email templates: customer confirmation, agency notification.
- [ ] Send on `appointments.status` transitions (`pending` → `confirmed`, `confirmed` → `cancelled`).
- [ ] Reuses Phase 4's Resend client.

**Done when:** Booking creates two emails (customer + tenant owner); cancellation triggers the cancellation template.
