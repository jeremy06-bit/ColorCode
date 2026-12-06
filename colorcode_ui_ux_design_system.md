# ColorCode (`colorcode_v2`) — Flutter UI/UX Redesign & Design System Specification

**Target Architecture:** Existing Flutter (Dart `^3.14.0`, Material 3) + Provider + GoRouter + Firebase + Cloudinary  
**Design Direction:** *Industrial Precision Meets Modern Atelier* — Deep Petrol Teal, Warm Ochre Yellow, and Crisp Alabaster White  
**Scope:** **UI/UX Presentation Layer Only** (Zero backend, database, routing, or business-logic modifications)

---

## 1. Strict Non-Destructive Redesign Rules

> **CRITICAL DIRECTIVE FOR DEVELOPERS & AI CODING TOOLS:**  
> The backend, database schema, authentication, offline outbox, OCR pipeline, PDF generator, and state controllers are **already complete and connected**. Do **NOT** reconfigure or alter them.

1. **DO NOT MODIFY:**
   - `lib/main.dart`, `lib/firebase_options.dart`, `lib/core/config/cloudinary_config.dart`
   - Any file inside `*/services/` or `*/models/`
   - Any business logic, Firestore queries, or `ChangeNotifier` state methods inside `*/controllers/`
   - Any route paths, path parameters, query parameters, or redirect guards in `lib/core/router/app_router.dart`
2. **ONLY CREATE OR MODIFY:**
   - **New Theme Layer:** `lib/core/theme/app_colors.dart`, `lib/core/theme/app_typography.dart`, `lib/core/theme/app_theme.dart`
   - **Shared UI Components:** `lib/core/widgets/*` (including restyling `respond_dialog.dart`)
   - **Theme Wiring:** Update `theme:` (and optional `darkTheme:`) in `lib/app.dart` (replacing the `Colors.deepOrange` seed)
   - **Presentation Layer:** Update only the `build()` methods, widget trees, layouts, and visual styling inside the 32 view files in `lib/features/*/views/`

---

## 2. Visual Identity & Color Palette

Derived directly from the reference aesthetic—balancing **deep industrial petrol teal** (authority, precision, workshop depth), **warm ochre/mustard yellow** (high-visibility CTAs, active scale targets, brass accents), and **crisp alabaster/warm white** (clean daylight legibility, formula clarity).

### 2.1 Core Brand Palette

| Token Name | Hex Code | Role & Visual Reference |
| :--- | :--- | :--- |
| `petrolDeep` | `#052E34` | Deepest structural teal (AppBars, Dark Mode canvas, Scale Readout cards, Navigation rails) |
| `petrolPrimary` | `#0A4D56` | Primary brand teal (Headers, active tabs, primary badges, icon containers) |
| `petrolMid` | `#126A75` | Secondary interactive teal (Hover states, secondary buttons, tonal surfaces) |
| `petrolTint` | `#E4F1F3` | Soft teal tint (Selected chips, subtle card highlights, filter pills) |
| `ochreAccent` | `#E5A910` | Primary high-contrast CTA & active highlight (Start Mixing, Scan Code, active step indicator) |
| `ochreHover` | `#C99108` | Pressed/deep gold state (Borders on gold badges, active brass accents) |
| `ochreSoft` | `#FDF4D7` | Soft warm yellow surface (Subtle callouts, active row tint, highlights) |
| `alabasterCanvas` | `#F7F6F2` | Primary Light Mode scaffold background (Warm, glare-free white inspired by the textured rug) |
| `pureWhite` | `#FFFFFF` | Elevated cards, input fields, modal sheets, formula tables |
| `warmBorder` | `#E2E0D8` | Hairline industrial dividers, card outlines, table gridlines |
| `inkPrimary` | `#122023` | Primary body text (Deep teal-charcoal for softer contrast than pure black) |
| `inkSecondary` | `#53666A` | Secondary labels, subtitles, metadata, timestamps |

### 2.2 Semantic & Safety Colors

| Semantic Role | Hex Code | Container Tint | Usage in ColorCode |
| :--- | :--- | :--- | :--- |
| **Demo Warning** | `#B45309` | `#FEF3C7` | `isDemo == true` banners across Formula View, Calculator, Offline View |
| **Success / Verified** | `#15803D` | `#DCFCE7` | `verified` / `published` badges, completed mixing steps, synced outbox |
| **Error / Destructive** | `#B91C1C` | `#FEE2E2` | `suspended` / `deleted` users, unit-family errors, TDS block guard, delete actions |
| **Info / Offline** | `#0369A1` | `#E0F2FE` | 24h offline download countdown, queued outbox status |

