# Phase 4 — Email Campaigns (Resend)

**Goal:** Build a list, compose a campaign, send or schedule it.
**Depends on:** Phase 1, Phase 2.

---

## 4A — Subscriber Lists

Just the list management — no sending yet.

- [ ] Subscriber list CRUD (e.g. add a `subscriber_lists` table + `subscriber_list_members` join).
- [ ] Add contacts to lists; bulk import via CSV upload.
- [ ] Deduplicate by `(tenant_id, list_id, email)`.
- [ ] Tag-based dynamic lists (members are recomputed from contact tags).

**Done when:** I can create a list, drop in a contact, see them in the membership view.

---

## 4B — Campaign Builder & Send

The compose-and-send loop.

- [ ] Campaign builder: subject + body using React Email templates.
- [ ] Preview pane (renders the email to HTML).
- [ ] `POST /api/email/send` calls Resend with the rendered HTML for each recipient.
- [ ] Sent status + timestamp recorded on each campaign row.
- [ ] Resend domain verified per tenant (or use platform domain initially).

**Done when:** Sending a campaign delivers email to a real inbox and the campaign row goes to `sent`.

---

## 4C — Scheduling

Defer sends to later.

- [ ] `scheduled_at` column on campaigns; status `scheduled`.
- [ ] Vercel cron (or Supabase scheduled function) every minute scanning for due campaigns.
- [ ] On trigger: same send pipeline as 4B; flips status to `sent`.
- [ ] Cancel-scheduled action.

**Done when:** A campaign scheduled for "in 2 minutes" sends automatically without manual action.
