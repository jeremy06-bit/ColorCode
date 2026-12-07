# Verification and acceptance criteria

Use `../AGENTS.md` for permanent boundaries. Record baseline `flutter analyze` and `flutter test`, then repeat after implementation. Review Git diff, preserve existing work, inspect runtime logs and verify rendered screens. No destructive live testing; use isolated fixtures/emulator for write, failure and permission scenarios. Chrome preview does not prove Android-native behavior.

## Fixture expectations (not live hardcoded values)
| Metric | Expected for exact synthetic fixture |
|---|---|
| Total generated records | 325 |
| Formula target states | 50 published, 5 verified, 5 draft |
| Requests | 50: 12 Pending, 10 Under Review, 8 Approved, 15 Completed, 5 Rejected |
| Completion / outstanding | 15/50 = 30%; 30/50 = 60% |
| Feedback | 50: 12 Open, 8 Under Review, 25 Resolved, 5 Dismissed; unresolved 20 (40%) |
| Reports | 50: 15 Open, 10 Under Review, 20 Resolved, 5 Dismissed; unresolved 25 (50%) |
| Report categories | 18 incorrect quantity, 12 missing component, 10 unexpected color result, 6 incorrect vehicle information, 4 other |
| Leading category | Incorrect quantity 18/50 = 36%; top two 30/50 = 60% |

Live values can differ due to existing records, dates, authorization or status changes. Do not force totals. Trend values must be derived from actual comparable intervals rather than invented weekly counts.

## Tests
- Seed: check schema/types, IDs, foreign references, labels, supported statuses, time ordering, user scope, warnings and TDS restrictions. Verify dry-run produces no writes, duplicate runs don't create duplicates, conflicts preserve original records, failed dependency writes block dependents, authorized workflow transitions preserve audit metadata. Confirm counts by actual read-back if live import authorized. Verify existing records untouched.
- Analytics: unit test aggregate calculations, zero/one records, tied categories, unknown status/type, missing date/reference, date boundaries, empty buckets, incomplete intervals, zero denominators, errors, large records, demo/actual classification. Verify graph/KPI/detail/list counts reconcile for same scope and range. Test all three graph card taps, selected segments/points/bars, related filtered navigation, back behavior, date/scope changes, refresh/errors and role restrictions. Verify read-only analytics produces no writes.
- Dynamic changes (isolated): create/complete request, add/resolve feedback, add/resolve report, publish formula; verify affected KPIs/charts/details/analysis update together. Test subscription cleanup and stale data behavior.
- Regression: authentication/registration/profile/roles; prefix search and platform OCR; vehicle browse, variants, brand/product line, formula viewer and warnings; bookmark, PDF/export permission, calculation/unit families, TDS guard, guided mixing/undo/session snapshot; offline 24h downloads, outbox idempotency and dashboard pending notification; library and job history; request/feedback/report workflows; admin CRUD, draft/verify/publish, moderation, mandatory audit reasons and self-lockout safeguards. Do not modify live records just to test. Use eligible demo data and isolated test fixtures as appropriate.

## Rendered mobile checks
Run existing Chrome preview (e.g. `flutter run -d chrome`). Inspect dashboard and all analytics detail/filtered record views at 320×568, 360×800, 375×812, 390×844, 412×915, 430×932 and tablet 768×1024 logical viewport sizes. Inspect relevant existing views for regressions. Test large text, long labels, scrolling, keyboard/insets, populated/empty/loading/error/disabled states. Verify consistent buttons, card padding, spacing, chart legends/axes, readable values, accessible graph interaction and full scrollable analysis. No RenderFlex overflow, clipped content, navigation overlap, unexplained blank body or inaccessible controls. Capture screenshots where available. Test Android hardware behavior if possible; mark untested otherwise.

## Completion gate
- Validated 325-record manifest and safe seeding utility; actual import results verified only if authorized. At least 50 demo formulas prepared for authorized publication, plus 50 each of requests/feedback/reports.
- Four meaningful live-data KPIs and three different interactive graph types; descriptions, computed numerical breakdowns, dynamic findings, advisory recommendations and functioning drill-downs. Date/scope filters, access control and state consistency verified.
- No critical layout, authorization, data integrity or functional regressions. Existing branding, security and architecture preserved. `flutter analyze`/`flutter test` results recorded; distinguish baseline failures from new failures. Update `SYSTEM.md`, design spec, both implementation reports and progress tracker. Use PASS / FAIL / NOT TESTED / BLOCKED with evidence; no unsupported completion claims.
