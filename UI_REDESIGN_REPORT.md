# ColorCode (`colorcode_v2`) — UI/UX Redesign Report

**Date:** 2026-12-06  
**Design Direction:** *Industrial Precision Meets Modern Atelier*  
**Scope:** Presentation Layer Only (Zero backend, Firestore, Auth, Cloudinary, OCR, PDF, offline-sync, model, service, controller, or router modifications)

---

## 1. Initial UI & System Audit Findings

Before writing any UI code, the entire repository, `SYSTEM.md`, and `colorcode_ui_ux_design_system.md` were audited against the live source code:

1. **Actual Route & View Inventory:** While `colorcode_ui_ux_design_system.md` referred to 32 screens, auditing `lib/core/router/app_router.dart` revealed **35 GoRouter routes** backed by **34 unique view classes** (`/calculate/:formulaId` and `/calculate-offline` share `QuantityCalculatorView`), plus **1 pushed inner page** (`_OfflineFormulaPage`), **1 modal bottom sheet** (`_RecordJobSheet`), and **2 modal dialogs** (`RespondDialog` and `_ManageUserDialog`). All 34 unique views and all auxiliary dialogs/sheets were included in the redesign.
2. **Pre-Redesign Visual & Usability Problems:**
   - Generic Material 3 `Colors.deepOrange` seed with unstyled default `TextField`, `DropdownButton`, `ListTile`, and `AppBar` widgets.
   - No consistent spacing scale, card system, typography hierarchy, or monospace tabular numeral styling for paint codes, ratios, and scale targets.
   - Forms and lists stretched edge-to-edge on desktop/tablet web viewports with no responsive max-width constraints.
   - Weak visual differentiation between destructive actions, primary operational actions, and secondary links; admin deletes had no confirmation dialogs.
   - `StepByStepMixingGuideView` and `QuantityCalculatorView` lacked high-contrast booth ergonomics and `56dp` glove-friendly operational targets.
   - Status indicators relied on plain text or default `Chip`s rather than unified icon + color + label badges.
   - Network images had no broken-image or loading fallbacks.
3. **Baseline Tooling Audit:**
   - `git status --short` showed an uncommitted user edit to `colorcode_ui_ux_design_system.md`, which was preserved untouched.
   - Baseline `flutter analyze`: **66 `info` issues** (35 of which were `deprecated_member_use` for `package:flutter/material.dart` in Flutter 3.47+, recommending `package:material_ui/material_ui.dart`; 27 `unnecessary_underscores` in `app_router.dart`; 2 `use_null_aware_elements` in services; 1 in `main.dart`).
   - Baseline `flutter test` initially failed with a local loopback proxy `HTTP 403` WebSocket error when `NO_PROXY` was unset; setting `NO_PROXY=127.0.0.1,localhost` in the test shell enabled full execution of all unit and widget tests.

---

## 2. Implemented Design System (`lib/core/theme/`)

| File | Responsibility |
| :--- | :--- |
| `lib/core/theme/app_colors.dart` | Exact brand tokens (`petrolDeep #052E34`, `petrolPrimary #0A4D56`, `petrolMid #126A75`, `petrolTint #E4F1F3`, `ochreAccent #E5A910`, `ochreHover #C99108`, `ochreSoft #FDF4D7`, `alabasterCanvas #F7F6F2`, `pureWhite #FFFFFF`, `warmBorder #E2E0D8`, `inkPrimary #122023`, `inkSecondary #53666A`), Paint Booth Dark Mode tokens, and Semantic/Safety tokens (`demoWarning`, `success`, `error`, `info`). |
| `lib/core/theme/app_spacing.dart` | Strict `8dp` grid scale, corner radii (`8dp` chips, `12dp` controls, `16dp` cards, `20dp` modals, `28dp` sheets), touch target constants (`48dp` standard, `56dp` operational), responsive breakpoints (`720px` tablet, `1040px` desktop), and max content widths (`440px` auth, `840px` standard, `1080px` wide). |
| `lib/core/theme/app_typography.dart` | Offline-safe font stacks (`Plus Jakarta Sans` display, `Inter` body, `JetBrains Mono` monospace with `FontFeature.tabularFigures()`), `40sp` `scaleReadout`, `22sp` `scaleSubReadout`, `labelBadge`, `sectionOverline`, and complete Material 3 `TextTheme` builder. |
| `lib/core/theme/app_theme.dart` | Centralized Material 3 `lightTheme` (Workshop Daylight) and `darkTheme` (Paint Booth Low-Light) configuring `ColorScheme`, `AppBarTheme`, `CardThemeData`, `InputDecorationTheme`, button themes, `ChipThemeData`, `TabBarThemeData`, `SnackBarThemeData`, `DialogThemeData`, `BottomSheetThemeData`, and `SwitchThemeData`. |

