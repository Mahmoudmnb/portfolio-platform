# Integration issues blocking the mobile dashboard and website

Date: 2026-12-11

## Summary

The repository does not contain Git merge-conflict markers, and the changed files pass the Git whitespace check. The current problems are integration, deployment, and incomplete client implementation problems—not source-control conflicts.

Please fix the issues in this document in priority order:

1. The backend/server operator must repair media processing and restore the required Site Settings singleton.
2. The dashboard developer must stop sending a read-only SEO field back to the backend.
3. The website developer must complete the remaining backend-content integration.
4. The team must run an end-to-end staging acceptance test against the confirmed deployed backend.

Do not run destructive migrations, delete queue jobs, retry all failed jobs, seed production, or modify production data until the target environment is confirmed, a backup is available, and production authorization has been given.

## Priority 1: Backend/server problems

### Local backend follow-up — 2026-12-12

The finite queue wrapper now distinguishes normal lock contention from a locking error, which previously could silently exit successfully without starting a worker. The read-only integration diagnostic also checks for unapplied application migrations and invalid media URL configuration, without applying migrations or fetching URLs. These source changes require an authorized deployment before they affect hosting; neither production root cause has been confirmed. See [backend progress](backend-progress.md) for executed verification and the approved dependency security follow-up. Dashboard and website changes below remain separate client tasks.

### Issue 1: Images remain in `processing`

#### What we observed

- The mobile dashboard successfully uploads an image.
- The image remains in the `processing` state after more than one hour.
- The image never changes to `ready`, so it cannot be selected for projects, pages, services, team members, logos, favicon, or SEO.

This is most likely a backend queue, cron, PHP GD, storage-permission, or deployment configuration problem. One hour is not a normal processing time.

#### Expected behavior

After upload, the backend queue should process the original image, create the display and thumbnail WebP files, and change the media record from `processing` to `ready`. On shared hosting this may take one or more minutes, but it should not remain in `processing` indefinitely.

#### Please check and fix

1. Confirm the application is connected to the intended production MySQL/MariaDB database.
2. Confirm production uses `QUEUE_CONNECTION=database`.
3. Confirm the finite queue cron runs every minute and uses the correct deployed backend directory and CLI PHP binary.
4. Confirm the CLI PHP version matches the supported deployment version.
5. Confirm PHP GD is installed and supports JPEG, PNG, and WebP.
6. Confirm the backend storage and configured media disk are writable by both the web and CLI users.
7. Check the cron output, `jobs` table, `failed_jobs` table, and Laravel logs for the affected media job.
8. Use the repository's existing queue wrapper and Hostinger deployment runbook. Do not add a queue endpoint to the public API or dashboard.
9. After fixing the cause, upload a new controlled JPEG, PNG, or WebP. Do not reuse a media row that already reached terminal failure.

#### Acceptance check

- A new test image changes from `processing` to `ready` within the actual cron interval.
- The API returns absolute `url` and `thumbnail_url` values.
- Both URLs are publicly reachable and return valid WebP images.
- The dashboard can select the ready image.
- A deliberately invalid image reaches `failed` instead of remaining indefinitely in `processing`.

### Issue 2: Site Settings returns `404 Not Found`

#### What we observed

- The mobile dashboard opens Site Settings and receives `404 Not Found`.
- The dashboard has no supported endpoint for creating the missing singleton.
- The public website cannot reliably load navigation, footer, logos, contact information, favicon, or default SEO while settings are missing.

This indicates that the required Site Settings singleton is probably missing from the deployed database, or the deployed application is connected to the wrong database/version.

#### Expected behavior

Both endpoints should return `200` with the single Site Settings record:

- `GET /api/v1/admin/site-settings` with the owner token
- `GET /api/v1/site-settings` publicly

#### Please check and fix

1. Confirm the deployed application is using the intended production database.
2. Take a production database backup.
3. Confirm all required migrations are applied using the verified production PHP binary.
4. Run the existing read-only diagnostic command first:

   ```sh
   php artisan app:check-website-integration --no-interaction
   ```

