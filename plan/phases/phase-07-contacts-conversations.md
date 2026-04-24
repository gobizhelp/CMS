# Phase 7 — Contacts & Conversations

**Goal:** A unified inbox where the tenant owner sees and replies to all email + SMS, with a CRM contact behind every thread.
**Depends on:** Phase 1, Phase 2. Phase 4 provides Resend client; Phase 5/6 provide auto-create triggers.
**Module spec:** `plan/modules/crm-conversations.md`.

---

## 7A — Contact CRUD & Auto-creation

Manual + automatic contact creation.

- [ ] Contact CRUD endpoints + forms.
- [ ] Auto-create on appointment creation (Phase 5) and invoice creation (Phase 6).
- [ ] Dedup on `(tenant_id, email)` — merge or skip on conflict.
- [ ] Tag CRUD (free-form string array).

**Done when:** Creating an appointment for a new email creates a contact; creating it again updates the existing contact.

---

## 7B — Contact UI

List and detail views.

- [ ] Contact list: search by name/email/phone, filter by tag.
- [ ] Contact detail: profile fields editor + activity timeline (bookings, invoices, messages, campaign sends).
- [ ] Bulk actions: tag, delete, export CSV.

**Done when:** A contact's timeline shows their full history across modules.

---

## 7C — Twilio Provisioning & Outbound Messaging

The send side, both channels.

- [ ] `messaging_providers` table seeded for the tenant.
- [ ] Twilio number provisioning UI: search by area code, buy number, configure inbound webhook.
- [ ] `lib/twilio.ts` send SMS.
- [ ] `lib/resend.ts` reused for outbound email replies.
- [ ] "New conversation" action: pick channel + contact + initial message.

**Done when:** Sending an SMS from the admin reaches a real phone; sending an email reaches a real inbox.

---

## 7D — Inbound Webhooks

The receive side.

- [ ] `/api/webhooks/twilio` — verify signature; route to tenant by `To` number; thread by contact.
- [ ] `/api/webhooks/resend` — verify HMAC; route by inbound-parse address; thread by contact.
- [ ] Auto-create conversation if none exists; auto-create contact if sender is unknown.
- [ ] `last_message_at` updated for inbox sorting.

**Done when:** Texting the tenant's Twilio number creates a conversation visible in the admin within seconds.

---

## 7E — Unified Inbox UI

The view that ties it together.

- [ ] Conversation list: All / Email / SMS tabs, sort by `last_message_at`.
- [ ] Conversation detail: chat-style thread, scroll-to-bottom, channel badge per message.
- [ ] Reply box: channel selector (defaults to thread channel), send button.
- [ ] Real-time updates: Supabase Realtime subscription on `messages`.
- [ ] Contact info sidebar with quick links to recent appointments / invoices.

**Done when:** Two browsers (one as the tenant) show new inbound messages within ~1s without refresh.