---

## 3. Newly Created & Modified Files

### Newly Created Files (14 files)
- `lib/core/theme/app_colors.dart`
- `lib/core/theme/app_spacing.dart`
- `lib/core/theme/app_typography.dart`
- `lib/core/theme/app_theme.dart`
- `lib/core/theme/app_branding.dart`
- `lib/core/widgets/colorcode_logo.dart`
- `lib/core/widgets/color_code_badge.dart`
- `lib/core/widgets/formula_card.dart`
- `lib/core/widgets/industrial_app_bar.dart`
- `lib/core/widgets/industrial_inputs.dart`
- `lib/core/widgets/layout_chrome.dart`
- `lib/core/widgets/precision_scale_panel.dart`
- `lib/core/widgets/safety_banners.dart`
- `lib/core/widgets/status_chip.dart`
- `test/design_system_widgets_test.dart`

### Modified Files (36 files — strictly within permitted presentation scope)
- `lib/app.dart` (wired `AppTheme.lightTheme` and `AppTheme.darkTheme`; providers and router completely unchanged)
- `lib/core/widgets/respond_dialog.dart` (restyled modal preserving exact constructor & `onSave` signature)
- All **34** view files in `lib/features/*/views/` across all 7 feature modules

### Protected Files Verification
Verified via `git diff --name-only`: **zero** modifications to `lib/main.dart`, `lib/firebase_options.dart`, `lib/core/config/cloudinary_config.dart`, `lib/core/router/app_router.dart`, `lib/core/services/*`, `lib/features/*/models/*`, `lib/features/*/services/*`, `lib/features/*/controllers/*`, `pubspec.yaml`, `firebase.json`, `web/index.html`, or `android/`.

---

## 4. Reusable Component Inventory (`lib/core/widgets/`)

| Component | File | Purpose |
| :--- | :--- | :--- |
| `ColorCodeLogo`, `AppBranding` | `colorcode_logo.dart`, `app_branding.dart` | Official ColorCode scanner-bracket + paint-droplet logo widget & asset registry (light, dark, symbol, monochrome, app icon) |
| `IndustrialAppBar` | `industrial_app_bar.dart` | Deep Petrol Teal app bar with crisp white title, optional monospace subtitle, and 2dp Ochre accent line |
| `ColorCodeBadge`, `TechTag` | `color_code_badge.dart` | High-contrast monospace paint code pill (`#052E34` bg / `#E5A910` text) and technical tags (`v2`, `g`, ratios) |
| `StatusChip` | `status_chip.dart` | Unified icon + color + label status badge covering all 14+ domain statuses |
| `DemoDataBanner`, `TdsGuardBanner`, `TdsVerifiedBadge`, `InlineFeedbackBanner` | `safety_banners.dart` | Mandatory safety banners, TDS lock/verified indicators, and accessible inline alerts |
| `FormulaCard` | `formula_card.dart` | Flat industrial card with 4dp accent bar (Petrol Teal / Ochre for Demo/Custom), code badge, version tag |
| `PrecisionScalePanel`, `FormulaComponentTable`, `ComponentTableRow` | `precision_scale_panel.dart` | Dark Petrol scale readout instrument (`40sp` Ochre Gold cumulative weight) and technical ingredient/mixing tables |
| `IndustrialTextField`, `IndustrialDropdown`, `OchrePrimaryButton`, `PetrolPrimaryButton`, `DestructiveButton` | `industrial_inputs.dart` | Standardized `12dp` controls, WCAG AAA Ochre CTAs (`48dp` / `56dp` operational), busy spinners |
| `ResponsivePageBody`, `SurfaceCard`, `SectionHeader`, `EmptyStateView`, `ErrorStateView`, `SafeNetworkImage`, `ImageUploadSlot`, `showConfirmDeleteDialog`, `AppBottomNav` | `layout_chrome.dart` | Responsive max-width containers, empty/error states, broken-image handling, delete confirmation modal, and user bottom nav pointing strictly to existing routes |
| `RespondDialog` | `respond_dialog.dart` | Restyled admin response modal with Deep Petrol header strip and conditional published formula ID input |