### 2.3 Material 3 `ColorScheme` Mapping (`lib/core/theme/app_theme.dart`)

- **Light Mode (Default — Workshop Daylight):**
  - `primary`: `#0A4D56` (`onPrimary`: `#FFFFFF`)
  - `primaryContainer`: `#E4F1F3` (`onPrimaryContainer`: `#052E34`)
  - `secondary`: `#E5A910` (`onSecondary`: `#052E34` — **dark petrol text on yellow for WCAG AAA contrast**)
  - `secondaryContainer`: `#FDF4D7` (`onSecondaryContainer`: `#4A3400`)
  - `surface`: `#F7F6F2` (`onSurface`: `#122023`)
  - `surfaceContainerLowest`: `#FFFFFF` (Cards & Inputs)
  - `outlineVariant`: `#E2E0D8`
- **Dark Mode (Optional — Paint Booth Low-Light):**
  - `surface`: `#041E22` (`onSurface`: `#F4F6F6`)
  - `surfaceContainer`: `#082D33` (Cards)
  - `primary`: `#1E8A96` (`onPrimary`: `#041E22`)
  - `secondary`: `#F2BE22` (`onSecondary`: `#052E34`)

---

## 3. Typography, Spacing & Tactile Ergonomics

Automotive painters often use this app in bright spray booths or dim mixing rooms, sometimes with nitrile gloves. Legibility and oversized touch targets are non-negotiable.

### 3.1 Font Pairing & Tabular Numerals
- **Display & UI Headings:** `Plus Jakarta Sans` (or `Space Grotesk`) — geometric, clean, industrial feel.
- **Body & Controls:** `Inter` — high x-height for crisp mobile readability.
- **Data, Codes & Scale Weights:** `JetBrains Mono` (or `Roboto Mono`) with `fontFeatures: [FontFeature.tabularFigures()]`.
  - **Mandatory for:** Factory Color Codes (`1G3`, `NH-731P`), Component Weights (`62.5 g`), Cumulative Scale Readings (`148.2 g`), Ratios (`1:0.5`), and Version Numbers (`v2`).

### 3.2 Type Scale

| Style | Font | Size / Weight | Usage |
| :--- | :--- | :--- | :--- |
| `scaleReadout` | Mono | `40sp / Bold` | Live cumulative target weight in `StepByStepMixingGuideView` |
| `headlineLarge` | Display | `24sp / Bold` | Screen hero titles, color code headers |
| `titleLarge` | Display | `18sp / SemiBold` | Section headers, card titles, modal headers |
| `titleMedium` | UI | `15sp / SemiBold` | List item titles, component names |
| `bodyMedium` | UI | `14sp / Regular` | Descriptions, notes, admin responses |
| `labelBadge` | Mono | `12sp / Bold` | Status pills, color code chips, unit tags |

### 3.3 Spacing, Radii & Shop-Floor Ergonomics
- **Grid:** Strict `8dp` base unit (`8`, `12`, `16`, `24`, `32`).
- **Corner Radii:**
  - Cards & Containers: `16dp` with `1dp` `#E2E0D8` border (flat, crisp industrial aesthetic instead of heavy drop shadows).
  - Primary Buttons & Text Fields: `12dp`.
  - Badges & Chips: `8dp` (squared-pill industrial tag look).
- **Touch Targets:** Minimum `48dp` height for standard inputs; **`56dp` height** for primary actions in Mixing Guide, Calculator, and Scanner.

---

## 4. Shared Core UI Component Library (`lib/core/widgets/`)

Create these reusable widgets to guarantee 100% visual consistency across all 32 screens:

1. **`IndustrialAppBar`**:
   - Deep Petrol Teal (`#052E34`) background with crisp white title, subtle bottom ochre accent line (`2dp`, optional on hero screens), and clean back/action icons.
2. **`ColorCodeBadge`**:
   - High-contrast monospace pill (`#052E34` background, `#E5A910` or `#FFFFFF` text) displaying the uppercase factory color code (e.g., `LY9T`).
