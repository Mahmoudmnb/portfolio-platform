# Frontend developer handoff — Brothers-Tech

Date: 2026-12-09

## Readiness and scope

The backend source is ready for frontend implementation. The latest follow-up adds operator diagnostics and verification; it does not change the HTTP API. The page and extended content APIs described below already exist in backend source.

These changes are currently in the repository working tree. A commit, staging deployment and production release are separate steps. Production settings recovery, cron execution, media URLs and website rendering have not been verified by this follow-up. Confirm the deployed backend version and staging URL with the backend owner before end-to-end acceptance.

The goal is to make the existing website content editable through the dashboard while preserving the approved static design. Keep the existing static fallbacks until all five pages have been checked with complete published API content. Do not publish the existing minimal drafts just to enable dynamic rendering.

Website work belongs in `website/`. Dashboard work belongs in `dashboard/`, with shared models in `packages/portfolio_api/` when needed. Read each area's `AGENTS.md` before implementation. This handoff requests no new backend routes.

## API connection and resource map

Use a configurable API base URL ending in `/api/v1`. The configured hosting target is `https://api.mahmoudbannan.com/api/v1`; this is not confirmation that the current source release is deployed there. Use the backend owner's confirmed local/staging base URL during development.

Send `Accept: application/json`. JSON writes also need `Content-Type: application/json`; media uploads use multipart. Only `/admin/*` calls use the owner's bearer token. Keep that token in the administration client and out of public website bundles, public SSR output and logs.

All paths in this table follow the API base URL:

| Purpose | Endpoint | Response / behavior |
| --- | --- | --- |
| Header, footer, contact details, default SEO | `GET /site-settings` | `{data: {...}}`; immediately public settings |
| Published page body and SEO | `GET /pages/{page_key}` | `{data: {...}}`; missing/draft returns `404` |
| Project list | `GET /entries?kind=project` | Paginated published entries |
| Project detail | `GET /entries/{slug}` | Published detail; missing/unpublished returns `404` |
| Reusable services | `GET /services` | Paginated active services |
| Reusable team profiles | `GET /team-members` | Paginated active members |
| Contact submission | `POST /inquiries` | Generic `201` acknowledgment; no inquiry ID or submitted content |
| Optional visitor analytics | `POST /analytics/events` | `202` after validation |
| Saved page list | `GET /admin/pages` | `{data: [...]}`; not paginated |
| Load/save a fixed page | `GET`, `PUT /admin/pages/{page_key}` | Owner only; PUT returns `200` for create/update |
| Load/save global settings | `GET`, `PUT /admin/site-settings` | Owner only; a missing singleton needs operator recovery |
| Upload/poll/edit media | `POST /admin/media`, `GET /admin/media/{id}`, `PATCH /admin/media/{id}` | Upload state, ready URLs, alt-text editing |

Public collection endpoints use `data`, `links` and pagination `meta`. Fetch all required pages or provide pagination; do not assume the first page contains every project, service or team member. Public API paths remain `/entries` and `/site-settings`. The website route `/projects/{slug}` can remain unchanged.

## Website implementation tasks

1. **Preserve each page's section order and visual design.** Map backend sections into the existing section components. Do not depend on JSON object-key order to decide layout. Review the current generic card rendering against the static design, and use the configured section headings for featured projects, team and services as well as other lists.
2. **Fix Contact's duplicate intro.** The current Contact page renders a hardcoded intro outside `BackendPageBody`. Render exactly one intro from the published page, or the static intro when the page cannot be loaded.
3. **Use every Contact form display field.** Pass `content.form.subject_options` into the subject UI as a string list. Keep the existing fallback choices when the field is absent; distinguish an explicitly empty list from a missing field. Consume the configured labels, sending text, success/error messages and confidentiality note.
4. **Render `highlighted_text`.** The current hero/intro renderer accepts this field but does not display its emphasis. Integrate it into the approved heading design while keeping a readable title when it is absent.
5. **Connect global settings.** Render the approved navigation, footer, social links, logo variants, favicon, shared CTA, phone, location, availability and legal links. Explicitly document any intentionally unused field. Handle nullable images/text and old records without new fields.
6. **Keep reusable data separate.** Resolve Home's selected projects from `page.featured_projects`; use `/team-members` and `/services` for reusable records. Project detail must fetch `/entries/{slug}` because list responses omit full description, gallery, contributors, challenge, solution and outcomes.
7. **Render SEO in initial HTML.** Load page SEO and Site Settings during Jaspr SSR. Apply title, description, robots, canonical URL, Open Graph/Twitter fields, ready OG image and favicon with appropriate fallbacks. Never expose admin credentials through SSR.
8. **Handle API and empty states deliberately.** Missing/draft pages and API failures retain the intentional static fallback. A successful sparse published page is still a successful response and can produce sparse content; fix incomplete content before publishing. Respect intentionally empty/hidden lists rather than restoring content an editor removed.