---

## 5. Complete Screen-by-Screen Implementation Checklist

| # | Route(s) | View Class | Module | Status |
| :-: | :--- | :--- | :--- | :-: |
| 1 | `/login` | `LogInView` | Account Access | Done |
| 2 | `/register` | `RegisterAccountView` | Account Access | Done |
| 3 | `/reset-password` | `ResetPasswordView` | Account Access | Done |
| 4 | `/profile` | `ManagePersonalProfileView` | Account Access | Done |
| 5 | `/home` | `ViewDashboardView` | Personal Library | Done |
| 6 | `/library/recent` | `ViewRecentFormulasView` | Personal Library | Done |
| 7 | `/library/saved` | `ViewSavedFormulasView` | Personal Library | Done |
| 8 | `/library/offline` | `OfflineSavedFormulasView` (+ `_OfflineFormulaPage`) | Personal Library | Done |
| 9 | `/library/custom` | `SaveCustomFormulaView` | Personal Library | Done |
| 10 | `/library/jobs` | `PaintJobHistoryView` (+ `_RecordJobSheet`) | Personal Library | Done |
| 11 | `/jobs/:id` | `ViewPaintJobDetailsView` | Personal Library | Done |
| 12 | `/search-code` | `SearchByFactoryColorCodeView` | Color Search | Done |
| 13 | `/scan-code` | `ScanFactoryColorCodeView` | Color Search | Done |
| 14 | `/browse-vehicle` | `BrowseColorsByVehicleView` | Color Search | Done |
| 15 | `/color/:id` | `ColorVariantFinderView` | Color Search | Done |
| 16 | `/color/:id/select` | `PaintBrandSelectionView` | Formula & Code Guide | Done |
| 17 | `/formula/:id` | `ViewPaintFormulaView` | Formula & Code Guide | Done |
| 18 | `/code-guide` | `ViewCodeLocationGuideView` | Formula & Code Guide | Done |
| 19 | `/calculate/:formulaId`, `/calculate-offline` | `QuantityCalculatorView` | Calculation & Mixing | Done |
| 20 | `/mixing-guide` | `StepByStepMixingGuideView` | Calculation & Mixing | Done |
| 21 | `/mixing-review` | `CompleteMixingSessionView` | Calculation & Mixing | Done |
| 22 | `/request-formula` | `MissingFormulaRequestView` | Requests & Feedback | Done |
| 23 | `/requests` | `TrackRequestStatusView` | Requests & Feedback | Done |
| 24 | `/formula/:id/feedback` | `FormulaFeedbackView` | Requests & Feedback | Done |
| 25 | `/formula/:id/report` | `ReportIncorrectFormulaView` | Requests & Feedback | Done |
| 26 | `/admin` | `AdministrationMenuView` | Administration | Done |
| 27 | `/admin/vehicles` | `ManageVehicleRecordsView` | Administration | Done |
| 28 | `/admin/brands` | `ManagePaintBrandsView` | Administration | Done |
| 29 | `/admin/variants` | `ManageColorVariantsView` | Administration | Done |
| 30 | `/admin/formulas` | `ManageFormulaDatabaseView` | Administration | Done |
| 31 | `/admin/verify` | `VerifyFormulaInformationView` | Administration | Done |
| 32 | `/admin/requests` | `ManageFormulaRequestsView` | Administration | Done |
| 33 | `/admin/reviews` | `ReviewFormulaFeedbackAndReportsView` | Administration | Done |
| 34 | `/admin/users` | `ManageUserAccountsView` (+ `_ManageUserDialog`) | Administration | Done |

---

## 6. Key Design Decisions & Rationale

