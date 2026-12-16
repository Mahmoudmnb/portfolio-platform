> Current database migration, 2026-10-22: see [MySQL/MariaDB completion evidence](mysql-migration-completion.md). The PostgreSQL delivery notes below are historical; current runtime uses MySQL/MariaDB, and client applications now exist.

# Backend implementation progress

## Hostinger cron command correction — 2026-12-12

Operator-supplied output reports 12 media jobs completed across two manual finite-worker runs, followed by an empty queue. The next read-only diagnostic passes stale-media, failed-media and stale-queue checks; missing Site Settings and its contact-email check still fail. These are operator observations, not independent production verification or public-media acceptance.

hPanel screenshots show the configured every-minute cron attempted execution but failed with `timeout: failed to run command 'PORTFOLIO_PHP=/usr/bin/php'`. Corrected the deployment and handoff cron examples to start with `/usr/bin/env`, which supplies the variable before executing the shell wrapper even when an outer timeout invokes it directly. A local `timeout`/`env`/shell check verified the override reaches the child process without starting the application; `git diff --check` passed. No runtime code changed, so application/database suites were not rerun. The operator must replace the failing hPanel entry, verify scheduled execution, and check a new upload. Site Settings recovery remains outstanding. No hosting configuration or production data was changed by the agent.

Subsequent operator evidence shows hPanel launching the corrected command and reporting an empty queue. The operator then reported the settings singleton exists and, after replacing the contact email, every integration diagnostic check passes. These observations supersede the missing-settings failures above. At the user's request, the controlled new-upload test was deferred: automatic scheduled processing, publicly reachable image variants, both settings HTTP endpoints and full website acceptance remain unverified. The next reported blocker is the dashboard page-save payload containing read-only `seo.og_image`; client changes remain outside the backend-only scope.