3. **`FormulaCard`**:
   - White (`#FFFFFF`) card with `1dp` warm border, left vertical accent bar (`4dp` Petrol Teal for standard, Ochre Yellow for Demo/Custom), `ColorCodeBadge`, Brand/Line subtitle, Version tag, and quick action chevron.
4. **`DemoDataBanner`**:
   - Full-width rounded banner (`#FEF3C7` fill, `#B45309` left border + warning icon) stating *"DEMO DATA ONLY — Not for real paint mixing."*
5. **`TdsGuardBanner`**:
   - High-visibility error/lock banner (`#FEE2E2` fill, `#B91C1C` border) explaining why guided mixing is blocked when `blockReason != null`.
6. **`PrecisionScalePanel`**:
   - Dark Petrol Teal (`#052E34`) elevated card used in Calculator & Mixing Guide. Displays **Add Amount** in crisp white and **Cumulative Scale Target** in oversized `#E5A910` Ochre Gold monospace digits.
7. **`StatusChip`**:
   - Unified color-coded badge for `draft`, `verified`, `published`, `Pending`, `Under Review`, `Approved`, `Rejected`, `Completed`, `Open`, `Resolved`, `Dismissed`, `active`, `suspended`, `deleted`.
8. **`IndustrialTextField` & `IndustrialDropdown`**:
   - Pure white fill, `12dp` radius, `#E2E0D8` resting border, `#0A4D56` focused border (`2dp`), clear prefix icons.
9. **`EmptyStateView`**:
   - Centered petrol-tinted icon circle (`64dp`), concise title, helpful subtitle, and an Ochre Yellow primary action button.
10. **`RespondDialog` (Restyle `lib/core/widgets/respond_dialog.dart`)**:
    - Rounded `20dp` modal with Deep Petrol header strip, clean status dropdown, multi-line response box, and Ochre Yellow submit button.

---

## 5. Complete 32-Screen UI/UX Blueprint

### 5.1 Module 1: Account Access (`lib/features/account_access/`)

| Route | View Class | UI/UX Layout & Visual Specification |
| :--- | :--- | :--- |
| `/login` | `LogInView` | **Split-tone Industrial Hero:** Top 35% is Deep Petrol Teal (`#052E34`) with the ColorCode geometric swatch logo and tagline in crisp white + ochre accent dot. Bottom 65% is a rounded-top (`28dp`) Alabaster sheet holding Email/Password `IndustrialTextField`s, a full-width **Ochre Yellow (`#E5A910`) "Sign In" button**, and subtle links for Reset Password & Register. If `blockedMessage != null`, render a prominent crimson alert card above the form. |
| `/register` | `RegisterAccountView` | Clean Alabaster scaffold with `IndustrialAppBar`. Card-wrapped form for Full Name, Email, Password, Confirm Password. Helper note explaining email verification. Full-width Petrol Teal primary CTA. |
| `/reset-password` | `ResetPasswordView` | Centered single-card layout with lock-reset icon in a Petrol Tint circle, email field, and Ochre Yellow "Send Reset Link" button. |
| `/profile` | `ManagePersonalProfileView` | **Profile Header Card:** Deep Petrol Teal banner with overlapping `88dp` circular avatar (with Ochre Yellow camera edit badge for Cloudinary upload), display name, role badge (`USER` / `ADMIN`), and email. Below: two clean white grouped cards—(1) *Personal Info & Verified Email Change* (with re-auth modal), and (2) *Account Actions* (outlined crimson Sign Out button). |

---

### 5.2 Module 2: Personal Library & Dashboard (`lib/features/personal_library/`)

