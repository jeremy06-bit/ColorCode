# Interactive administration dashboard and descriptive analytics

Follow `../AGENTS.md`. Inspect the existing AdministrationController, AdministrationService, models, roles and routing. Upgrade `/admin` into a mobile-first monitoring dashboard with read-only analytics. Preserve access to all eight existing management workflows: vehicles, brands/product lines, factory colors/variants, formula drafting/database, verification, requests, feedback/reports and accounts. New detail routes must be admin-protected; preserve existing routes/guards. No external AI API required.

## Layout and KPIs
Compact branded header/profile → overview → date/scope filters → 2-column KPI grid when space permits → three vertically stacked charts → operational summary → management access. Use consistent centralized components and responsive scrolling, not desktop sidebars or three charts side-by-side on phones.

| KPI | Definition | Drill-down |
|---|---|---|
| Formula requests | Total created in range; supporting Pending count | Requests list |
| User feedback | Total created in range; unresolved = Open + Under Review | Feedback list |
| Formula reports | Total created in range; unresolved = Open + Under Review | Reports list |
| Published formulas | Current published catalog total; optional draft/verified counts, distinct from period-based activity | Catalog/verification |

All metrics come from actual authorized Firestore reads; KPI taps open matching existing/filtered records. Never hardcode fixture numbers.

## Three charts
### 1. Donut — Formula request status
Source `formula_requests`; group by current status of requests created in selected range: Pending, Under Review, Approved, Rejected, Completed. Compute total, counts and percentage per status, completed/rejected counts, completion rate (completed / total × 100), outstanding (Pending + Under Review + Approved), and outstanding rate. Identify leading status (handle ties) and outstanding workload; suggest reviewing pending or processing approved items. Do not imply historical status transitions without history. Segment tap: highlight, show status/count/percentage, offer filtered request list.

### 2. Line — Feedback submission trend
Source `formula_feedback.createdAt`; bucket by day/week/month as appropriate, include zero-count intervals. Compute total, average per interval, highest/lowest interval (ties), latest and previous comparable interval counts, absolute change, percentage change ((current − previous) / previous × 100), open/unresolved/resolved counts. If previous is zero, describe absolute change; compare complete like-for-like intervals or clearly label partial intervals without misleading percentage claims. Describe increased/decreased/stable activity, peaks, unresolved workload or insufficient data. Feedback volume does not establish satisfaction; no invented ratings/sentiment. Point tap: highlight interval, show count/status breakdown and matching records.

### 3. Horizontal bar — Reported formula issues
Source `formula_reports.issueType`; group by Incorrect quantity, Missing component, Incorrect vehicle information, Unexpected color result, Other (use actual supported values). Compute total, category counts/percentages, leading/least categories and ties, zero categories, open/under review/resolved/dismissed/unresolved counts. Sort by count descending. Identify frequent issues and unresolved categories; recommend review of formulas, components, source and evidence through existing workflows. A report is not proof of an error; never auto-edit/unpublish/delete. Bar tap: highlight category, show count/percentage/unresolved and matching reports.

## Chart details and interactions
Every chart card opens a dedicated mobile detail screen (preferred for long analysis) or adaptive scrollable sheet. Include title, scope, range, last successful refresh, expanded interactive chart, description (measure/source/purpose), summary metrics, readable numeric breakdown, dynamic analysis, key findings, advisory recommendations and a functional View related records action. Preserve date/scope and selected segment/point/bar filters when opening records. Provide text alternatives and accessible selection controls if chart geometry is too small for touch. Back navigation preserves state. No static images, fake actions or fixed analysis paragraphs.

## Calculation, filters and state
- Use deterministic calculations in analytics service/models, separate from UI. One authoritative Provider state supplies KPI/chart/detail/breakdown/analysis/record filters; do not create parallel stale counts. Use suitable streams or explicit refresh, dispose subscriptions, minimize reads and avoid unbounded fetching where a compatible efficient solution exists. Show loading, empty, error and stale/cached states honestly.
- Date options: last 7/30/90 days, all time, custom. Use Firestore timestamps and consistent Asia/Manila reporting boundaries (inclusive start, exclusive end). Clearly label intervals and current catalog KPI exception. All applicable views and drill-downs update together. Document day/week/month bucket boundaries and partial-period policy.
- Scope: All / Demonstration / Actual where reliable. Use deterministic seed IDs or existing metadata; a genuine submission against a demo formula is not automatically synthetic. Unknown classification must not be presented as confirmed real activity; label limitations or offer a separate unknown scope. No schema change solely for this filter.
- Handle zero/one records, no comparable intervals, zero denominators, ties, unknown statuses/categories, missing timestamps/references, errors and large datasets. Never display NaN/Infinity or fabricated conclusions. Keep totals and breakdowns reconcilable; disclose excluded/unknown records.
- Generate descriptive sentences directly from computed counts/rates/ranks and conditions. Keep observations distinct from recommendations. Viewing analytics must never change records.

## Shared UI components
Reuse official design tokens and branding from `AGENTS.md` and current design spec. Introduce only useful shared components (e.g. AdminKpiCard, AnalyticsChartCard, AnalyticsDateFilter, AnalyticsDataScopeFilter, AnalyticsLegend, AnalyticsMetricTile, AnalyticsBreakdown, AnalyticsInsightSection, AnalyticsRecommendationSection, AnalyticsEmptyState/ErrorState). Inspect existing dependencies; choose a compatible touch-capable chart solution for Android/Web, adding only necessary dependencies. Use readable axis labels, distinguishable semantic colors plus labels, text alternatives, adaptive sizing, SafeArea, accessible text scaling and consistent card margins. No 3D charts, decorative clutter or overflow.

## Deliverables
Actual working dashboard, graph detail views and analytics layer with tests. Update `SYSTEM.md` and `colorcode_ui_ux_design_system.md` only for actual implementation (analytics architecture, routes, metrics, sources, filters, chart interactions, layout/accessibility). Create root `ADMIN_ANALYTICS_REPORT.md` with calculation definitions, query/state strategy, data scope, graph interactions, related-record filters, files changed, test results, actual sample data verification and remaining limitations. Follow `QUALITY_ASSURANCE.md`.
