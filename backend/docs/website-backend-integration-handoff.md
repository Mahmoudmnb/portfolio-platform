# Website-to-backend completion handoff

**Prepared:** 2026-12-06  
**Backend follow-up:** 2026-12-12

**Website:** Brothers-Tech  
**Purpose:** make every public website area manageable through the backend without losing the current static content or design.

For the frontend developer, start with the [frontend developer handoff](frontend-developer-handoff.md). It collects website/dashboard tasks, current API rules and release acceptance checks. This document retains the detailed content-migration and operator procedures.

## Required outcome

The website already calls the public API and keeps its current static content as a fallback. The remaining work is to complete the production setup, enter the full static content into the existing API fields, and close the client-side gaps listed below.

Do not remove the static fallbacks until all five pages have been checked with published API content. Do not run production migrations, seeders, queue retries, or deployment commands without an authorized operator first verifying the target database and taking a backup.

## Current status

The following was reported during the 2026-12-06 integration review. These are historical hosting observations, not a fresh production probe:

- `GET /api/v1/ready` returned `200` with `ready: true`.
- `GET /api/v1/site-settings` returned `404`.
- Media uploaded through the dashboard remained in `processing`, according to the current dashboard session.
- Categories, technologies, services, team members, six projects, and five minimal page drafts were reported as entered through the dashboard. Their final production values still need to be verified.
- Protected admin routes returned `401` without a token, which is correct.

The readiness endpoint only confirms that the application can serve requests. It does not prove that the settings singleton exists or that the queue worker is processing images.

## Backend follow-up and read-only diagnosis

Run the new diagnostic command from `backend/` with the same verified PHP binary and application environment used by cron:

```sh
/VERIFIED/PHP85 artisan app:check-website-integration --no-interaction
```

It prints the CLI PHP version and checks GD JPEG/PNG/WebP support, CLI job timeouts, database queue configuration, reservation timing, local storage permissions, applied application migrations, absolute HTTP(S) media URLs without credentials, the settings singleton, the seeded contact email, stale queued work, and stalled/failed media. The URL check uses the configured adapter without fetching or printing the URL. Exit `0` means all executed checks passed; exit `1` means at least one check failed or could not be completed. Query exceptions produce only a generic failed check, without SQL, credentials, queue payloads or inquiry content. A failed singleton check can also mean the database/schema is inaccessible; confirm connectivity and migrations before seeding.

The command does not create settings, write files, dispatch/consume/retry jobs, or publish pages. It reads configured databases and filesystem metadata. Remote S3 media is explicitly skipped and requires a separate controlled upload. Local permission checks apply only to the invoking CLI user; verify the web user separately. A pass cannot prove cron execution, correct database selection, public media URLs, complete copy, or website rendering. The contact-email check detects the seeded `@example.test` value only; manually review all settings for placeholders.

Local regression coverage includes missing-settings recovery and repeated safe seeding without overwriting edited settings; actual database workers processing JPEG, PNG and WebP inputs into both WebP variants; and exhausted processing retries changing media to `failed`. Tests also cover pending-migration detection, invalid URL configuration, and diagnosis leaving missing settings, migrations, media and queued jobs unchanged. The cron wrapper distinguishes harmless lock contention from operational locking failures. See [progress evidence](../../docs/backend-progress.md) for executed engine versions, full check results and dependency-audit findings. No hosted database or production queue was changed.

## Existing integration that should be kept

The API contract already contains the required public resources. Do not create a second page or settings API.