| Route | View Class | UI/UX Layout & Visual Specification |
| :--- | :--- | :--- |
| `/home` | `ViewDashboardView` | **Command Center Layout:** Deep Petrol Teal curved header with greeting, user avatar (links to `/profile`), and a **Hero Quick-Search Bar** (tapping navigates to `/search-code`) paired with an **Ochre Yellow Camera/OCR Scan Button** (`/scan-code`).<br/>**2x2 Quick Action Grid:** Browse by Vehicle, Code Location Guide, Offline Mode (with live badge count), Request Formula.<br/>**Horizontal/Stacked Previews:** "Recent Formulas" (3 `FormulaCard`s + "See All") and "Latest Paint Jobs" (3 job summary tiles + "See All").<br/>**Bottom Navigation Bar** (or Persistent Quick Bar): Home, Search, Library, Requests. |
| `/library/recent` | `ViewRecentFormulasView` | Clean vertical list of up to 20 `FormulaCard`s with relative timestamps (`viewedAt`) and quick-tap to `/formula/:id`. |
| `/library/saved` | `ViewSavedFormulasView` | Bookmarked `FormulaCard`s with a subtle bookmark-remove icon button (with undo snackbar). |
| `/library/offline` | `OfflineSavedFormulasView` | **Top Status Card (Petrol Teal):** Toggle switch for *"Allow offline access on this device"*.<br/>**Outbox Sync Banner (Ochre Soft):** Displays pending offline records count + prominent Ochre Yellow **"Synchronize Offline Records"** button.<br/>**Downloaded List:** Cards showing formula details + a live **24h TTL countdown pill** (e.g., `Expires in 18h 20m`) and a direct "Calculate Offline" CTA. |
| `/library/custom` | `SaveCustomFormulaView` | Floating Ochre Yellow `+ New Custom Formula` button opening a clean creation sheet (Color Name, Unit segmented selector `g / kg / ml / l`, dynamic component rows, Cloudinary photo picker). Main body shows a 2-column or list view of saved custom formulas with photo thumbnails. |
| `/library/jobs` | `PaintJobHistoryView` | **Segmented Filter Bar** (`All` \| `Mixing` \| `Manual`) styled in Petrol Teal/White. Unified timeline list of jobs with type badge, color code, date, and synced-from-offline icon if applicable. Floating Ochre Yellow **"+ Log Manual Job"** button opening a polished bottom sheet with before/after photo upload slots. |
| `/jobs/:id` | `ViewPaintJobDetailsView` | **Job Snapshot Dossier:** Petrol Teal summary header (Color Code, Brand, Product Line, Version, Date). For `mixing` jobs: read-only precision table of steps (`Component | Added | Scale Read`). For `manual` jobs: side-by-side **Before / After** rounded photo cards (tappable for full-screen preview) + vehicle & notes card. |

---

### 5.3 Module 3: Color Search & Label OCR (`lib/features/color_search/`)

| Route | View Class | UI/UX Layout & Visual Specification |
| :--- | :--- | :--- |
| `/search-code` | `SearchByFactoryColorCodeView` | Sticky Petrol Teal search header with large monospace uppercase input field, clear button, and inline OCR camera shortcut. Results render as crisp white cards showing `ColorCodeBadge`, Factory Color Name, and arrow to `/color/:id`. |
| `/scan-code` | `ScanFactoryColorCodeView` | **Industrial Scanner UI:** Top dark-teal viewfinder/image preview frame with Ochre Yellow corner brackets. Dual action bar: **Camera Capture** (mobile) & **Gallery Pick**. Once OCR runs, display extracted candidates as large, tactile **Ochre-bordered `ActionChip`s** (monospace) that immediately launch `/search-code?code=...`. |
| `/browse-vehicle` | `BrowseColorsByVehicleView` | **3-Step Cascading Filter Card:** Clean numbered step indicators (`1. Make` → `2. Model` → `3. Year`) with `IndustrialDropdown`s. Below, matching factory colors populate dynamically as cards. |
| `/color/:id` | `ColorVariantFinderView` | **Color Hero Header:** Large `ColorCodeBadge` + Factory Color Name.<br/>**Swatch Carousel / Grid:** Visual variant cards showing Cloudinary swatch photos (or clean placeholder) + variant descriptions.<br/>**Published Formulas Section:** Clean list of available formulas + prominent Ochre Yellow **"Select Brand & Product Line"** button (`/color/:id/select`). |

---

### 5.4 Module 4: Formula & Code Guide (`lib/features/formula_code_guide/`)