5. If the diagnostic confirms that the Site Settings singleton is missing, follow the repository's safe singleton-recovery/seeding runbook with explicit production authorization.
6. The recovery must create only the required singleton and must not overwrite an existing edited settings record.
7. Do not create a second settings row and do not weaken the singleton constraint.
8. After recovery, replace any seeded placeholder values through the authenticated mobile dashboard.

#### Acceptance check

- Admin and public Site Settings endpoints both return `200`.
- Existing edited values are not overwritten.
- The dashboard can load and save the complete settings form.
- The website receives approved navigation, footer, contact information, social/legal links, logos, favicon, shared CTA, and default SEO.
- No placeholder domains, emails, addresses, passwords, tokens, or secrets are exposed.

## Priority 2: Mobile dashboard payload problem

### Issue 3: Saving an existing page can return `422`

Local follow-up, 2026-12-12: the user authorized the targeted dashboard change. The editor now copies writable SEO state while excluding response-only `og_image`. Widget regressions cover resolved/null OG images, preservation of SEO/content/media/featured references, and save/refetch behavior. See [dashboard progress](dashboard-progress.md) for executed checks and the local SDK/dependency-resolution limitation. The installed dashboard must be updated and verified against the deployed API before this issue is considered resolved there.

The backend page response contains the read-only field `seo.og_image`. The dashboard currently keeps the complete response SEO object and sends it back in the page update request. The backend page write validation accepts only the documented writable SEO keys, so it can reject `og_image` with a `422 Unprocessable Entity` response.

Relevant implementation areas:

- Dashboard loading and saving: `dashboard/lib/features/pages.dart`
- Backend response field: `backend/app/Http/Resources/PageResource.php`
- Backend write validation: `backend/app/Http/Requests/PageRequest.php`

### Required dashboard fix

1. Remove `seo.og_image` from the page write payload.
2. Keep the resolved OG image separately if it is needed for display or preview.
3. Preserve every supported writable SEO field and the distinction between omitted, `null`, and empty values.
4. Add a regression test that loads an existing page with an OG image and saves it successfully.
5. Confirm the real deployed API accepts the save and then refetch the saved page.

This is a dashboard/shared-API client fix. It does not require weakening backend validation.

## Priority 3: Jaspr website integration gaps

### Issue 4: Contact page can show duplicate introductory content

The Contact page contains a hardcoded introduction and also renders the backend page lead through `BackendPageBody`. This can display two headings or introductions.

Required fix: render exactly one API-controlled introduction. Use the static introduction only as a fallback when the backend content is unavailable.

Relevant file: `website/lib/pages/contact/contact_page.dart`.

### Issue 5: Contact `subject_options` are not used

The backend supports a list of contact subject options, but `BackendPageBody` currently passes labels and messages to the contact form without passing the subject options. The form has no complete subject-options input.

Required fix:

- Pass `subject_options` into the contact form.
- Preserve the difference between a missing list and an explicitly empty list.
- Use approved fallback choices only when the field is missing, not when the administrator intentionally cleared it.

### Issue 6: `highlighted_text` is not rendered

The page content supports highlighted text, but the website lead heading currently renders only the normal title.

Required fix: render the highlighted portion using the website's existing gradient/emphasis design without duplicating text.

### Issue 7: Page-section order is unreliable

The generic backend page renderer loops through `content.entries`. JSON object order should not be used as the website's content-layout contract.

Required fix: define an explicit supported section order for Home, About, Services, Projects, and Contact, then map those sections to the existing designed components. Respect item-level ordering fields where the API supplies them.

### Issue 8: Site Settings rendering is incomplete

The website currently uses only part of Site Settings. Complete the integration for:

- Navigation and footer content
- Header and footer logos, including fallback behavior
- Favicon
- Phone, email, location, and availability text
- Social and legal links
- Shared CTA content
- Default SEO values

Unknown social/team icon keys must use a safe fallback icon instead of breaking rendering.

