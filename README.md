# ColorCode modular implementation pack

This package replaces the repetitive 61-section prompt with phase-specific Markdown instructions. It is for the existing ColorCode project, not a new application.

## Installation
1. Extract the ZIP outside the project first. Merge its contents into the existing project root. If `AGENTS.md` or any same-named file already exists, merge the applicable instructions instead of overwriting existing work. Keep the project's latest `SYSTEM.md` and `colorcode_ui_ux_design_system.md`; they are deliberately not bundled to avoid replacing newer versions.
2. The original 190-record seed JSON is included unchanged under `data/`. If a more recent manifest already exists, retain it and reconcile it against the requirements. The agent is responsible for expanding the manifest to 325; this package has not performed the expansion or live imports.
3. Open the project in Codex or your coding agent and send:

   > Read `AGENTS.md` and `MASTER_PROMPT.md`. Implement the ColorCode sample data and interactive admin analytics enhancements phase by phase, reading only relevant requirements. Update `docs/IMPLEMENTATION_PROGRESS.md` after each phase. Preserve existing functionality and verify actual results.

## Files
- `AGENTS.md`: shared persistent project rules; merge with any existing agent instructions.
- `MASTER_PROMPT.md`: short execution plan.
- `docs/SAMPLE_DATA_REQUIREMENTS.md`: 325-record targets, safe seeding, publication, authorization and relationships.
- `docs/ADMIN_ANALYTICS_REQUIREMENTS.md`: KPI/chart definitions, interactions, data scope, dynamic analysis and mobile UI.
- `docs/QUALITY_ASSURANCE.md`: measurable verification, visual testing and regression checks.
- `docs/IMPLEMENTATION_PROGRESS.md`: lightweight handoff tracker.
- `data/ColorCode_Sample_Data.json`: original synthetic seed manifest (190 records).

Markdown does not make input tokens free. Savings come from removing duplicate instructions, reading relevant sections rather than repeatedly injecting all requirements, processing JSON using code, and maintaining a concise progress file. A full read still consumes context. Do not place the large JSON or all feature requirements inside AGENTS.md.

The package contains instructions and a seed reference only; it does not contain your Flutter source, credentials, or completed application enhancements.