| Website area | Public API | Current use |
| --- | --- | --- |
| Header and navigation | `GET /api/v1/site-settings` | Site title and navigation, with a static fallback |
| Footer | `GET /api/v1/site-settings` | Description, navigation, practice links, social links, footer links, and copyright |
| Page body | `GET /api/v1/pages/{page_key}` | `home`, `about`, `services`, `projects`, and `contact` |
| Page SEO | Page endpoint plus Site Settings | Title, description, robots, canonical URL, social metadata, OG image, and favicon |
| Project listing | `GET /api/v1/entries?kind=project` | Published projects only |
| Project details | `GET /api/v1/entries/{slug}` | Published project detail |
| Home featured projects | `featured_entry_ids` on the Home page | Returned as `featured_projects` |
| Services | `GET /api/v1/services` | Active services ordered by `sort_order` |
| Team | `GET /api/v1/team-members` | Active members ordered by `sort_order` |
| Contact form | `POST /api/v1/inquiries` | Sends `name`, `email`, `subject`, `message`, `source_page`, and honeypot `website` |
| Analytics | `POST /api/v1/analytics/events` | Page and project views when analytics is enabled |

Relevant contracts and implementation references:

- [OpenAPI contract](../../docs/openapi.yaml)
- [API integration guide](../../docs/api-integration.md)
- [Flutter/backend updates](flutter-backend-updates.md)
- [Website page schema](../app/Support/WebsiteContent.php)
- [Public website API client](../../website/lib/core/api/public_api.dart)
- [Dynamic page renderer](../../website/lib/core/components/backend_page_body.dart)

## Static website content to migrate

Copy the wording from the existing static website into the corresponding page fields. First save each page as `draft`, preview and compare it with the static page, and publish it only after it is complete.

### Home

Static source order:

1. `IntroView` -> `content.hero`
2. `FeatureMetricsBar` -> `content.metrics`
3. `ServicesView` -> `content.service_cards`, or use the reusable Services endpoint where appropriate
4. `SelectedWorkView` -> `featured_entry_ids` and `content.section_headings.featured_projects`
5. `WhyUsView` -> `content.value_propositions`
6. `HowWeWorkView` -> `content.process_steps`
7. `GetInTouchView` -> `content.cta`

The Home schema also accepts `highlights`. Populate it only when it represents a real section in the approved design.

### About

Static source order:

1. `IntroAboutUsView` -> `content.intro`
2. `CorePrinciplesView` -> `content.principles`
3. `OurJourneyView` -> `content.journey_phases`
4. `PhilosophiesView` -> `content.philosophy_items`
5. `TeamMembersView` -> the reusable Team Members endpoint and `content.section_headings.team_members`
6. `SpecializationBarView` -> `content.specializations`
7. `GetInTouchView` -> `content.cta`

The About schema also accepts `highlights`.

### Services

Static source order:

1. `OurServicesView` -> `content.intro`
2. `FeaturesView` -> the reusable Services endpoint and `content.section_headings.services`
3. `HowWeBuildView` -> `content.delivery_steps`
4. `SolutionsView` -> `content.solutions`
5. `GetInTouchView` -> `content.cta`

Use `content.capabilities` and `content.highlights` only for matching sections from the approved static page.

### Projects

Static source order:

1. `IntroProjectsView` -> `content.intro`
2. `PrimaryProjectCard` and `ProjectsView` -> published project Entries
3. `DeliveryView` -> `content.delivery_steps`
4. `GetInTouchView` -> `content.cta`

The Projects schema also accepts `highlights`. Projects themselves must stay in Entries rather than being duplicated inside page JSON.

### Contact

Static source order:

1. Contact heading and description -> `content.intro`
2. `ContactFormView` labels and messages -> `content.form`
3. `WhatNextView` -> `content.cta`, if it is the approved final call to action

The form configuration supports:

- `name_label`
- `email_label`
- `subject_label`
- `message_label`
- `submit_label`
- `sending_label`
- `success_message`
- `error_message`
- `confidentiality_note`
- `subject_options` as a list of strings

The inquiry endpoint must continue to validate and store the submitted message independently of these display labels.

## Page data rules

