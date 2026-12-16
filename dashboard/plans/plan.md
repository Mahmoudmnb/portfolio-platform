# Flutter Dashboard Backend-Update Plan

## Summary

Upgrade the existing Android dashboard and `portfolio_api` package to support every feature described in `plan/`, delivered in phases. Begin with contract/model foundations and the five-page editor, then extend Settings, Projects, Services, Team, Media, and Inquiries.

The dashboard remains compatible with existing records and routes. Jaspr/website implementation, backend changes, deployment, and production data are outside this plan.

## Implementation Changes

### Phase 1 — Contract audit and shared API models

- Compare `docs/openapi.yaml` with all examples and rules in `plan/`; OpenAPI remains authoritative if wording differs.
- Extend response DTOs with nullable scalar fields and empty-list defaults for newly introduced arrays.
- Add `PageStatus`, `ProjectType`, and supported platform enums without changing entry `kind`, which remains `project` or `product`.
- Preserve unknown JSON fields, nullable legacy media sizes, and compatibility with records created before these fields existed.
- Keep response DTOs separate from write payloads.
- Extend write payloads so omitted, explicit `null`, and empty arrays remain distinct.
- Add API methods for:
  - `GET /admin/pages`
  - `GET /admin/pages/{page_key}`
  - `PUT /admin/pages/{page_key}`
  - `PATCH /admin/media/{id}` for alternative text
- Extend existing settings, entry, service, team, media, and inquiry parsing and mutations without inventing `/site` or `/projects` routes.

### Phase 2 — Website Pages area

- Add “Website pages” under More and routes for the fixed `home`, `about`, `services`, `projects`, and `contact` pages.
- Show each page’s saved status and handle missing pages with an Initialize action using the corresponding example from `flutter-api-examples.md`.
- Build typed editors for each page rather than a free-form JSON editor:
  - Required hero/intro section.
  - Page-specific list sections.
  - Section headings.
  - CTA fields.
  - Contact-form labels and subject options.
  - SEO, robots, canonical URL, and Open Graph image.
  - Ordered featured-project selection where supported.
- Support adding, removing, hiding, and ordering section items, enforcing documented item counts and length limits.
- Send complete `content` and `seo` objects on every PUT.
- Preserve optional `og_image_media_id` and `featured_entry_ids` when untouched; send `null` or `[]` only when the user explicitly clears them.
- Warn that saving as draft immediately removes the currently published page from the public API.
- Refetch after saving because updates are last-write-wins and there is no separate published revision.
- Keep internal IDs in editor state only; do not expose them as public-facing content.

### Phase 3 — Site settings

- Extend the existing settings editor with:
  - Phone, location, and availability text.
  - Light/dark logos and favicon using ready-media selectors.
  - Navigation links.
  - Footer content and footer/practice links.
  - Shared CTA.
  - Legal links.
  - Social-link platform and visibility.
- Continue sending all original required settings fields.
- Treat supplied arrays and objects as complete replacements while preserving new fields omitted by older clients.
- Provide explicit Clear controls for nullable objects and media.
- Support visibility, ordering, and “open in new tab” flags.
- Keep SMTP configuration and notification recipients out of the dashboard.

### Phase 4 — Existing content editors

- Extend the entry editor with project type, challenge, solution, outcomes, platforms, store links, and nullable SEO overrides.
- Keep categories, technologies, contributors, gallery, `kind`, status, and existing links unchanged.
- Display effective SEO returned by the API while allowing `null` overrides to restore title/summary fallback.
- Extend Services with features, cover media, CTA, and SEO overrides.
- Map recognized service `icon_key` values to local icons and render a safe fallback for unknown keys.
- Add link visibility to Team editors and exclude hidden links from public previews.
- Preserve full-array replacement semantics for outcomes, platforms, store links, features, and team links.

### Phase 5 — Media and inquiries

