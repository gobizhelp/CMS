# Phase 2 — CMS Admin Shell

**Goal:** Empty but navigable admin UI for both the agency hub and the tenant admin. No business logic yet — just layout, routing, and role gates.
**Depends on:** Phase 1.

---

## 2A — Agency Hub Layout

The view at `manage.yourdomain.com`.

- [ ] Hub layout with sidebar (`Dashboard`, `Clients`, `Settings`, `Account`).
- [ ] `/hub` page: list of all tenants (read via service role, RLS bypassed for super_admin).
- [ ] `/hub/[tenantId]` page: tenant detail; "Impersonate" button that scopes the session to that tenant.
- [ ] `/hub/settings` page (placeholder for global feature flags).
- [ ] Route guard: any `/hub/*` route requires `super_admin` or `agency_admin`.

**Done when:** super_admin sees all tenants; agency_admin sees only assigned tenants; client_user is redirected away.

---

## 2B — Tenant Admin Layout

The view at `client1.com/admin`.

- [ ] Admin layout: sidebar with all module entries; topbar showing tenant name + logo.
- [ ] Layout reads tenant info from middleware-attached request context.
- [ ] Route guard on `/admin/*`: requires authenticated user whose `tenant_id` matches the resolved tenant (or super_admin via impersonation).
- [ ] "Account" menu in topbar (sign out, profile).

**Done when:** logged-in client user lands on the correct admin shell for their tenant; cross-tenant access returns 403.

---

## 2C — Module Page Stubs

Empty pages so navigation works end-to-end before any feature is built.

- [ ] Stub pages: `/admin/site`, `/admin/blog`, `/admin/email`, `/admin/media`, `/admin/bookings`, `/admin/contacts`, `/admin/conversations`, `/admin/invoices`, `/admin/settings`.
- [ ] Each stub renders a heading + "Coming in Phase N" placeholder so the sidebar links are click-through.
- [ ] Sidebar highlights the active route.

**Done when:** clicking every sidebar entry navigates without error; layout stays consistent.