- Each page must have the correct fixed key: `home`, `about`, `services`, `projects`, or `contact`.
- `hero` is required for Home. `intro` is required for the other pages.
- Page `content` and `seo` are replacement objects on update. Always send the complete saved object so optional sections are not accidentally erased.
- Use `section_headings` for the eyebrow, title, and description shown above list sections.
- Use `sort_order` for ordering and `is_visible` for temporary hiding.
- Attach only media whose status is `ready`.
- Keep a page in `draft` while incomplete. The public endpoint returns only `published` pages.
- A sparse published page replaces the static fallback with sparse content. This is why the current minimal drafts must not be published yet.

## Site Settings content

After the missing singleton is restored, enter and verify:

- Brothers-Tech site title, tagline, introduction, contact email, phone, location, and availability
- navigation links for Home, Services, Projects, About, and Contact
- logo, light logo, dark logo, and favicon after those media items are `ready`
- default SEO title and description
- footer description, copyright, established year, navigation/practice links, and legal links
- LinkedIn, GitHub, portfolio, and any other approved social links
- the shared call to action

Do not enter placeholder addresses or `example.test` values in production.

## Problem 1: media remains in `processing`

An upload is intentionally created with `status: processing`. The queued `ProcessMedia` job then validates the image, strips metadata by re-encoding it, creates display and thumbnail WebP variants, and changes the status to `ready`. Simple images still require this job; file complexity is not the main issue.

On shared hosting, the database queue is processed by a finite cron worker. A wait of one or more minutes can be normal. Remaining in `processing` for more than approximately five minutes usually means the cron worker is missing, failing, using the wrong PHP binary, or cannot process/write the image.

### Backend/operator checks

Start with `app:check-website-integration`; it identifies prerequisites to investigate but does not repair production automatically.

1. Verify the production environment uses `QUEUE_CONNECTION=database`.
2. Verify the selected CLI PHP version and extensions with `php -v`, `php -m`, and `php --ri gd`. GD must support JPEG, PNG, and WebP.
3. Verify `storage/` and the configured public media disk are writable by the web and CLI users.
4. Verify Hostinger cron runs the supplied wrapper every minute using the account's real paths:

   ```sh
   /usr/bin/env PORTFOLIO_PHP=/VERIFIED/PHP85 /bin/sh /home/ACCOUNT/apps/portfolio/backend/scripts/cron-queue.sh
   ```

   Use `env` so hPanel's outer `timeout` receives an executable rather than a shell variable assignment. Keep the five every-minute schedule fields separate from the command.

5. Check cron output, the `jobs` table, and failed jobs. Run `php artisan queue:failed` with the verified production CLI PHP binary.
6. After correcting the cause, upload one controlled JPEG/PNG/WebP and confirm it changes from `processing` to `ready` and has both display and thumbnail URLs.
7. Let transient `processing` jobs use their bounded automatic retries after fixing the cause. Once a media item is terminally `failed`, upload the original image again: terminal failure removes its private input, and retrying the old queue payload does not reset the media state. Do not blindly retry or delete all production jobs. Inspect failed-job details privately; their output can contain internal diagnostics.

