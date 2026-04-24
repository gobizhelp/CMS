# Phase 8 — Site Importer

**Goal:** Onboard an existing site (WordPress / GitHub / Squarespace / Wix) into the CMS without manual rebuilding.
**Depends on:** Phase 3 (the page/post/media data model has to exist).
**Module spec:** `plan/modules/importer.md`.

---

## 8A — Import Wizard UI

Source-agnostic shell.

- [ ] Wizard with steps: pick source → provide credentials/file → dry-run preview → confirm.
- [ ] Source picker UI (radio buttons + per-source descriptions).
- [ ] Per-source credential / file input forms (rendered conditionally).
- [ ] Dry-run preview: shows N pages / M posts / K media that would be created.
- [ ] Confirm action that calls the source-specific importer.

**Done when:** Wizard can be navigated end to end against a stub importer that returns canned counts.

---

## 8B — WordPress Importer

The most common source, ship first.

- [ ] WXR XML upload + parser (use `xml2js` or `fast-xml-parser`).
- [ ] Map WP pages → `pages` rows with sections inferred from blocks/HTML.
- [ ] Map WP posts → `posts` rows.
- [ ] Download attachments → upload to Supabase Storage → write `media` rows.
- [ ] Import settings (site name, description) → `site_settings`.
- [ ] Optional `/wp-json` REST mode for live sites.

**Done when:** Importing a sample WXR creates the right number of pages/posts/media; spot-checking a few looks accurate.

---

## 8C — GitHub Importer

For sites already in a repo.

- [ ] Repo picker (uses GitHub App auth).
- [ ] Walk repo, find `.html` files, treat each as a page.
- [ ] Heuristic section extraction: headings → section breaks; images stay inline.
- [ ] Pull static assets into Supabase Storage.

**Done when:** Pointing it at a small static-site repo produces a recognizable page tree.

---

## 8D — Squarespace + Wix

Lower-priority, parser-based.

- [ ] Squarespace XML export parser.
- [ ] Wix HTML scraper (or Velo API path) — best-effort with explicit "manual review needed" flags.
- [ ] Output the same DB shape as 8B/8C.

**Done when:** Both produce non-empty page/post imports from sample exports; obvious failures are flagged in the dry-run preview.
