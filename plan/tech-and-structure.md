# Tech Stack, Roles & Folder Structure

## Tech Stack

| Layer | Technology | Why |
|---|---|---|
| CMS app (admin + API) | Next.js (App Router) | Vercel-native, API routes + React in one repo |
| Database | Supabase | Postgres + RLS multi-tenancy + Auth + Storage |
| Auth | Supabase Auth | JWT, sessions, OAuth — no custom auth code |
| Media storage | Supabase Storage | Per-tenant buckets, CDN-backed |
| Email (transactional + campaigns) | Resend | Modern API, React Email, high deliverability |
| SMS | Twilio | Industry standard, per-tenant number provisioning |
| AI | Anthropic Claude + OpenAI | Claude default, OpenAI fallback |
| Site repos | GitHub (one per client) | Source of truth for each client's HTML |
| Site deployment | Vercel (connected to repos) | Auto-deploys on push, custom domains, CDN |
| Styling | TailwindCSS | Fast UI work |
| Dev environment | Local Node.js + Supabase CLI | No Docker |

No Nginx, no Docker Compose, no disk file storage, no self-hosted server — everything cloud-managed.

## Roles & Access

| Role | Where they sign in | What they see |
|---|---|---|
| `SUPER_ADMIN` | `manage.yourdomain.com` | All tenants, feature flags, billing, global settings |
| `AGENCY_ADMIN` | `manage.yourdomain.com` | Assigned tenants only |
| `CLIENT_USER` | `client1.com/admin` | Their tenant only — no other tenants visible |

## Repos

Two repos:

### Repo 1: `/CMS` (this one) — central Next.js app

```
/CMS
├── /app
│   ├── /admin
│   │   ├── layout.tsx                # auth guard + shell
│   │   ├── page.tsx                  # dashboard (redirects to hub or tenant)
│   │   ├── /hub                      # agency-only views
│   │   │   ├── page.tsx              # all clients
│   │   │   ├── /[tenantId]/page.tsx  # client detail / impersonate
│   │   │   └── settings/page.tsx     # global feature flags
│   │   └── /[...slug]                # tenant admin views (role-gated)
│   │       ├── /site
│   │       ├── /blog
│   │       ├── /email
│   │       ├── /media
│   │       ├── /bookings
│   │       ├── /contacts
│   │       ├── /conversations
│   │       ├── /invoices
│   │       └── /settings
│   ├── /pay/[invoiceId]/page.tsx     # public hosted payment page (dynamic)
│   └── /api
│       ├── /auth/[...supabase]
│       ├── /tenants/route.ts
│       ├── /site/route.ts            # content edits → GitHub commit
│       ├── /blog/route.ts
│       ├── /email/route.ts
│       ├── /media/route.ts
│       ├── /bookings/route.ts
│       ├── /contacts/route.ts
│       ├── /conversations/route.ts
│       ├── /invoices/route.ts
│       ├── /payments/route.ts
│       ├── /ai/agent/route.ts
│       ├── /ai/credits/checkout/route.ts
│       └── /webhooks
│           ├── /twilio/route.ts
│           ├── /resend/route.ts
│           └── /stripe/route.ts
├── /components
│   ├── /admin
│   │   ├── /editor
│   │   ├── /ui
│   │   └── /layout
│   └── /pay
├── /lib
│   ├── supabase.ts
│   ├── github.ts
│   ├── resend.ts
│   ├── twilio.ts
│   ├── stripe.ts
│   ├── square.ts
│   ├── anthropic.ts
│   ├── openai.ts
│   ├── tenant.ts
│   ├── agentTools.ts
│   └── aiCredits.ts
├── middleware.ts                      # tenant resolution + auth
├── /supabase/migrations
├── package.json
├── next.config.ts
└── .env.local.example
```

### Repo 2 (template): `/client-site-template` — starter for each client

```
/client-site-template
├── /public                            # static assets
├── index.html
├── about.html
├── contact.html
├── blog/index.html
├── vercel.json                        # rewrites /admin, /api, /pay → CMS
└── README.md
```

Client `vercel.json`:
```json
{
  "rewrites": [
    { "source": "/admin/:path*", "destination": "https://cms.yourdomain.com/admin/:path*" },
    { "source": "/api/:path*",   "destination": "https://cms.yourdomain.com/api/:path*"   },
    { "source": "/pay/:path*",   "destination": "https://cms.yourdomain.com/pay/:path*"   }
  ]
}
```

## Onboarding A New Client

1. Clone `client-site-template` → push to `your-org/clientname-site` on GitHub.
2. Create a tenant record in the CMS hub (name, domain, slug, github_repo).
3. Create a Supabase Auth user for the client; assign `client_user` role + `tenant_id`.
4. Connect `your-org/clientname-site` to a new Vercel project.
5. Add the client's domain to that Vercel project; client points DNS to Vercel.
6. Done — `clientname.com/admin` is live and tenant-scoped.

## CMS Admin UI Layout

### Agency hub (`manage.yourdomain.com`)
```
Sidebar: [Dashboard] [Clients] [Settings] [Account]
Main:    Client list → click in → impersonate / manage any tenant
```

### Client admin (`client1.com/admin`)
```
Sidebar: [Dashboard] [Site Editor] [Pages] [Blog] [Bookings ▼] [Invoices]
         [Contacts] [Conversations] [Email] [Media] [Settings]
```
