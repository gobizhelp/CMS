# Multi-Tenant CMS — Implementation Plan

A single-codebase, white-label CMS that powers many client sites. Each client uses `/admin` on their own domain via Vercel rewrites; the agency manages everything from a separate hub. Static HTML per client (committed to GitHub, deployed by Vercel) with the CMS app proxied in for the admin and dynamic API surfaces.

The plan is split across many small files so no single file becomes the source of cognitive load. Start here, drill down as needed.

## Documents

### Foundations
- [plan/architecture.md](plan/architecture.md) — context, confirmed decisions, system architecture
- [plan/tech-and-structure.md](plan/tech-and-structure.md) — tech stack, roles & access, folder layout, onboarding checklist
- [plan/database-schema.md](plan/database-schema.md) — core tables + RLS policies

### Module Specs
- [plan/modules/booking.md](plan/modules/booking.md)
- [plan/modules/payments-invoicing.md](plan/modules/payments-invoicing.md)
- [plan/modules/crm-conversations.md](plan/modules/crm-conversations.md)
- [plan/modules/importer.md](plan/modules/importer.md)
- [plan/modules/ai-agent.md](plan/modules/ai-agent.md)
- [plan/modules/ai-billing.md](plan/modules/ai-billing.md)

### Implementation Phases (each split into sub-phases)
| # | Phase | Sub-phases | Doc |
|---|---|---|---|
| 1 | Foundation & DX setup | 1A–1D | [phases/phase-01-foundation.md](plan/phases/phase-01-foundation.md) |
| 2 | CMS admin shell | 2A–2C | [phases/phase-02-admin-shell.md](plan/phases/phase-02-admin-shell.md) |
| 3 | Site pages & content editor | 3A–3F | [phases/phase-03-site-editor.md](plan/phases/phase-03-site-editor.md) |
| 4 | Email campaigns | 4A–4C | [phases/phase-04-email-campaigns.md](plan/phases/phase-04-email-campaigns.md) |
| 5 | Booking & calendar | 5A–5E | [phases/phase-05-booking-calendar.md](plan/phases/phase-05-booking-calendar.md) |
| 6 | Payments & invoicing | 6A–6F | [phases/phase-06-payments-invoicing.md](plan/phases/phase-06-payments-invoicing.md) |
| 7 | Contacts & conversations | 7A–7E | [phases/phase-07-contacts-conversations.md](plan/phases/phase-07-contacts-conversations.md) |
| 8 | Site importer | 8A–8D | [phases/phase-08-site-importer.md](plan/phases/phase-08-site-importer.md) |
| 9 | AI agent (command bar) | 9A–9F | [phases/phase-09-ai-agent.md](plan/phases/phase-09-ai-agent.md) |
| 10 | AI usage billing | 10A–10F | [phases/phase-10-ai-billing.md](plan/phases/phase-10-ai-billing.md) |

### Operations
- [plan/testing-and-conventions.md](plan/testing-and-conventions.md) — environments, test layout, branch flow, changelog, conventional commits, CLAUDE.md
- [plan/security-and-verification.md](plan/security-and-verification.md) — security guardrails + end-to-end verification checklist

## How To Use This Plan

1. Each phase doc is one work-package. Pick a phase, read it, run its sub-phase checklists in order.
2. Don't start a phase until its `Depends on` items are done. Sub-phases inside a phase can usually overlap.
3. The module specs are reference material — open them when you reach the sub-phase that builds them.
4. Foundation docs (`architecture.md`, `tech-and-structure.md`, `database-schema.md`) are read once at the start, then referenced.
5. Update `CHANGELOG.md` (created in 1A) at the end of every phase or sub-phase that ships user-visible behavior.