| Route | View Class | UI/UX Layout & Visual Specification |
| :--- | :--- | :--- |
| `/color/:id/select` | `PaintBrandSelectionView` | Step-by-step cascading selector card (`Variant` → `Paint Brand` → `Product Line`) with live availability feedback. Bottom sticky Ochre Yellow CTA: **"Open Formula"**. |
| `/formula/:id` | `ViewPaintFormulaView` | **Formula Sheet Layout:**<br/>1. `DemoDataBanner` (if `isDemo == true`).<br/>2. **Metadata Header Card (Petrol Teal):** Color Code, Variant, Brand, Product Line, Version pill (`v1`), Source.<br/>3. **Action Strip:** Bookmark toggle, Offline Download button (disabled/badged if `!exportAllowed`), PDF Export, Print.<br/>4. **Component Table Card:** Crisp white table with alternating `#F7F6F2` rows, mixing order `#`, Component Name, and right-aligned monospace Amount + Unit, plus a bold Total footer row.<br/>5. **Sticky Bottom Bar:** Full-width **Ochre Yellow "Calculate & Mix Batch"** button (`/calculate/:id`) + secondary subtle links for Feedback & Report Issue. |
| `/code-guide` | `ViewCodeLocationGuideView` | Make selector dropdown at top. Below: clean white reference card displaying the manufacturer paint-plate location description and a zoomable diagram/photo of the vehicle plate location. |

---

### 5.5 Module 5: Paint Calculation & Mixing (`lib/features/paint_calculation_mixing/`)

| Route | View Class | UI/UX Layout & Visual Specification |
| :--- | :--- | :--- |
| `/calculate/:formulaId` & `/calculate-offline` | `QuantityCalculatorView` | **Precision Batch Calculator:**<br/>1. `DemoDataBanner` (if demo) & `TdsGuardBanner` (if `blockReason != null`).<br/>2. **Batch Input Card:** Large numeric monospace input for `baseAmount` + segmented unit toggle (restricted to valid unit family: `g/kg` or `ml/l`).<br/>3. **Live Scaled Breakdown Card:** Clean table showing Base Components, then a highlighted **Additives Section** (Reducer & Hardener with TDS ratios), showing both *Add Amount* and *Cumulative Scale Target*.<br/>4. **Bottom CTA:** Full-width `56dp` **Ochre Yellow "Start Guided Mixing"** button (disabled cleanly when `blockReason != null`). |
| `/mixing-guide` | `StepByStepMixingGuideView` | **High-Contrast Paint Booth Mode (Dark Petrol Teal Focus):**<br/>- Top linear progress bar in **Ochre Yellow** (`Step 3 of 7`).<br/>- Center **`PrecisionScalePanel`** (`#052E34` card): Component Name in large white text, Additive badge if applicable, *"Add:"* in crisp white, and **"SCALE SHOULD READ:"** in massive `40sp` Ochre Yellow monospace digits.<br/>- Subtle *"Tare scale to 0.0 before starting"* reminder chip.<br/>- Bottom oversized (`56dp`) **"Mark Step Complete"** Ochre Yellow button + subtle **"Undo Last Step"** text button. |
| `/mixing-review` | `CompleteMixingSessionView` | **Session Summary Card:** Green checkmark header, batch total, unit, and compact step summary. Multi-line `IndustrialTextField` for optional Mixing Notes. Full-width Petrol Teal **"Save Mixing Session"** button (with clear offline-queued feedback toast if timeout occurs). |

---

### 5.6 Module 6: Formula Requests & Feedback (`lib/features/formula_request_feedback/`)

| Route | View Class | UI/UX Layout & Visual Specification |
| :--- | :--- | :--- |
| `/request-formula` | `MissingFormulaRequestView` | Structured form card: Vehicle Make, Model, Year, optional Color Code (monospace), Preferred Brand, and Cloudinary photo dropzone. Full-width Ochre Yellow **"Submit Request"** button. |
| `/formula/:id/feedback` | `FormulaFeedbackView` | Context pill showing linked `formulaLabel` & `version`, multi-line feedback input, and Petrol Teal submit button. |
| `/formula/:id/report` | `ReportIncorrectFormulaView` | Linked formula context pill, selectable Issue Category chips (`Incorrect quantity`, `Missing component`, etc.), description box, optional evidence photo upload, and Crimson/Petrol submit button. |
| `/requests` | `TrackRequestStatusView` | **3-Tab Petrol Teal Bar:** `Requests` \| `Feedback` \| `Reports`. Each item is a clean white card with `StatusChip`, submission date, user summary, and—when present—a Petrol-tinted **Admin Response Callout Box**. Completed requests with `publishedFormulaId` show an inline **Ochre Yellow "Open Published Formula"** button. |

---

### 5.7 Module 7: Administration Console (`lib/features/administration/`)