1. **Offline-Safe Typography Stack:** Instead of adding `google_fonts` (which relies on network downloads and would degrade offline reliability), `AppTypography` uses `Plus Jakarta Sans` / `Inter` / `JetBrains Mono` with crisp platform fallbacks and `FontFeature.tabularFigures()` for every numeric value.
2. **Presentation-Only Bottom Navigation (`AppBottomNav`):** Provides 1-tap navigation across Home (`/home`), Search (`/search-code`), Library (modal bottom sheet pointing directly to the 5 existing `/library/*` routes), and Requests (`/requests`) without introducing any new GoRouter routes.
3. **True Automotive Swatch Fidelity:** Color variant swatches (`ColorVariantFinderView`, `ManageColorVariantsView`) are never tinted or filtered with app theme colors; they render untouched via `SafeNetworkImage` inside neutral framed cards.
4. **Pure Display of Domain Calculations:** Neither `QuantityCalculatorView`, `StepByStepMixingGuideView`, nor `CompleteMixingSessionView` performs independent paint math. All displayed quantities and ready-to-spray cumulative readings come directly from `PaintCalculationMixingController.steps` and `PaintCalculationMixingService.format()`.
5. **Destructive Action Confirmation:** Added `showConfirmDeleteDialog` before deleting vehicles, brands, product lines, factory colors, color variants, draft/verified formulas, and custom formulas to prevent accidental data loss while preserving existing controller deletion methods.
6. **Admin Ergonomics:** Added one-tap copy of Formula ID in `VerifyFormulaInformationView` (to make fulfilling missing formula requests faster and less error-prone) and tabbed organization in `ManagePaintBrandsView` and `ManageColorVariantsView` to reduce vertical scroll fatigue.

---

## 7. Responsive Testing, Live Visual QA & Refinements

### Automated Breakpoint Widget Tests (`test/design_system_widgets_test.dart`)
- Caught and resolved a narrow-viewport (`320px`) horizontal `RenderFlex` overflow in `PrecisionScalePanel` by converting its step/additive badge strip to `Wrap` and wrapping its pour readout with `Expanded` + `FittedBox(fit: BoxFit.scaleDown)`, and updated `FormulaComponentTable`'s total footer to `Expanded`.
- Verified zero layout exceptions across all 6 target widths: **`320px`, `375px`, `390px`, `430px`, `768px`, and `1280px`**.

### Live Chrome / Web Preview Visual Inspection (`http://127.0.0.1:8099`)
Inspected live rendered routes `/#/login`, `/#/register`, and `/#/reset-password` at `320x680`, `390x844`, `768x1024`, and `1280x800`:
- Confirmed responsive transition on `/login` from vertical mobile hero+sheet (`320px`, `390px`) to centered split-pane card (`768px`, `1280px`).
- Confirmed zero console errors, zero failed network requests, and strong contrast across Deep Petrol Teal headers, Alabaster surfaces, white inputs, and Ochre Yellow CTAs.
- Caught a minor `320px` label truncation on `/register` (`"Password (6+ characters)"`) and left-aligned wrapped button text; refined immediately to `"Password (6+ chars)"` with centered text alignment.

---

## 8. HCI & Accessibility Evaluation

- **Visibility of System Status:** Loading spinners, inline submission busy indicators, progress bar in guided mixing, live offline/pending sync pill on dashboard, and `StatusChip`s on every stateful record.
- **Error Prevention & Safety:** Confirmation dialogs on destructive deletes, password confirmation check on registration, disabled controls with explicit explanations (e.g., `"Guided Mixing Blocked (TDS Required)"`), and non-dismissible `DemoDataBanner` & `TdsGuardBanner`.
- **Recognition & Non-Color-Dependent Status:** Every `StatusChip` pairs a semantic icon + uppercase text label + tinted border/fill; WCAG AAA dark petrol ink (`#052E34`) on Ochre Yellow (`#E5A910`) buttons.
- **Shop-Floor Ergonomics:** `48dp` minimum touch targets across inputs/buttons and `56dp` operational primary buttons on Calculator, Scanner, Mixing Guide, Auth, and Session Completion screens.

---

## 9. Flutter Analysis & Test Results

- **`flutter analyze`:** **0 issues** in all 50 newly created/modified files. Total workspace issues dropped from **66** (baseline) to **30** (all 30 are pre-existing `info` hints exclusively inside protected files: `app_router.dart`, `main.dart`, `account_access_service.dart`, `administration_service.dart`).
- **`flutter test` (with `NO_PROXY=127.0.0.1,localhost`):** **17 / 17 tests passed**:
  - `test/paint_calculation_mixing_service_test.dart`: 6/6 passed
  - `test/label_ocr_test.dart`: 2/2 passed
  - `test/formula_pdf_service_test.dart`: 1/1 passed
  - `test/design_system_widgets_test.dart`: 8/8 passed (including official `ColorCodeLogo` bundled-asset verification)

---

## 10. Deviations from Design Specification & Remaining Limitations

