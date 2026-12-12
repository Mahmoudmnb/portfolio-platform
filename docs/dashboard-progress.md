> Production-connected Android preparation, 2026-10-22: see [current review build and results](dashboard-production-review.md). Disposable-backend artifacts and earlier test counts below are historical.

> Finishing run: see [dashboard-finishing-progress.md](dashboard-finishing-progress.md) and the new evidence in [dashboard-completion.md](dashboard-completion.md). Results below describe the initial implementation and are retained as history.

# Dashboard progress

## Page-save SEO correction — 2026-12-12

The user authorized a targeted dashboard fix after the backend/server diagnostic passed. The page editor previously reused the response SEO map as editable state, including read-only `og_image`; saving could send that field to strict backend validation and receive 422. It now copies the SEO map and removes `og_image` before building the editor. Writable SEO values retain omitted/null/empty/boolean distinctions; the separate `og_image_media_id`, ordered featured IDs and complete content remain in the save payload. No OG-image preview existed to migrate, and the response map is preserved unchanged.

Added two widget regression cases for a loaded page with a resolved OG image and with `og_image: null`. They verify the read-only field is absent from editing/saving, a writable edit survives, all other page data and references are preserved, and saving refetches the page and reports success. The injected API rejects a payload containing `seo.og_image`. Both cases failed before the source fix and passed afterward.

Observed checks: `flutter analyze --no-pub --fatal-infos` passed; `flutter test --no-pub --reporter expanded` passed all **40 tests**; the unchanged shared client passed locked dependency resolution, `dart analyze --fatal-infos`, and all **32 tests**. Flutter reports **3.47.7**, Dart **3.13.5**. The installed Flutter SDK requires dependency versions different from the checked-in dashboard lockfile: its initial automatic resolution changed intl 0.20.2 → 0.20.3, matcher 0.12.19 → 0.12.20, meta 1.18.0 → 1.19.0, test 1.31.0 → 1.31.1, test_api 0.7.11 → 0.7.12, test_core 0.6.17 → 0.6.18, and vector_math 2.2.0 → 2.4.4. Restored the dashboard lockfile exactly and retained only the ignored generated local package configuration plus a temporary resolved lockfile under `/tmp/portfolio-dashboard-sdk-*`. Dashboard checks use `--no-pub` with that SDK-compatible local resolution; these results do not establish compatibility with the original locked dashboard dependency set. No dependency or manifest changes are delivered.

Formatting of the two changed Dart files and `git diff --check` passed. The production-connected ARM64 debug build was attempted with `flutter build apk --debug --no-pub --target-platform android-arm64 --dart-define=API_BASE_URL=https://api.mahmoudbannan.com/api/v1`. It failed after a dependency download and Flutter's automatic retry: Gradle could not fetch `com.android.tools.external.com-intellij:kotlin-compiler:32.5.2` from `dl.google.com` because of temporary name-resolution failure. A subsequent DNS lookup succeeded, but an independent HEAD request to the same official artifact timed out twice. No updated APK was produced; existing ignored APKs predate this fix and must not be presented as its build. Packaging remains blocked by dependency-server connectivity.

No production API call, content write, backend validation change, website edit or shared-client source change was made for this fix. Rebuilding, installation and a page save/refetch against the deployed API remain operator acceptance steps; Figma/device interaction was not exercised for this payload-only change.

Implementation and newly observed verification: 2026-10-21 (Asia/Damascus).

| Phase | Implementation | Observed evidence / remaining gate |
| --- | --- | --- |
| 0 Inspect / contract | Complete | Empty reserved client directories inspected; contract hash matches plan; toolchain and Figma limitation recorded below. |
| 1 Foundations / API | Complete | Pure Dart DTOs, whitelisted requests/diff semantics, injectable Dio transport, host/redirect protection, cancellation, errors, theme/fonts/router. Client analyze and 30 tests pass. |
| 2 Authentication | Complete | Secure credentials, startup me validation, offline/expired/forbidden handling, password and current/all sign-out. Session tests and real Android encrypted-storage bootstrap pass. |
| 3 Vertical slice | Complete | Host Dart smoke and Android API flows verify upload → ready → draft → publish → public read → unpublish → public 404, then clean up. UI login and device media URL reachability pass. |
| 4 Content / settings | Complete | Explicit entry/team/service/taxonomy/settings field sections, paginated relations, gallery/link controls, visibility and deletion. Real PostgreSQL CRUD, omitted/null/array semantics, conflict and full settings checks pass. Individual system-picker and every editor gesture are not exhaustively device tested. |
| 5 Inbox / reports | Complete | Inquiry detail leaves status unchanged; status/note/delete, external email handoff; real overview totals; five analytics reports; read-only audit. Host integration verifies returned data and state semantics; launcher failure/TalkBack remain manual checks. |
| 6 Accessibility / lifecycle | Implemented; external visual/manual gate open | Widget suite covers 360/412/840 widths, 1×/2× text, large-text navigation, save/back/errors, stale lists and polling background/disposal. Ten fictional Android screenshots captured; Figma unavailable, so no exact comparison. Human TalkBack, activity recreation/system picker, physical-device and comprehensive long-content visual checks remain. |
| 7 CI / handoff | Implemented; hosted/distribution gate open | Scoped locked-resolution/format/analyze/tests/APK workflow added. Local x86-64 debug APK and Android driver smoke pass. Universal ARM debug download was interrupted due very slow large engine downloads. Hosted CI and private signed release were not run. |