See [Hostinger deployment: scheduler and finite queue processing](../../docs/hostinger-deployment.md#scheduler-and-finite-queue-processing) and [the queue wrapper](../scripts/cron-queue.sh).

## Problem 2: Site Settings returns `404`

The settings resource is a singleton with database ID `1`. The public and admin controllers currently use `findOrFail(1)`, so a missing row produces `404`. The dashboard expects this row to exist and therefore cannot create it through a separate POST form.

### Backend/operator fix

1. Confirm the application is connected to the intended production MySQL/MariaDB database.
2. Take a database backup.
3. Confirm migration status with the verified production PHP binary.
4. With explicit production authorization, run the existing safe seeder:

   ```sh
   php artisan db:seed --class=DatabaseSeeder --force
   ```

   The seeder uses `insertOrIgnore` for ID `1`; it does not overwrite an existing settings row.
5. Immediately replace all seeded placeholder values through the authenticated Site Settings editor.
6. Confirm both endpoints return `200`:

   - `GET /api/v1/admin/site-settings`
   - `GET /api/v1/site-settings`

7. Verify the header, footer, metadata, favicon, navigation, and social links on the website.

The source is [DatabaseSeeder.php](../database/seeders/DatabaseSeeder.php). Do not add a second settings row or weaken the singleton constraint.

Local regression tests confirm the missing row returns `404` on both endpoints, seeding restores `200`, and a later seeder run preserves all edited settings and creates no additional owner. GET requests continue to be read-only; production recovery remains an operator step.

## Client-side gaps required for the whole website to be editable

These are not missing backend routes. They are consumer/editor gaps that should be handed to the dashboard or website owner while the backend contract remains unchanged.

| Gap | Required correction |
| --- | --- |
| The dashboard page editor starts with only minimal required fields and cannot conveniently add every optional section | Add controls for every allowed section and `section_headings`, preserving the complete object during saves |
| Contact `subject_options` is a string list, while the generic editor treats list items as objects | Provide a dedicated string-list editor |
| Contact page has a hardcoded intro outside `BackendPageBody` | Render one intro source so a published backend intro does not appear alongside the hardcoded intro |
| Contact form receives backend labels/messages but does not consume `subject_options` | Pass the backend string list into the form UI or remove the unused field from the intended client scope |
| The page renderer accepts `highlighted_text` but does not display it | Render it in the hero/intro design or stop entering it |
| Site Settings exposes logos, shared CTA, phone, location, availability, and legal links, but the current header/footer do not consume all of them | Connect the approved fields in the website or clearly mark them as intentionally unused |
| Page list sections use a generic card renderer | Confirm that generic rendering is acceptable; otherwise map backend data into the existing static section components to preserve the exact design |
| Project route is `/projects/{slug}`, while project-view analytics currently reports `/entries/{slug}` | Agree on the canonical analytics path and keep the API validation and client event path aligned |

Until these client gaps are corrected, the backend can store the full data but parts of it may not be visible or editable in the expected design.

## Recommended completion order

1. Verify the target production database and take a backup.
2. Restore the Site Settings singleton and replace placeholder settings.
3. Repair and verify finite queue processing with one test image.
4. Process and attach project covers, galleries, team photos, service covers, logos, favicon, and page SEO images.
5. Correct the dashboard page editor so all supported page fields can be entered safely.
6. Copy every static page section into its backend draft and compare it with the static website.
7. Correct the website consumer gaps, especially Contact and Site Settings fields.
8. Test contact submission and confirm the inquiry appears in the authenticated inbox with `source_page: /contact`.
9. Publish one completed page, verify it in the public website, then publish the remaining completed pages one at a time.
10. Keep the static fallbacks for API failure resilience unless their removal is separately approved.

## Acceptance checklist

These are production/editor/website acceptance checks. Local backend test results above do not check these boxes on behalf of the hosting or client owner.

- [ ] Public and admin Site Settings return `200` and contain no placeholder values.
- [ ] A new image becomes `ready` within the verified cron interval.
- [ ] Failed media shows `failed` instead of remaining indefinitely in `processing`.
- [ ] All attached media is `ready`, accessible, and includes correct alternative text.
- [ ] Home matches the approved static content and shows selected featured projects.
- [ ] About shows the approved company content and active team members.
- [ ] Services shows the approved page sections and active service records.
- [ ] Projects shows every intended published project and opens each project detail route.
- [ ] Contact shows one intro, the configured form copy/options, and a working inquiry submission.
- [ ] Header, footer, navigation, SEO, social metadata, favicon, and social links use Site Settings/page data.
- [ ] Draft pages are not public; published pages are public.
- [ ] Empty, hidden, and reordered sections behave correctly.
- [ ] API failure still produces the intentional static fallback rather than a broken page.
- [ ] The public website contains no secrets, admin tokens, placeholder contact data, or draft-only content.

## Definition of done

This integration is complete when a non-developer can manage the approved website copy, projects, services, team, media, global settings, and Contact form presentation through the dashboard; the public website renders that published data correctly; inquiries arrive in the backend; and temporary API/queue failures have a clear, tested behavior.