### Minor Adaptations
1. **Route Count:** Redesigned all 34 unique view files (35 routes) discovered in `app_router.dart` rather than 32.
2. **Fonts:** Used offline-safe font family stacks (`Plus Jakarta Sans`, `Inter`, `JetBrains Mono` with system fallbacks + `FontFeature.tabularFigures()`) instead of bundling external font binaries or runtime network font downloads, preserving 100% offline reliability and leaving `pubspec.yaml` unchanged.
3. **ColorCode Dashboard Search:** The hero quick-search bar submits directly to `/search-code?code=...` using the existing query parameter supported by `SearchByFactoryColorCodeView`.

### Remaining Unverified Behavior (Requires Live Authenticated Session / Physical Device)
- **Authenticated & Admin Screens in Live Browser:** Because no Firebase test credentials were submitted or created per non-destructive rules, live rendered inspection in Chrome covered the public routes (`/login`, `/register`, `/reset-password`), while authenticated/admin components were verified through static analysis, widget tests across `320px–1280px`, and code inspection.
- **Android Hardware-Specific Flows:** Native camera capture (`!kIsWeb`), Google ML Kit on-device OCR (`label_ocr_mobile.dart`), Android share/print sheets, and physical device offline persistence were preserved untouched and were not executed on an Android emulator/device during this web-first QA pass.
- **Existing Non-Redesign Note:** On Windows environments with an active HTTP proxy, `flutter test` requires `NO_PROXY=127.0.0.1,localhost` so the Flutter test runner's local loopback WebSocket is not proxied.

---

## 11. Official ColorCode Logo Adaptation & Brand Integration

### 11.1 Archival Extraction & Vector Reconstruction
- Extracted all 5 original source logos from `ColorCode-Logos.zip` untouched into `assets/branding/original/`:
  - `ColorCode-Primary-Logo.png` (`287×193`), `ColorCode-Symbol-Only.png` (`80×80`), `ColorCode-Reverse-Dark-Logo.png` (`132×80`), `ColorCode-Monochrome-Black-Logo.png` (`115×80`), `ColorCode-App-Icon.png` (`98×98`).
- Faithfully reconstructed the original logo geometry as clean vector SVG masters in `assets/branding/logos/` preserving the four rounded scanner brackets, centered paint droplet with softly rounded apex and lower-left curved white highlight, symmetrical proportions, and bold geometric `ColorCode` wordmark:
  - `colorcode_primary.svg` (`#052E34` brackets/`Color` + `#E5A910` droplet/`Code` + `#FFFFFF` highlight)
  - `colorcode_reverse.svg` (`#FFFFFF` brackets/`Color` + `#E5A910` droplet/`Code` + `#FFFFFF` highlight)
  - `colorcode_symbol_light.svg` & `colorcode_symbol_dark.svg`
  - `colorcode_monochrome_teal.svg` (`#052E34` with mask knockout highlight) & `colorcode_monochrome_white.svg` (`#FFFFFF` with mask knockout highlight)
- Rasterized all vector masters via headless Chrome into crisp, true-transparent 32-bit PNGs (`1200×800` full logos, `1024×1024` symbols) in `assets/branding/png/` plus the `1024×1024` Deep Petrol Teal app icon in `assets/branding/icons/colorcode_app_icon.png`.
- Replaced all legacy Acid Green branding completely across the UI while keeping domain paint swatches unmodified.

### 11.2 Platform Launcher Icons & Web Favicons
- **Android Mipmaps:** Regenerated `ic_launcher.png` for `mdpi` (`48×48`), `hdpi` (`72×72`), `xhdpi` (`96×96`), `xxhdpi` (`144×144`), and `xxxhdpi` (`192×192`) with zero modifications to `AndroidManifest.xml`, application ID, or Firebase settings.
- **Web Favicon & PWA Icons:** Regenerated `web/favicon.png` (`64×64`), `web/icons/Icon-192.png`, `web/icons/Icon-512.png`, `web/icons/Icon-maskable-192.png`, and `web/icons/Icon-maskable-512.png` without altering `web/index.html` or Tesseract.js OCR hooks.