- Add media alternative-text editing to media detail using `PATCH /admin/media/{id}`.
- Allow optional alt text during upload.
- Display processed `file_size` and `display_mime_type` separately from original admin `bytes` and `mime_type`.
- Continue upload polling and prohibit selecting failed, processing, or deleting media.
- On deletion conflict, show that the image is referenced by pages, settings, services, or other content and refetch usage information.
- Add `source_page` to inquiry detail when present.
- Preserve inquiry statuses as `new`, `read`, `replied`, and `archived`.
- Do not submit visitor analytics, automatically retry inquiries, or expose SMTP controls.

### Phase 6 — UX hardening and documentation

- Map dotted 422 errors to the correct nested field or list row.
- Handle:
  - 401 by returning to authentication while preserving allowed in-memory drafts.
  - 404 for missing/draft pages and deleted resources.
  - 409 by refetching references without automatic destructive retries.
  - 429 using `Retry-After`.
  - Ambiguous mutation failures through refetch/reconciliation rather than blind resubmission.
- Preserve unsaved-change warnings, accessibility behavior, large-text layouts, and mobile scrolling.
- Never log tokens, contact details, inquiry content, or request bodies.
- Update dashboard development/progress documentation with actual commands, results, limitations, and deployment assumptions.

## Public Interfaces and Data Behavior

- New client types: fixed page key, page status, page content/SEO, project type, project platform, store link, and expanded settings/service/media models.
- New page repository methods use complete-object PUT semantics.
- Entry `kind` remains `project` or `product`; platform names never replace it.
- Public project retrieval continues through `/entries?kind=project`.
- Safe links accept HTTP(S) or approved local paths as defined by the backend contract.
- New scalar fields are nullable where the API allows null; new response arrays default to empty only for client safety.
- Writes retain the three states: omitted means unchanged, `null` means clear, and `[]` means replace with an empty list.
- No backend endpoints, database migrations, or Jaspr source are changed.

## Test Plan

- Shared package tests:
  - Parse old and new fixtures with unknown fields.
  - Verify page models and all five page payload shapes.
  - Verify omitted/null/empty encoding.
  - Verify project/platform enums and unknown-value resilience.
  - Verify expanded settings, services, media, team, and inquiries.
  - Verify error parsing for nested dotted validation paths.
- Dashboard widget tests:
  - List, initialize, edit, publish, and draft each page type.
  - Confirm full page objects are retained across save/refetch.
  - Reorder, hide, clear, and restore list fields and references.
  - Exercise expanded Settings, Entry, Service, Team, Media, and Inquiry forms.
  - Verify long content, missing images, nullable legacy sizes, large text, narrow screens, and unsaved navigation.
  - Verify 401, 404, 409, 422, 429, failed media, and ambiguous network states.
- Integration tests against disposable real MySQL and MariaDB environments:
  - Create a missing page, publish it, fetch it publicly, save it as draft, and confirm public 404.
  - Select ordered featured entries, unpublish one, and confirm public filtering.
  - Replace and clear settings arrays.
  - Save and clear entry/service SEO overrides.
  - Upload media with alt text, patch it, attach it, and verify referenced deletion returns 409.
  - Confirm older records without new metadata still load and save correctly.
- Required checks:
  - `dart analyze`
  - `dart test`
  - `flutter analyze`
  - `flutter test`
  - `flutter build apk --debug`
- Record Android runtime checks separately; do not claim device, staging, deployment, or inbox-delivery success without direct evidence.

## Assumptions

- Delivery is a phased full update, with Website Pages as the first user-facing feature.
- The existing dashboard architecture, authentication, routing shell, theme, and generic editor patterns are retained where they remain maintainable.
- Dedicated typed widgets/controllers will be introduced for complex page forms instead of forcing them into one generic field renderer.
- The current backend source already implements the handoff contract, but the migration and production deployment are separate authorized tasks.
- Sample page JSON is initialization content only and remains draft until reviewed explicitly.
- Dashboard and shared Dart package changes are allowed by the dashboard-specific instructions; `website/` and `backend/` remain untouched.
