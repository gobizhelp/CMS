# Architecture

## Context

White-label, multi-tenant CMS. One shared application, many client sites. Each client visits `/admin` on their own domain and sees only their site — feels bespoke, but is a single codebase, single database, single deploy. New features built once propagate to all clients instantly.

This solves the per-client install problem: instead of N separate CMS instances, one deploy reaches everyone.

## Confirmed Decisions

| Decision | Choice |
|---|---|
| Architecture | Single app, multi-tenant |
| Client site output | Static HTML — committed to GitHub, deployed by Vercel |
| Client admin access | Custom domain + Vercel rewrite → central CMS app |
| Agency hub | Separate URL (e.g. `manage.yourdomain.com`) |
| CMS frontend | Next.js (App Router) |
| Database | Supabase (PostgreSQL + RLS + Auth + Storage) |
| Email sender | Resend |
| SMS sender | Twilio |
| AI providers | Anthropic (Claude) + OpenAI (fallback) |
| Site repos | One GitHub repo per client site (under your org) |
| Site deployment | Vercel (auto-deploys on GitHub push) |
| Media storage | Supabase Storage |
| AI features | Deferred — layout/structure first |
| CMS modules | Visual page editor, blog, email campaigns, media library |
| Business modules | Booking/calendar, payments (Stripe + Square), invoicing |
| CRM modules | Contacts, unified conversation inbox (email + SMS) |
| Site importer | Phase 2 — WordPress, Wix, Squarespace, GitHub |

## System Diagram

```
┌──────────────────────────────────────────────────────────────────┐
│                            VERCEL                                │
│                                                                  │
│  manage.yourdomain.com  ─────────────► CMS App (Next.js)         │
│  client1.com/admin      ─────────────► CMS App (rewrite)         │
│  client1.com/api/*      ─────────────► CMS App (rewrite)         │
│  client1.com/pay/*      ─────────────► CMS App (rewrite)         │
│  client1.com/*          ─────────────► Static HTML (client repo) │
│  client2.com/*          ─────────────► Static HTML (client repo) │
└──────────────────────────────────────────────────────────────────┘
         ↕                                        ↕
    Supabase                              GitHub API
    (Postgres + RLS                       (CMS commits HTML
     + Auth + Storage)                     → Vercel auto-deploys)
```

## End-to-End Flow

1. Build a client's HTML site → files live in `your-org/clientname-site` on GitHub.
2. Vercel deploys the repo → `clientname.com` serves pure static HTML, CDN-cached.
3. The repo's `vercel.json` rewrites `/admin/*`, `/api/*`, `/pay/*` to the central CMS app.
4. Client visits `clientname.com/admin` → transparently proxied to the CMS, which reads `X-Forwarded-Host` to identify the tenant.
5. Content edits in the CMS commit updated HTML files via the GitHub API → Vercel redeploys in ~30s.

## Tenant Resolution

1. Vercel rewrite forwards `X-Forwarded-Host: client1.com` to the CMS.
2. Next.js middleware reads it → looks up the matching tenant in Supabase.
3. All Supabase queries are scoped by `tenant_id` via RLS policies.
4. Super admins (the agency hub) bypass RLS using the Supabase service role key.

## Site Edit & Publish Flow

The site editor is intentionally simple — agency-operated, not end-client-built. Focus is fast text/image/SEO/URL changes.

Per-page editable surface: title, slug, parent (nesting), meta title/desc, OG image, and named sections (heading, body, image, CTA).

On publish:
1. CMS API updates the `pages` row in Supabase.
2. API renders sections JSON into the existing HTML template (string replace / template literal — no engine).
3. GitHub API commits the updated `.html` file to the client repo.
4. Vercel auto-deploys (~20–30s).
5. UI shows "Published — deploying…" → "Live" once Vercel reports success.

No server is involved on visitor page loads; Vercel's CDN serves static HTML globally.