Relevant starting files:

- `website/lib/core/components/backend_page_body.dart`
- `website/lib/core/components/app_header.dart`
- `website/lib/core/components/app_footer.dart`
- `website/lib/core/components/page_metadata.dart`
- `website/lib/pages/contact/contact_page.dart`
- `website/lib/pages/contact/views/contact_form_view.dart`
- `website/lib/core/api/public_api.dart`

### Page field map

Fixed page keys are `home`, `about`, `services`, `projects`, `contact`. The website Home route `/` uses page key `home`.

| Page | Required lead | Optional content sections | Related resources |
| --- | --- | --- | --- |
| Home | `hero` | `metrics`, `service_cards`, `value_propositions`, `process_steps`, `highlights`, `cta` | Ordered `featured_projects`; reusable services where appropriate |
| About | `intro` | `principles`, `journey_phases`, `philosophy_items`, `specializations`, `highlights`, `cta` | Active team |
| Services | `intro` | `delivery_steps`, `solutions`, `capabilities`, `highlights`, `cta` | Active services |
| Projects | `intro` | `delivery_steps`, `highlights`, `cta` | Published entries; keep project records out of page JSON |
| Contact | `intro` | `form`, `cta` | Inquiry submission |

All pages also accept `content.section_headings`. It maps supported list names, `featured_projects`, `team_members` or `services` to heading objects with `title` and optional `eyebrow`/`description`. Follow the existing static section order in the [full migration handoff](website-backend-integration-handoff.md#static-website-content-to-migrate).

Hero/intro objects have a required `title`, optional `eyebrow`, `highlighted_text`, `description`, and nullable primary/secondary CTA objects containing `label` and `url`. List items have a required `title` and optional description, icon, label/value/period, URL, `sort_order` and `is_visible`. A page CTA uses `title`, `button_label`, `button_url`, and optional eyebrow/description. Use supported fields only; unknown fields return `422`.

## Dashboard implementation tasks

If the same developer owns the administration UI, complete these changes before content migration:

- Provide controls for every allowed page section, `section_headings`, SEO, ready OG media and ordered featured-entry selection. The existing minimal required-fields editor is insufficient for complete pages.
- Add a dedicated string-list editor for Contact `subject_options` rather than treating each option as an object. Also use string-list controls for service features, project outcomes and other string arrays defined in the contract.
- Preserve the complete page `content` and `seo` objects when saving. PUT replaces both objects; sending only the edited section deletes omitted sections. Refetch the saved page after success.
- Preview with the authenticated admin page response. There is one saved version: saving a published page as `draft` immediately hides it publicly. There is no separate unpublished revision alongside a live version.
- Preserve optional media/featured references when omitted. Use `og_image_media_id: null` to clear the image and `featured_entry_ids: []` to clear selection. Featured IDs are ordered references, separate from an entry's global `featured` flag.
- Extend Site Settings for navigation, footer, shared CTA, contact text, legal links and logo variants while retaining all existing required fields. Settings changes become public immediately. Supplied settings arrays/objects replace their whole value; omitted new optional fields preserve existing values.
- Keep `kind` as `project` or `product`. Use `project_type` for `mobile_app`, `web_app`, `desktop_app` or `platform`; use `platforms` for Android/iOS/web/desktop targets. Keep entry detail fields, store links, SEO, categories, technologies, contributors and gallery editing.
- Support service features/cover/CTA/SEO, team-link visibility and media alt text. See the [editor field guide](flutter-backend-updates.md#extended-existing-editors) for exact fields and limits.

`content.form` supports `name_label`, `email_label`, `subject_label`, `message_label`, `submit_label`, `sending_label`, `success_message`, `error_message`, `confidentiality_note`, and `subject_options`. Options accept up to 20 nonempty strings, each at most 180 characters. The inquiry endpoint still validates submissions independently and accepts any subject within its own limit.

## Media and operational failure handling

Upload creates `processing` media under normal database-queue operation. Poll `GET /admin/media/{id}` with bounded backoff and show the current state. Shared-hosting cron can add one or more minutes of delay. A client polling timeout does not mean terminal processing failure; allow a later refresh without duplicating the upload.

Only `ready` media may be attached. Use the returned absolute display `url` and `thumbnail_url`; do not construct storage paths. Display and thumbnail files are WebP. Thumbnails fit within 480 × 480 without upscaling. Render meaningful `alt` text and handle missing images.

For `failed` media, tell the user to upload the image again after the operator fixes the cause. Terminal failure removes the private input, and retrying an old job does not reset that media row. Referenced deletion returns `409`; processing, failed and deleting media cannot be attached. Alt-text updates use `PATCH /admin/media/{id}` with `{ "alt_text": "Description" }`; null clears it.

A `404` from Site Settings can indicate a missing singleton. The dashboard cannot repair it through a create form. Show a useful setup message and escalate to the backend operator. The operator has the read-only CLI command `php artisan app:check-website-integration --no-interaction` and the existing safe-seeding runbook. Do not invoke Artisan, seeding or queue controls through the browser.

## Contact, analytics and shared response handling

Contact submits `name`, `email`, `subject`, `message`, `source_page: "/contact"`, and an empty honeypot `website`. Limits are 120/254/180/10,000 characters for name/email/subject/message. Disable duplicate submission while sending. Show validation errors without losing the form, and do not automatically resubmit after an ambiguous timeout; requests have no deduplication key. Successful persistence does not depend on SMTP, and no public inquiry-read endpoint exists.

Analytics stays optional. The current backend accepts project-detail event paths as `/entries/{slug}`. Keep that existing event path even though the visible website route is `/projects/{slug}`; changing it to `/projects/{slug}` currently returns `422`. Send `entry_id` only for `entry_view`, using a currently published entry. Do not add a page-view request with the unsupported detail path. Any analytics path-contract change requires backend coordination. Avoid duplicate SSR/browser events and never send visitor identity or arbitrary metadata. The dashboard sends no public visitor analytics.

Handle response states consistently:

| Result | Client action |
| --- | --- |
| `401` on admin calls | Reauthenticate; token lifetime is seven days by default |
| `404` | Distinguish missing page/settings/detail and apply the relevant fallback or setup message |
| `409` | Show the reference/state conflict and refetch affected records |
| `422` | Map dotted field errors to the form |
| `429` | Honor `Retry-After` |
| Network, malformed response or `5xx` | Preserve usable content/input and offer an intentional retry |

Retain request IDs for support without logging tokens, request bodies or inquiry details. Render plain text or sanitized Markdown with raw HTML disabled. Parse unknown response fields compatibly and distinguish omitted fields, null values and empty lists. API responses use `Cache-Control: no-store, private`; keep API responses out of persistent/CDN caches.

## Acceptance before release

- [ ] Confirm the target backend release, API origin, CORS and reachable media URLs with the backend owner.
- [ ] Public/admin Site Settings return `200` with approved values, and a controlled image becomes `ready` through the actual hosting worker.
- [ ] All five complete pages match the approved copy, section order and responsive design with published backend content.
- [ ] Draft/missing pages remain absent publicly; expected API-failure fallbacks still work.
- [ ] Contact has one intro, configured labels/options and a working submission confirmed in the private inbox with `/contact` as its source.
- [ ] Header/footer, logos, favicon, navigation, social/legal links, CTA and page metadata use the intended backend fields.
- [ ] Featured project order, pagination, project detail, services and team visibility work correctly.
- [ ] Empty, hidden and reordered sections, old nullable fields, long text and missing images behave intentionally.
- [ ] Dashboard saves retain unedited sections; string lists, clearing values, draft/publish transitions and ready-media selection work.
- [ ] Media processing delays, terminal failure, `401`, `409`, `422`, `429` and API outages have usable UI states.
- [ ] Initial SSR HTML contains correct metadata, and public output contains no admin credentials, draft content or placeholder contact data.
- [ ] Run the relevant frontend analyzer, tests and build, and report any remaining backend/hosting dependency separately.

Copy the approved static wording into drafts, compare each page, and publish completed pages one at a time. Production operations require the backend owner's normal authorization and backup procedure. Keep static fallbacks for resilience unless their removal is separately approved.

## Backend verification supplied with this handoff

After the approved security updates, real MySQL 8.4.13 and MariaDB 11.8.6 each passed 62 tests with 620 assertions. Two legacy PostgreSQL-transfer tests were skipped because their source database was not provisioned. The new tests cover singleton recovery without overwriting edits and actual database-queue media success/exhausted failure.

Formatting, static analysis, platform checks and the security audit passed. OpenAPI validation matched 63 operations and 32 actual response fixtures. These are local backend results; staging, exact Hostinger behavior and frontend acceptance remain to be verified.

## Contract and supporting files

- [OpenAPI contract](../../docs/openapi.yaml) — authoritative request/response fields and limits.
- [API integration guide](../../docs/api-integration.md) — authentication, pagination, uploads, inquiries, analytics and error examples.
- [Page/editor field guide](flutter-backend-updates.md) — complete page and extended resource field definitions; its November version note is historical.
- [Tested request examples](flutter-api-examples.md) — valid draft payloads; sample copy requires editorial review.
- [Dashboard implementation checklist](flutter-implementation-checklist.md).
- [Full website/operator handoff](website-backend-integration-handoff.md).
- [Latest backend verification and dependency versions](../../docs/backend-progress.md#website-handoff-backend-follow-up--2026-12-09).