### Issue 9: Header navigation metadata is incorrect

The header's dynamically rendered navigation anchors use the same `data-path` value for multiple items. Each item should use its real route/path so active navigation and client behavior remain correct.

Relevant file: `website/lib/components/app_header.dart`.

### Issue 10: Initial SEO/SSR integration must be completed

Confirm that the first server-rendered response contains the correct page or default:

- Title and description
- Robots directive
- Canonical URL
- Open Graph fields and image
- Twitter metadata
- Favicon

Do not rely only on a later client-side update for search-engine metadata.

## API contract review

The expected OpenAPI routes are present and consistent with the clients:

- `/api/v1/site-settings`
- `/api/v1/admin/site-settings`
- `/api/v1/pages/{page_key}`
- `/api/v1/admin/pages`
- `/api/v1/admin/pages/{page_key}`
- `/api/v1/admin/media`

The current problems do not appear to require new public backend routes. Client code should follow the existing contract, and the deployed backend version must match that contract.

## Verification completed on 2026-12-11

- Shared API: `dart analyze` passed.
- Shared API: `dart test` passed with 35 tests.
- Mobile dashboard: `flutter analyze` passed.
- Mobile dashboard: `flutter test` passed with 39 tests.
- Jaspr website: `dart test` passed with 3 tests.
- Jaspr production build passed using `https://api.mahmoudbannan.com/api/v1` as the API target.
- `git diff --check` passed, and no merge-conflict markers were found.

The website analyzer still reports 21 non-fatal style/info findings, mainly one `prefer_html_components` finding in the footer and repeated `unnecessary_const` findings in application constants. These are cleanup items, not build failures.

The production build also reports 32 packages with newer versions incompatible with the current constraints. Do not perform a broad dependency upgrade as part of these fixes; review upgrades separately and test them carefully.

The full backend checks were not rerun in this checkout because `backend/vendor/bin/phpstan` and the Python `openapi_spec_validator` module were unavailable locally. This is a local tooling/dependency limitation, not proof that the backend source failed. Historical backend verification is documented as passing, but the currently deployed backend must still be confirmed and tested.

## Current working-tree and deployment status

The reviewed dashboard/shared-API changes and handoff files are currently uncommitted and therefore should not be assumed to be deployed. The working tree includes changes or new files in:

- `dashboard/lib/app/app.dart`
- `dashboard/lib/features/pages.dart`
- `dashboard/test/pages_test.dart`
- `dashboard/plans/backend-server-blockers.md`
- `dashboard/plans/frontend-developer-handoff.md`
- `docs/dashboard-progress.md`
- `packages/portfolio_api/lib/src/payload.dart`
- `packages/portfolio_api/test/content_updates_test.dart`

An existing application-title change from `Bannan Studio` to `Brothers-Tech Studio` was already present and was preserved. Confirm that this naming change is intentional before release.

## Information requested from the backend/server operator

Please report:

- The deployed backend commit/version.
- The confirmed API base URL.
- The database engine and database name, without credentials.
- The queue connection and cron schedule.
- The CLI PHP version and GD JPEG/PNG/WebP support.
- The diagnostic command result, with secrets removed.
- The root cause of the media queue failure.
- The root cause of the missing Site Settings singleton.
- Evidence that one newly uploaded image reached `ready`.
- Evidence that both Site Settings endpoints now return `200`.

## Final staging acceptance

After the fixes above, test against staging—not production content—and confirm:

1. The deployed backend commit and API URL are correct.
2. CORS and all public media URLs work from the website environment.
3. All five page editors load and save without losing untouched content.
4. Draft/published transitions behave correctly.
5. A new upload reaches `ready` and can be selected and rendered.
6. Site Settings loads and saves in the dashboard and renders on the website.
7. Contact subjects and submission behavior work correctly.
8. Initial HTML contains correct SEO metadata.
9. No owner token, private content, password, or other secret appears in website output or logs.

These fixes and acceptance checks are required before the mobile dashboard and website integration can be considered complete.
