# Sample data and safe Firebase seeding

Follow `../AGENTS.md`. Inspect existing models, services, Firestore rules and supported statuses. The supplied `../data/ColorCode_Sample_Data.json` is the original 190-record seed manifest, not a native Firestore import file. Expand it to the following target counts (excluding existing database records).

| Collection / user subcollection | Target |
|---|---:|
| vehicles | 15 |
| factory_colors | 25 |
| color_variants | 25 |
| paint_brands | 5 |
| product_lines | 10 |
| formulas | 60 |
| code_guides | 5 |
| formula_requests | 50 |
| formula_feedback | 50 |
| formula_reports | 50 |
| saved_formulas | 5 |
| recent_formulas | 10 |
| custom_formulas | 5 |
| paint_jobs | 10 |
| **Total** | **325** |

## Catalog and safety
- Retain the existing 15 Philippine-market vehicle fixtures (Toyota Vios/Hilux/Fortuner, Mitsubishi Mirage G4/Montero Sport, Honda City/Civic, Nissan Navara/Almera, Ford Ranger/Everest, Suzuki Swift/Ertiga, Isuzu D-Max, Hyundai Accent). Years and color associations are illustrative.
- Retain 25 fictional demo color codes and linked variants across diverse automotive colors, five fictional brands and ten linked product lines. Do not misrepresent any swatch, code or vehicle association as manufacturer-certified. Use valid image URLs or null only. Guide fixtures must not invent precise manufacturer paint-label locations.
- All 60 formulas begin as drafts. Target 50 published, 5 verified, 5 draft through existing authorized Draft → Verified → Published transitions (including publication transaction). `desiredStatus` is a manifest directive, not a Firestore field. Use actual authorized test admin identity and timestamps; never bypass verification or fabricate technical approval.
- Every synthetic formula must have `isDemo: true`, explicit synthetic source, version, consistent denormalized labels, fictional component names, coherent units (mass or volume), and appropriate export permission. Preserve warning banners in formula/calculator/offline/PDF views: DEMO DATA ONLY — Not for real paint mixing. Synthetic administrative verification is not technical validation.
- Keep synthetic product-line `tdsSource` empty; do not invent TDS or weaken the guided mixing guard. Use isolated mock product-line references for automated guided mixing tests only. No physical mixing recommendations.

## Activity fixtures (expand 5 → 50 each)
| Requests (`formula_requests`) | Count |
|---|---:|
| Pending | 12 |
| Under Review | 10 |
| Approved | 8 |
| Rejected | 5 |
| Completed | 15 |

| Feedback (`formula_feedback`) | Count |
|---|---:|
| Open | 12 |
| Under Review | 8 |
| Resolved | 25 |
| Dismissed | 5 |

| Report status (`formula_reports`) | Count |
|---|---:|
| Open | 15 |
| Under Review | 10 |
| Resolved | 20 |
| Dismissed | 5 |

| Report `issueType` | Count |
|---|---:|
| Incorrect quantity | 18 |
| Missing component | 12 |
| Unexpected color result | 10 |
| Incorrect vehicle information | 6 |
| Other | 4 |

- Use actual supported model fields and exact status strings. Vary vehicle/year/code/brand in requests. Completed requests must reference matching published formulas. Use existing submission/moderation transitions; do not bypass guards.
- Feedback: vary comments about formula clarity, units, search, brands, variants, code guides, calculator usability and presentation. No invented sentiment or ratings fields. Reports: vary issue descriptions, supported category/status and optional evidence; reports are synthetic observations, not confirmed defects. Use demo formulas, matching version and labels. Responses must match statuses. Do not automatically modify or unpublish formulas due to reports.
- Distribute synthetic submission dates across approximately the previous 90 days (relative to fixture generation/import), with varied daily/weekly/monthly volumes and some zero intervals. No future timestamps; responses must follow submissions and relevant references must be coherent. Historical fixture dates are synthetic, not actual user history; actual authorized action timestamps must not be fabricated. If live workflow forces current dates, report the difference and test historical trends in isolated fixtures. Avoid changing existing seeded documents to force new date distributions.
- Retain existing manifest entries/IDs where compatible; add deterministic IDs for new records. If original entries are already imported, treat discrepancies as conflicts, never silently update them.

## Personal library and media
- Resolve `${TEST_USER_UID}` to explicitly authorized existing test account(s). Seed 5 saved, 10 recent, 5 custom formulas and 10 job snapshots (5 mixing, 5 manual). Saved/recent records must reference published formulas, with existing document-ID convention; mixing snapshots remain self-contained and historical jobs clearly synthetic. Custom formulas use consistent units. No fake Auth accounts, role changes or data attached to unrelated users. If test UID missing, skip affected submissions/subcollections and report blocker.
- Preserve null image URLs unless authorized uploads of generated/appropriately licensed assets are available through existing Cloudinary integration. Synthetic swatches are not accurate physical matches. No invented URLs or configuration changes.
- Never seed live SharedPreferences cache/outbox or fabricate pending records. Retain per-user scoping, export restrictions, 24h expiry and idempotent sync. Use isolated tests.

## Utility and import procedure
Create `tool/seed_demo_data.dart` or a compatible administrative equivalent. Support dry-run (no writes), schema/type/relationship validation, exact target project verification, deterministic `ccdemo_` IDs, controlled batches, create-only semantics, duplicate detection and per-record results. For saved/recent IDs use the corresponding demo formula ID. Convert documented ISO timestamps to Firestore Timestamp. Reject invalid or missing references and propagate dependency failures. No privileged credentials in client code or Git.

If a document exists, skip only when it matches expected data (account for legitimate workflow-generated status/metadata); report other collisions, including user edits, without overwriting. On rerun, resume only explicitly authorized unfinished seed transitions; never reset statuses or reapply moderation blindly. Distinguish generated, created, skipped, conflicting, failed and blocked records.

Before live writes, verify configured project, authorized admin mechanism, test UID(s), import scope and explicit authorization. Complete manifest and dry-run even if blocked. Use existing authorization and business workflows; do not weaken rules. Import order: vehicles → factory colors → variants → brands → product lines → draft formulas → authorized verification/publication → code guides → saved/recent/custom formulas → jobs → requests → feedback → reports. Check references and status before dependent writes; keep intended final statuses separate from initial live writes where necessary.

## Deliverables
- Updated `data/ColorCode_Sample_Data.json` (325 validated target records).
- Safe seeding utility and tests.
- `SAMPLE_DATA_SEED_REPORT.md` in project root: target environment, scope/authorization, counts by collection and status, created/skipped/conflicts/failures/blocked, relation validation, test accounts (no secrets), image results, actual tests, outstanding limitations. Do not report live imports unless verified.