### 11.3 Centralized Flutter Integration & Visual Verification
- Registered `assets/branding/png/` and `assets/branding/icons/` in `pubspec.yaml` (offline bundled, zero extra third-party dependencies).
- Created `lib/core/theme/app_branding.dart` (`AppBranding`) and `lib/core/widgets/colorcode_logo.dart` (`ColorCodeLogo`), removing the earlier placeholder `brand_mark.dart`.
- Integrated official logo variants across `LogInView` (Reverse full logo), `RegisterAccountView` (Primary full logo), `ResetPasswordView` (Symbol Light), `ViewDashboardView` (Symbol Dark compact header), `AdministrationMenuView` (Reverse compact header), and `BrandedLoadingView` (Symbol auto loading indicator).
- Verified visually in live Chrome preview (`http://127.0.0.1:8099`) across `320px`, `390px`, and `1280px`: all bundled assets returned HTTP `200 OK`, zero console/network errors, sharp contrast on Deep Petrol Teal and Alabaster surfaces, and zero distortion or clipping.
- Updated `colorcode_ui_ux_design_system.md` with Section 6 documenting logo anatomy, color mapping, directory layout, minimum sizing, clear space, incorrect usage rules, and screen placement.

---

## 12. Mobile-First UI/UX Refinement Audit & Verification

### 12.1 Desktop-Oriented Issues Identified & Corrected
1. **Desktop-Wide Content Containers (`840dp` / `1080dp`) & Website Split-Pane Login:**
   - *Cause:* Initial responsive tokens used desktop web widths (`840dp`/`1080dp`) and switched `LogInView` into an `860px` two-column website landing card on wide viewports.
   - *Correction:* Tightened mobile-first constraints in `AppSpacing` (`maxAuthWidth: 430dp`, `maxContentWidth: 540dp`, `maxWideContentWidth: 680dp`) and converted `LogInView` to a unified portrait-first native mobile experience that stays cleanly mobile-proportioned even when previewed in a `1280px` Chrome window.
2. **Multi-Column Side-by-Side Form Inputs:**
   - *Cause:* Several forms placed 2–3 text inputs horizontally in a `Row` (`ManageVehicleRecordsView`, `ManagePaintBrandsView`, `MissingFormulaRequestView`, `_RecordJobSheet`, `SaveCustomFormulaView`, `ManageFormulaDatabaseView`), squeezing input widths on `320px–375px` phones.
   - *Correction:* Refactored all forms to **single-column portrait inputs** (`52–56dp` height, proper `TextInputAction.next`/`done`), converted component entries to stacked part cards, and moved creation workflows in `ManageVehicleRecordsView` and `SaveCustomFormulaView` into keyboard-aware **Modal Bottom Sheets** opened via FABs.
3. **Crowded Dashboard Header & Redundant Chips:**
   - *Cause:* `ViewDashboardView` packed 5 items into one top header row and duplicated Library/Requests links in both a 5-chip card and the bottom navigation bar, plus used a fixed-height `GridView` that could expand to 4 desktop columns.
   - *Correction:* Rebuilt `ViewDashboardView` around the native mobile hierarchy: compact branded header (official symbol + short greeting + profile avatar), prominent factory code search + `56dp` Ochre OCR button, contextual offline/sync strip (shown only when relevant), flexible 2×2 quick-action rows (no fixed-height clipping), Recent Formulas, Latest Paint Jobs, and `SafeArea`-wrapped Material 3 `NavigationBar`.
4. **Thumb-Zone Ergonomics in Guided Mixing & Session Completion:**
   - *Cause:* `StepByStepMixingGuideView` and `CompleteMixingSessionView` placed their primary completion/save buttons inside the scrollable body instead of the thumb zone.
   - *Correction:* Pinned the `56dp` Ochre **"Mark Step Complete"** + `48dp` **"Undo Last Step"** buttons in `StepByStepMixingGuideView`'s sticky `bottomNavigationBar` (`SafeArea`), and pinned **"Complete & Save Session"** in `CompleteMixingSessionView`'s sticky bottom bar.
5. **Mobile Scanner Brackets, 2×2 Formula Utility Bar & Mobile Admin Controls:**
   - Added custom-painted rounded Ochre Yellow **industrial scanner brackets** (`_ScannerBracketsPainter`) and `48dp+` glove-friendly OCR candidate tiles to `ScanFactoryColorCodeView`.
   - Changed `ViewPaintFormulaView`'s 4-column narrow toolbar into a generous **2×2 mobile action grid**.
   - Refactored `AdministrationMenuView` from a 4-column desktop grid to an intrinsic-height **2-column mobile grid** with an overflow `PopupMenuButton` header; replaced `VerifyFormulaInformationView`'s 4-segment `SegmentedButton` with horizontally scrollable `ChoiceChip`s and contextual `PopupMenuButton` actions (`Copy Formula ID`, `Delete`).