Contract SHA-256: `31459e39838fb8ab7b932ad923f728235559019a3cd510eae06b81b5bf04a684`. No material contract drift: 58 operations, 46 admin. Root backend-only instructions are superseded for this task by the explicit dashboard request. Backend, website and contract match preservation checksums; historical backend evidence/status remains unchanged.

Figma design-to-code skill loaded before design context request for `2:2662` in file `yFT78AadBUhXvLXYTC7BDX`. The connector returned tool unavailable; implementation uses the plan's authorized token/screen fallback. No screenshot comparison to Figma is claimed.

Toolchain: Flutter 3.47.7 stable, Dart 3.13.5, JDK 17.0.20.1, Android compile/target 36 and min 24, build tools 36.0.0, Gradle 9.3.1, AGP 9.0.1, Kotlin 2.3.20. Android runtime: existing Pixel 7 AVD, API 30 x86-64, emulator 36.2.12.0. Dependencies are locked in each pubspec.lock.

Native integration_test instrumentation dependencies returned 404 from official Google Maven, including stable runner/rules/Espresso versions. A separate FlutterDriver debug entry point provides actual Android verification without shipping a driver extension in the normal app. The initial driver binding-order issue was corrected; the subsequent full runtime test passed in 30 seconds. Package Keystore emitted initialization warnings, but encrypted write/read and me validation succeeded; failure paths remain covered by injected-store tests.

Live integration used a new `dashboard_20261021_testing` PostgreSQL database, an isolated `/tmp/dashboard-backend` copy, generated test-only credentials outside the repository, the existing local PostgreSQL 18.6 runtime on port 55432, and a separate image queue worker. The HTTP subprocess initially lacked inherited PHP extensions; restarting it with the same extension environment fixed the test setup without modifying backend source. No production data or migrations were used.

See dashboard-completion.md for commands, artifact and limits; dashboard-development.md for reproducible setup; dashboard-design.md for screen mapping and deliberate adaptations.

Final handoff: 30 shared-client tests and 32 dashboard tests pass; final Android smoke passes in 29 seconds. Normal debug APK preserved under dashboard/build/review with checksum in dashboard-completion.md. Generated test owner disabled/tokens revoked; spawned API, worker and emulator shut down. No production deployment, signing, commit or publication occurred.

## Backend content update — 2026-12-04

Implemented the dashboard handoff in `dashboard/plans/plan.md` against the current OpenAPI contract:

- Regenerated the pure-Dart response/write contract for pages and the expanded settings, entries, services, team, media and inquiry resources. Added forward-compatible page maps, empty-list defaults for older records, nullable legacy processed media sizes, content enums, page methods and media alt-text upload/update methods.
- Added Website pages under More with fixed Home/About/Services/Projects/Contact routes, missing-page initialization, structured nested editors, complete-object PUT, ordered featured IDs, SEO/robots fields, draft visibility warning, unsaved-change protection and refetch-after-save.
- Extended existing editors for project type/challenge/solution/outcomes/platforms/store links/SEO, service features/cover/CTA/SEO, team/social visibility, settings contact/branding/navigation/footer/CTA/legal fields, media alt text and processed/source metadata, and inquiry source page.

Checks actually executed from the local workspace:

- `dart analyze` in `packages/portfolio_api`: passed with no issues.
- `dart test` in `packages/portfolio_api`: 32 passed.
- `flutter analyze` in `dashboard`: passed with no issues.
- `flutter test` in `dashboard`: 37 passed.
- `flutter build apk --debug` in `dashboard`: passed; `build/app/outputs/flutter-apk/app-debug.apk` produced (114 MiB reported by `ls`).
- `git diff --check`: passed.

Limitations: no emulator/physical-device gesture pass, Figma comparison, staging/production call, deployment, inbox delivery, or public-site acceptance was performed in this update. Disposable real MySQL/MariaDB integration was not run because this client-only workspace change did not start or modify a backend environment; therefore the plan's end-to-end page/media/public visibility scenarios remain an external integration gate. Existing unrelated SDK constraint and lockfile edits, plus the supplied untracked `plan/` and `dashboard/plans/` handoff files, were preserved.
