# Site Importer

Pulls existing sites into the CMS so onboarding doesn't start from scratch.

| Source | Method |
|---|---|
| WordPress | WXR XML export parser, or `/wp-json` REST API |
| Wix | Velo API or HTML scraper (Wix block mapping) |
| Squarespace | XML export parser |
| GitHub | Clone repo; detect HTML/template files; map to page sections |

## Output

For every imported source, the importer creates:
- `pages` rows with sections inferred from source structure.
- `posts` rows for blog content.
- `media` rows + Supabase Storage uploads (downloaded from source).
- `site_settings` populated from source metadata where available.

## Wizard Flow

1. Pick source type.
2. Provide credentials / upload export file / paste URL.
3. Importer dry-runs and reports what it found (N pages, M posts, K media).
4. User confirms; importer commits to DB.
5. Optional: trigger an initial publish to push imported HTML to the client repo.
