# Phase 3 — Site Pages & Content Editor

**Goal:** Edit a page in the CMS, click Publish, see the change live on the client's domain in ~30s.
**Depends on:** Phase 1, Phase 2.

This is the largest phase, split into six sub-phases so each maps to one focused PR.

---

## 3A — Page CRUD & Tree

The data plumbing for pages — no editor yet.

- [ ] `GET/POST/PATCH/DELETE /api/site/pages` (Zod-validated, tenant-scoped).
- [ ] Page tree UI: nested list, drag to reorder (updates `parent_id` + ordering column).
- [ ] Add page / delete page actions.
- [ ] Optimistic UI for tree operations.

**Done when:** I can create, rename, nest, and delete pages from the UI; refresh persists state.

---

## 3B — Page Editor Fields

Per-page metadata: not sections yet.

- [ ] Page editor form: title, slug, parent, meta title, meta description, OG image picker (URL field for now).
- [ ] Slug uniqueness enforced per-tenant in the API.
- [ ] Save → updates row + `updated_at`; no publish yet.

**Done when:** Editing fields and saving persists correctly; slug collisions return a 409.

---

## 3C — Section Editor

The named-sections concept (no rich text — heading/body/image/CTA).

- [ ] Section list per page (read from `pages.sections` JSONB).
- [ ] Section types: `hero`, `text`, `image`, `cta` (each with its own form).
- [ ] Add / remove / reorder sections.
- [ ] Per-section save updates the JSONB array atomically.

**Done when:** Sections render in a preview pane; reorder + save persists; JSONB stays well-formed.

---

## 3D — Media Library & Image Picker

Storage, upload, and reuse.

- [ ] `/admin/media`: grid view of uploads.
- [ ] Drag-and-drop upload to Supabase Storage; metadata row inserted into `media`.
- [ ] Copy public URL, delete (storage + DB).
- [ ] Image picker modal: opens from any image field in the section editor; selects existing or uploads new.

**Done when:** Selecting an image in a section editor sets the field to the storage URL; the asset is reusable.

---

## 3E — Publish Pipeline

The GitHub commit + Vercel deploy flow.

- [ ] `lib/github.ts`: full implementation (fetch existing file, update content, commit via `PUT /repos/.../contents/...`).
- [ ] `lib/render.ts`: render `pages.sections` into the HTML template (string interpolation, no engine).
- [ ] `POST /api/site/publish` endpoint: pulls page + settings, renders, commits.
- [ ] Deploy status indicator: poll Vercel API; show "Deploying…" → "Live" / "Failed".
- [ ] Error handling: revert button if publish fails (don't change DB `published` until commit succeeds).

**Done when:** Edit page → click Publish → file appears in client repo → Vercel redeploys → visiting the public URL shows the change.

---

## 3F — Blog Posts & Site Settings

Two adjacent feature surfaces using the same plumbing.

- [ ] Blog post editor: rich text + raw HTML toggle (Tiptap or similar).
- [ ] `posts` CRUD with publish action that regenerates the blog index page.
- [ ] Site settings page: name, logo, primary color, GA ID, meta description, custom domain config.
- [ ] Settings changes trigger a republish of all pages that include settings (header/footer).

**Done when:** Publishing a blog post commits an HTML file; site settings update propagates to header/footer on next publish.