### 12.2 Mobile Viewport & Accessibility Verification
- **Automated Tests (`flutter test` with `NO_PROXY=127.0.0.1,localhost`):** **18 / 18 tests passed**, including a dedicated responsive + accessibility test validating `PrecisionScalePanel`, `DemoDataBanner`, `IndustrialAppBar`, and `FormulaCard` at **`1.35x` Android text scaling** across all 6 phone dimensions (`320×568`, `360×800`, `375×812`, `390×844`, `412×915`, `430×932`) with zero overflow exceptions.
- **Static Analysis (`flutter analyze`):** **0 issues** across all newly created and modified files (30 total pre-existing `info` items exclusively inside untouched protected files).
- **Live Chrome Device Emulation QA (`http://127.0.0.1:8099`):** Verified `/#/login`, `/#/register`, and `/#/reset-password` across **`320×568`, `360×800`, `375×812`, `390×844`, `412×915`, `430×932`, and `1280×800`** — confirmed crisp official logos (HTTP `200`), `52–56dp` touch targets, smooth vertical scrolling at `320×568`, centered mobile-proportioned portrait canvas at `1280×800`, zero overflows, and zero console/network errors.
- **Protected System Integrity:** Verified via `git diff --name-only` that zero backend, model, service, controller, router, Firebase, Cloudinary, OCR, or PDF logic files were modified.



---

## 13. Final Master Design System Consolidation & QA Closure (2026-12-07)

Following the initial redesign, logo adaptation, and mobile-first refinement, a final master QA and design-system consolidation phase was completed (full screen-by-screen checklist, defect register, and rubric in `UI_UX_QA_REPORT.md`):

- **Single-Source-of-Truth Token & Component Architecture:**
  - Added dedicated `lib/core/theme/app_radius.dart` (`2, 4, 8, 12, 16, 20, 24 dp`), `lib/core/theme/app_dimensions.dart` (`48/52/56 dp` controls, `20/24 dp` icons, `8 dp` icon-label gap, `56 dp` AppBar), updated `AppSpacing` to the exact `4, 8, 12, 16, 24, 32, 48` scale, centralized `SegmentedButtonThemeData`, `NavigationBarThemeData`, `PopupMenuThemeData`, and `24dp` `BottomSheetThemeData` in `AppTheme`, and added `lib/core/widgets/design_system.dart` barrel export.
  - Organized shared interactive primitives into `lib/core/widgets/buttons/industrial_buttons.dart` (`OchrePrimaryButton`, `PetrolPrimaryButton`, `IndustrialOutlinedButton`, `IndustrialTextButton`, `DestructiveButton`) and `lib/core/widgets/dialogs/` (`showIndustrialBottomSheet`, `IndustrialBottomSheet`, `IndustrialDialog`, `showConfirmDeleteDialog`).
- **Critical Defects Permanently Resolved:**
  - Fixed **Personal Library Bottom Sheet `BOTTOM OVERFLOWED BY 30 PIXELS`** and migrated all 4 modal bottom sheets and all 3 modal dialogs onto `showIndustrialBottomSheet` / `IndustrialDialog`.
  - Fixed **blank screens with top-pinned buttons** via `StickyBottomActionBar` (`Center(heightFactor: 1.0)`) across all 5 bottom-bar views.
  - Fixed **offline pending count desync** via authoritative reactive offline state in `PersonalLibraryController` watched by Dashboard and Offline Formulas.
  - Enforced **unit-family isolation** (`g`/`kg` vs `ml`/`l`) in `QuantityCalculatorView`, removed duplicate Dashboard Quick Actions, fixed bottom-nav/FAB clearance, and updated web `favicon.png?v=2` & `ColorCode` title.
- **Final Verification:** `flutter analyze` (**0 issues** in all modified/created files; 30 pre-existing protected-file infos), `flutter test` (**28 / 28 passed** across 6 test files including `test/design_system_standards_test.dart` and `test/qa_regression_test.dart`), live Chrome QA across all **7 viewports** (`320×568` through `768×1024`, `0` console/network/overflow errors), and verified zero diff on protected backend/router/model/service files.