The user subsequently authorized the targeted dashboard page-save fix and its regression tests. See [dashboard progress](dashboard-progress.md#page-save-seo-correction--2026-12-12) for implementation, verification and remaining installed-client acceptance. Backend validation and the HTTP contract are unchanged.

## Server blocker code review — 2026-12-12

Reviewed [the reported blockers](backend-server-blockers.md) within the backend-only scope. Reproduced a finite-worker wrapper bug with a regression test: an operational `flock` failure was converted to exit `0`, hiding a queue-start failure. The wrapper now reserves exit `75` for contention and propagates other lock errors. Overlapping workers still skip safely; job, overlap and process deadlines remain bounded.

Extended `app:check-website-integration` to compare installed application migrations with the migration repository and validate generated media URLs through the existing HTTP(S)/no-credentials rule. Both checks are read-only. URL checks neither print nor fetch the configured URL, and exceptions still produce generic failures. Added regression tests for pending migrations and invalid/credential-bearing URLs. Expanded real database-worker coverage to JPEG, PNG and WebP inputs, valid WebP display/thumbnail bytes and dimensions, absolute API URLs, private-input cleanup and exhausted retries. Existing singleton-recovery tests continue to verify both endpoints and preserve edited settings. Updated operator and client integration guidance; the HTTP API and OpenAPI contract are unchanged.

The required locked audit found **17 advisories across four existing packages**. The user explicitly approved and the follow-up applied Laravel **13.44.1 → 13.46.0**, Guzzle **8.6.0 → 8.7.0**, its PSR-7 dependency **3.6.0 → 3.6.1**, CommonMark **2.10.7 → 2.10.12**, and Carbon **3.15.1 → 3.15.2**. A structural lockfile comparison confirms only those five package records changed; `composer.json`, package membership and all other lockfile metadata are unchanged. The final online locked audit reports zero advisories and zero abandoned packages.

Verification uses PHP 8.5.4, an isolated extracted GD extension and Python contract environment under `/tmp/portfolio-blockers-*`, and disposable Docker MariaDB **11.8.10** / Oracle MySQL **8.4.13** databases named `portfolio_blockers_testing`, exposed only on random loopback ports. The final MySQL run uses a separate temporary Laravel storage root to isolate generated files. No production database connection, migration, seeding, queue retry or public deployment was performed. No website/dashboard/shared-client source was changed. Actual Hostinger MariaDB 11.8.9, CLI/web permissions, cron execution, public URL reachability and singleton recovery remain operator checks.

Both full suites passed before the dependency update (69 passed, 705 assertions, 2 skipped per engine). Post-update results:

| Check on the final dependency lock | Actual result |
| --- | --- |
| MariaDB 11.8.10 full suite | **69 passed, 705 assertions; 2 legacy-transfer tests skipped** |
| MySQL 8.4.13 full suite | **69 passed, 705 assertions; 2 legacy-transfer tests skipped** |
| PHPStan, 512 MiB | Passed; zero errors |
| Dirty Pint formatting | Passed |
| Composer strict validation/platform requirements | Passed with isolated GD |
| `composer audit --locked --format=json` | Passed; no advisories or abandoned packages |
| OpenAPI 3.1, route and actual-response validation | Valid; **63 operations match, 32 response fixtures conform** |
| Finite queue wrapper | Shell syntax passed; actual empty-queue invocation exited successfully on isolated MariaDB |
| Whitespace/client scope | Passed; website/dashboard/shared-client directories unchanged |

The two skipped tests require a disposable PostgreSQL legacy-transfer source; this blocker review makes no new transfer verification claim. Database-worker tests use actual queues/files and bounded retries, without SQLite. Wrapper regression tests isolate process-control commands to exercise acquisition, contention and operational lock failures. Representative commands ran from `backend/` through the temporary environment runner, which explicitly sets the loopback test connection and GD INI directory:

```sh
php artisan test --compact tests/Feature/CronQueueTest.php tests/Feature/WebsiteIntegrationTest.php
php artisan test --compact
vendor/bin/pint --dirty --format agent
vendor/bin/phpstan analyse --memory-limit=512M --no-progress
composer validate --strict
composer check-platform-reqs
composer audit --locked --format=json
python3 ../scripts/check-openapi.py
sh -n scripts/cron-queue.sh
sh scripts/cron-queue.sh
git diff --check
```

A read-only connected Hostinger website lookup for the documented API domain did not return a result and was stopped. No hosting configuration was changed and no live server acceptance is claimed. Next operator step: in the deployed backend directory, confirm `pwd`, `command -v php`, and `php -v`; then use the verified supported CLI binary for the integration diagnostic and inspect the finite queue cron before any production recovery.

## Website handoff backend follow-up — 2026-12-09

Prepared the requested [frontend developer handoff](../backend/docs/frontend-developer-handoff.md) with the public/admin resource map, website and dashboard tasks, page-save semantics, media/contact/analytics behavior and release checklist. It identifies the source as ready for frontend implementation while distinguishing working-tree changes and local test evidence from unverified deployment/hosting/client acceptance. Documentation links and whitespace were checked; no application code changed for this document-only follow-up, so the existing verification results below were not rerun.

Reviewed the [website completion handoff](../backend/docs/website-backend-integration-handoff.md) and implemented its backend verification work. Added `app:check-website-integration`, a read-only CLI diagnostic for GD formats, job timeout support, database-queue/after-commit configuration, reservation timing relative to the finite worker deadline, local storage permissions, missing settings, the seeded contact email and stalled/failed media or queued work. Failures are reported without exception details or queue/inquiry content. Remote S3 write/read verification is explicitly skipped. The command never seeds, publishes, consumes or retries jobs; a successful result is not proof of cron execution, correct database selection or website acceptance.

Added four integration tests covering missing-singleton diagnosis and recovery on both public/admin endpoints, idempotent seeding that preserves edited settings, diagnostic non-mutation and generic database errors, and actual database-queue upload processing through success and exhausted retries. The tests use real database jobs and real files on isolated test disks. Updated the handoff, integration guide and Hostinger runbook to explain cron latency and terminal-failure recovery: re-upload the image after fixing the cause, because terminal processing failure removes its private input and retrying an old payload does not reset a failed media row. Existing APIs and singleton behavior remain unchanged.

The initial locked audit found six advisories across Laravel, Symfony http-kernel, mailer and routing. The user explicitly approved the resolved update proposal: Laravel **13.43.0 → 13.44.1**, Symfony http-foundation **8.1.11 → 8.2.0**, http-kernel **8.1.11 → 8.1.13**, mailer **8.1.10 → 8.1.12**, routing **8.1.11 → 8.1.12**, plus the required transitive polyfill-deepclone **1.44.1**. Only these six lockfile package records changed; `composer.json` constraints are unchanged. The final locked audit reports no advisories or abandoned packages.

Final verification used PHP 8.5.4, PHPUnit 13.4.8, PHPStan 2.3.7/Larastan 3.15.0, isolated extracted runtime packages under `/tmp/portfolio-handoff-runtime`, and private Unix sockets with database TCP listeners disabled. No system packages were installed and no SQLite was used.

| Check after approved dependency updates | Actual result |
| --- | --- |
| MariaDB 11.8.6 full suite | **62 passed, 620 assertions; 2 legacy-transfer tests skipped** |
| Oracle MySQL 8.4.13 full suite | **62 passed, 620 assertions; 2 legacy-transfer tests skipped** |
| New website-integration tests | All four passed on both engines, including real queue success/failure |
| Pint; PHPStan at 512 MiB | Passed; zero static-analysis errors |
| Composer strict validation and platform requirements with isolated GD | Passed |
| `composer audit --locked --format=json` | Passed; empty advisories/abandoned lists |
| OpenAPI 3.1/route/actual-response checks | Valid; **63 operations match, 32 response fixtures conform** |
| Finite queue wrapper | Shell syntax passed; empty-queue invocation exited successfully on isolated MariaDB |
| Whitespace and client scope | Passed; no website/dashboard/shared-client edits |

Both full suites were run after the dependency updates. The two skipped tests require a disposable PostgreSQL transfer-source database, which was not provisioned for this follow-up; this run makes no new legacy-transfer verification claim. PHPStan's parallel TCP listener is denied in the sandbox, so the successful check used `vendor/bin/phpstan analyse --memory-limit=512M --debug` to run serially. Integration tests and disposable database servers ran with the socket access needed outside that restriction.

Representative commands from `backend/` (each database run explicitly selected its isolated `portfolio_handoff_testing` database/socket and the temporary GD INI directory):

```sh
php artisan test --compact tests/Feature/WebsiteIntegrationTest.php
php artisan test --compact
vendor/bin/pint --dirty --format agent
vendor/bin/phpstan analyse --memory-limit=512M --debug
composer validate --strict
composer check-platform-reqs
composer audit --locked --format=json
python3 ../scripts/check-openapi.py
sh -n scripts/cron-queue.sh
PORTFOLIO_PHP=/usr/bin/php /bin/sh scripts/cron-queue.sh
git diff --check
```

No production connection, seeding, queue retry, content publication or deployment was performed. Hosting singleton recovery, cron configuration, exact Hostinger patch verification, complete content entry and the documented dashboard/website gaps remain operator/editor/client acceptance steps. Historical hosted observations are now dated explicitly in the handoff; production checklist items remain unchecked.

## Git synchronization and conflict resolution — 2026-11-23

Preserved the local route commit and committed the ten existing documentation/tooling edits before merging `origin/chore/open-source-readiness` and `origin/main`. Resolved `backend/composer.lock` using the complete upstream `main` lockfile, retaining its reviewed dependency updates and the existing Laravel/Symfony security fixes. Kept the complete local OpenAPI definitions: automatic merging had introduced duplicate page path keys and a duplicate media PATCH operation that would silently replace the typed schemas when parsed. A strict duplicate-key check now passes on the resolved document.

The upstream runtime image selected PHP 8.6 RC, which conflicts with Composer's `~8.5.0` requirement and the stable-runtime policy. Restored the existing PHP 8.5.12 container pin. The newer Larastan analyzer identified a mutable date assigned to the entry's immutable publication-date property; publication now initializes it with `CarbonImmutable::now()`. Existing publication tests cover this behavior. No dependency constraints or locked versions were changed beyond adopting upstream `main`.

Post-resolution verification used PHP 8.5.4, PHPUnit 13.4.8, PHPStan 2.3.7 and Larastan 3.15.0 with the existing isolated test runtimes under `/tmp/portfolio-website-tests`:

- MariaDB 11.8.6: **60 tests, 608 assertions passed; no skips**, repeated after the publication-date fix.
- MySQL 8.4.13: **60 tests, 608 assertions passed; no skips**. Both suites included the disposable PostgreSQL legacy-transfer source.
- Full Pint and dirty Pint formatting passed; PHPStan passed with zero errors at the configured level and 512 MiB limit.
- Composer installation, strict validation and platform requirements passed; `composer audit --locked` reported no security vulnerability advisories.
- OpenAPI 3.1 validation passed with **63 matching operations and 32 conforming response fixtures** using upstream's validator 0.9.0. Postman regeneration produced no changes; tracked credential and resource-ID values remain blank.
- Whitespace and conflict-marker checks passed. The final client directory trees match upstream `main` exactly; no client implementation edits were made.

Docker image execution remains unverified: this account cannot access the Docker daemon and the Compose subcommand is unavailable. Hosted CI results remain external. No deployment or production database operation was performed. The user selected `main` as the GitHub destination.

## Current website content update — 2026-11-23

Implemented the requested [Brothers-Tech website brief](../backend/docs/brothers_tech_backend_integration_plan.md) as an additive extension of the existing API. See the [Flutter change guide](../backend/docs/flutter-backend-updates.md), [tested request examples](../backend/docs/flutter-api-examples.md), and [client checklist](../backend/docs/flutter-implementation-checklist.md).

Delivered five fixed page keys with typed content/section headings, draft/published visibility, inline SEO and locked ready-media attachment; owner page GET/list/PUT and public GET routes; ordered featured entry references filtered by live publication; extended settings/contact/navigation/footer/CTA/legal/logo variants; project classification/details/platform/store/SEO fields; service features/cover/CTA/SEO; team-link visibility; editable media alt text and processed file metadata; private inquiry source paths and optional generic queued alerts with a manual requeue command. New media references participate in usage counts, deletion guards and orphan cleanup, including a concurrent page attachment/cleanup test. Existing `/entries`, `/site-settings`, kind/status values and older write bodies remain supported. Literal search now explicitly converts bound strings to utf8mb4, preserving behavior with native PDO bindings on both engines. The legacy transfer compares shared source/target columns, leaving new destination fields at defaults.

Production seeding remains singleton settings only. The opt-in nonproduction demo command creates idempotent fictional drafts for all five pages. The original website source archive was not supplied, so no complete existing-copy/asset import is claimed. No client source, real records or hosted database was changed, and no public deployment was performed.

The user explicitly approved seven compatible dependency security updates after the original locked audit reported 10 advisories in seven existing packages: Laravel 13.38.0 → 13.43.0; Symfony filesystem/http-foundation/http-kernel/routing/yaml 8.1.9 → 8.1.11; Symfony mime 8.1.7 → 8.1.10. No new dependency or major-version change was introduced. Composer manifest constraints are unchanged.

Verification used PHP 8.5.4 and isolated native MariaDB 11.8.6 / MySQL 8.4.13 data directories and Unix sockets under `/tmp/portfolio-website-tests`. GD/PDO PostgreSQL and missing database runtime libraries were extracted there without system installation. PostgreSQL 18.6 was used only as the disposable frozen legacy transfer source; all application integration tests used MySQL/MariaDB. No SQLite was used.

| Final post-upgrade check | Actual result |
| --- | --- |
| MariaDB 11.8.6 full suite | **60 tests, 608 assertions passed; no skips** |
| MySQL 8.4.13 full suite | **60 tests, 608 assertions passed; no skips** |
| New page/resource documentation examples | Accepted by real HTTP feature tests for all five page payloads and settings/entry/service payloads |
| Migration → full rollback → migrate | Passed on both destination engines in their disposable `_testing` databases |
| Laravel Pint, full and final dirty formatting | Passed |
| PHPStan/Larastan, level 5, 512 MiB | Passed, zero errors |
| Composer strict validation | Passed |
| Online locked security audit after approved updates | Passed; no advisories or abandoned packages |
| OpenAPI 3.1 + route/response check | Valid; **63 operations match**, **32 actual response fixtures conform** |
| Postman generation | 63 method/path pairs match OpenAPI; repeat generation is reproducible; environment secrets remain blank |
| Whitespace, handoff links, client preservation | Passed; no website/dashboard/shared-client source changes |

Representative executed commands from `backend/` (the temporary PHP extension configuration and each disposable database/transfer-source environment were selected in the shell):

```sh
php artisan migrate --no-interaction
php artisan migrate:rollback --no-interaction
php artisan migrate --no-interaction
php artisan migrate --database=legacy_pgsql --path=tests/Fixtures/postgres --no-interaction
TRANSFER_TEST_SOURCE=1 php artisan test --compact
vendor/bin/pint --format agent
vendor/bin/pint --dirty --format agent
vendor/bin/phpstan analyse --memory-limit=512M
composer validate --strict
composer audit --locked --format=json
python3 ../scripts/check-openapi.py
python3 ../scripts/generate-postman.py
git diff --check
```

The complete suite was repeated with each destination engine after the seven approved package updates. It includes successful real cross-engine import/reconciliation/rollback tests, concurrent media attachment/cleanup, publication and hidden-reference checks, generic notification delivery/idempotency and queue-dispatch failure recovery. Laravel 13.43's test teardown disconnects resolved database connections, so the readiness failure test now restores its database facade after the intentional mock; failure/visibility assertions were retained. JSON response booleans and ordering integers are normalized even when validation accepts equivalent numeric form values.

Exact Hostinger MariaDB 11.8.9, hosted CI/container execution, actual SMTP delivery and Flutter/Jaspr UI/SSR acceptance remain external release checks. No public deployment, hosted migration, real inquiry, real employee data or real owner credentials were used. The source release requires the new migration and normal configuration/worker refresh during an authorized deployment. The Markdown handoff identifies the missing source archive and editorial tasks explicitly.

## Historical delivery evidence — October 2026

Updated 2026-10-21. See [delivery report](backend-completion.md) for versions, commands, evidence and external checks.

## Gates

- [ ] 0: Scaffold/infrastructure — Laravel, PostgreSQL migrations and native liveness/readiness passed; Docker image execution remains unrun (no Docker/Podman installed).
- [x] 1: Schema, factories, safe seeding and complete test migration rollback/rerun.
- [x] 2: Owner lifecycle, policy authorization, token expiry/revocation, uniform safe errors.
- [x] 3: Media processing/retries/deletion, content relationships and publication workflow.
- [x] 4: Public visibility, filters, search, pagination and bounded relationship query count.
- [x] 5: Private inquiries, aggregate analytics, concurrency and UTC retention.
- [x] 6: Complete OpenAPI, integration guide, route inventory and actual response validation.
- [ ] 7: CI/deployment/operations — workflow and runtime/scripts delivered; native web/worker/scheduler, cache and restore checks passed. Docker and hosted Actions execution remain unrun.
- [x] 8: Final local review, full checks, production-mode HTTP smoke and handoff report; external limitations explicitly recorded.

No live deployment or external production access occurred. Client application directories remain reserved only.

## Repository and runtime

The repository initially contained the untracked implementation plan only. No pre-existing application or parent AGENTS.md was present. Read the entire plan and established backend-only scope. Selected Laravel 13 with current version-specific official references. Exact PHP dependencies are locked.

Host PHP 8.5.4/Composer 2.9.5 lacked GD, PostgreSQL PDO/tools and a container runtime. Downloaded isolated runtime packages under /tmp/portfolio-runtime; native PostgreSQL 18.6 runs on loopback port 55432. Tests use portfolio_testing and refuse non-testing database names. Python contract dependencies are isolated in /tmp/portfolio-contract-env. No host package installation or production credentials were needed.

## Delivered

All 58 versioned API operations, PostgreSQL constraints/indexes/factories, owner bootstrap/recovery, Sanctum lifecycle, media jobs and reference locks, transactional content management, safe public Resources, inquiries, atomic UTC aggregate analytics, reports/audits/retention, readiness, rootless container/Compose definitions, CI, release/backup tooling, OpenAPI and client/operations guides.

## Final check results

- Formatting: full Pint run and final dirty formatting passed.
- PHPStan 2.3.1 with Larastan 3.13.0, level 5: zero errors, no suppression baseline.
- Complete PostgreSQL suite: 37 tests, 363 assertions passed.
- OpenAPI 3.1: valid; 58 operations match routes; 26 actual response fixtures conform.
- Composer strict validation passed; final online locked audit returned no advisories or abandoned packages.
- Isolated migrations: fresh, full rollback, rerun passed. Fictional draft demo command passed twice without duplication.
- Production-mode, debug-disabled HTTP smoke passed with independent queue worker, including real PNG upload, WebP public URL retrieval, publishing/unpublishing, inquiry, analytics/statistics and token rejection after logout.
- Scheduler ran successfully; retention at 02:15 UTC and failed-job pruning registered. Config/route cache and full optimize/clear passed.
- Backup and restore into portfolio_restore_drill passed: entries/media/users/settings counts 2/1/1/1 matched, as did both restored media variant SHA-256 checksums. Artifacts remain under /tmp, outside source control.
- Deployment/backup shell syntax passed. Compose/workflow YAML parsing passed; actual Docker build/start/config and hosted Actions execution remain unrun.
- Environment files, generated caches, fixtures, uploads and storage links were checked against ignore rules.

## Issues resolved during verification

- Rejected path control/newline/query/fragment forms and fixed numeric-string analytics bucket canonicalization.
- Explicit PostgreSQL UTC sessions prevent host-timezone interpretation of UTC timestamps; stored midnight and retention boundaries tested.
- Corrected auth test guard caching to reflect fresh production HTTP requests and verified revoked/expired/disabled access.
- Preserved durable media deletion state across storage failure and tested retry; validated decoded bounds and metadata stripping.
- Allowed full settings updates to clear social_links with an empty array.
- Added typed Eloquent relationships, cast properties and explicit resource allowlists; static checks pass without hiding diagnostics.
- PHPStan download timeouts required a hash-verified official portable Composer cache; the actual locked analyzer/framework extension executed successfully.

## External work

Build/run the pinned Docker runtime, execute hosted CI, verify any real S3-compatible bucket/CDN, then configure and authorize the target deployment. Detailed steps are in backend-completion.md and deployment.md. No core application placeholder is left pending these external checks.