| Route | View Class | UI/UX Layout & Visual Specification |
| :--- | :--- | :--- |
| `/admin` | `AdministrationMenuView` | **Executive Control Hub:** Deep Petrol Teal header (`ADMIN CONSOLE` badge + profile/logout). **2-Column Action Grid** of 8 crisp white cards with Petrol Tint icon badges, clear titles, and subtitles covering Vehicles, Brands & Lines, Colors & Variants, Formula Drafting, Verification Queue, Requests, Feedback/Reports, and User Accounts. |
| `/admin/vehicles` | `ManageVehicleRecordsView` | Collapsible/top "Add Vehicle" card (Make, Model, Year, Market) + searchable/grouped list of vehicles with subtle delete confirmation. |
| `/admin/brands` | `ManagePaintBrandsView` | Clean 2-section or expandable-brand layout: Paint Brands as Petrol-header cards containing nested Product Lines showing `Reducer Ratio`, `Hardener Ratio`, and a `TDS Verified` badge if `tdsSource` is present. |
| `/admin/variants` | `ManageColorVariantsView` | Split tabs or stacked sections for Factory Colors (with linked vehicle chips) and Color Variants (showing swatch thumbnail + Cloudinary upload button). |
| `/admin/formulas` | `ManageFormulaDatabaseView` | Structured authoring form: Cascading Color/Variant/Brand/Line selectors, Source input, `isDemo` & `exportAllowed` switches, and a dynamic **Component Builder Table** (Add/Remove rows with monospace amount inputs). |
| `/admin/verify` | `VerifyFormulaInformationView` | **Workflow Queue:** Filter chips (`All` \| `Draft` \| `Verified` \| `Published`). Each formula card displays its `StatusChip` and contextual action buttons: **Verify** (Petrol Teal) for drafts, **Publish** (Ochre Yellow) for verified formulas, and **Delete** (hidden/disabled for published formulas). |
| `/admin/requests` | `ManageFormulaRequestsView` | Moderation queue cards showing vehicle/color details, thumbnail photo, `StatusChip`, and a **"Respond"** button opening the restyled `RespondDialog` (including the `publishedFormulaId` input when completing). |
| `/admin/reviews` | `ReviewFormulaFeedbackAndReportsView` | 2-tab view (`Feedback` \| `Issue Reports`) with issue category pills, evidence photo previews, `StatusChip`s, and quick **"Respond"** triggers. |
| `/admin/users` | `ManageUserAccountsView` | Top search bar + status filter chips (`All` \| `Active` \| `Suspended` \| `Deleted`). User cards display avatar, name, email, role/status badges, and audit trail footer (`lastChangeReason`). Action menu triggers audited modals requiring a mandatory reason (self-suspend/remove visually disabled). |

---

## 6. Safe UI-Only Implementation Roadmap

Follow this exact sequence to apply the redesign cleanly without breaking any existing tests or Firebase/Provider wiring:

1. **Create Theme Foundation:**
   - Add `lib/core/theme/app_colors.dart`, `lib/core/theme/app_typography.dart`, and `lib/core/theme/app_theme.dart`.
   - Update `lib/app.dart` to use `AppTheme.light` (and `AppTheme.dark`).
2. **Build Shared Components:**
   - Create reusable widgets in `lib/core/widgets/` (`IndustrialAppBar`, `ColorCodeBadge`, `FormulaCard`, `DemoDataBanner`, `PrecisionScalePanel`, `StatusChip`, etc.) and restyle `respond_dialog.dart`.
3. **Redesign High-Traffic User Flows First:**
   - Auth screens (`/login`, `/register`, `/reset-password`, `/profile`)
   - Dashboard & Search (`/home`, `/search-code`, `/scan-code`, `/browse-vehicle`, `/color/:id`)
   - Formula, Calculator & Guided Mixing (`/formula/:id`, `/calculate/:formulaId`, `/mixing-guide`, `/mixing-review`)
4. **Redesign Library, Requests & Admin Views:**
   - Personal Library & Offline screens (`/library/*`, `/jobs/:id`)
   - Requests & Feedback (`/request-formula`, `/requests`, `/formula/:id/feedback`, `/formula/:id/report`)
   - Administration Console (`/admin`, `/admin/*`)
5. **Verification:**
   - Run `flutter analyze` and `flutter test` to confirm all existing unit tests (`paint_calculation_mixing_service_test.dart`, `label_ocr_test.dart`, `formula_pdf_service_test.dart`) continue to pass with zero regressions.