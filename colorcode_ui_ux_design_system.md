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

Derived directly from the reference living-room aesthetic—balancing **deep industrial petrol teal** (authority, precision, workshop depth), **warm ochre/mustard yellow** (high-visibility CTAs, active scale targets, brass accents), and **crisp alabaster/warm white** (clean daylight legibility, formula clarity).

### 2.1 Core Brand Palette

| Token Name | Hex Code | Role & Visual Reference |
| :--- | :--- | :--- |
| `petrolDeep` | `#052E34` | Deepest structural teal (AppBars, Dark Mode canvas, Scale Readout cards, Headers) |
| `petrolPrimary` | `#0A4D56` | Primary brand teal (Active tabs, primary badges, icon containers, borders) |
| `petrolMid` | `#126A75` | Secondary interactive teal (Hover states, secondary buttons, tonal surfaces) |
| `petrolTint` | `#E4F1F3` | Soft teal tint (Selected chips, subtle card highlights, filter pills) |
| `ochreAccent` | `#E5A910` | Primary high-contrast CTA & active highlight (Start Mixing, Scan Code, active step) |
| `ochreHover` | `#C99108` | Pressed/deep gold state (Borders on gold badges, active brass accents) |
| `ochreSoft` | `#FDF4D7` | Soft warm yellow surface (Subtle callouts, active additive rows, highlights) |
| `alabasterCanvas` | `#F7F6F2` | Primary Light Mode scaffold background (Warm, glare-free white) |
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

## 3. Typography, Spacing & Shop-Floor Ergonomics

Automotive painters use this app in bright spray booths or dim mixing rooms, often wearing nitrile gloves. Legibility and oversized touch targets are non-negotiable.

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

### 3.3 Spacing, Radii, Touch Targets & Mobile-First Viewport Standards

- **Target Reference Viewport:** Portrait Android mobile (`390 × 844` logical px); tested across `320×568`, `360×800`, `375×812`, `390×844`, `412×915`, `430×932`, and constrained mobile-proportioned wide browser previews (`maxContentWidth: 540dp`, `maxAuthWidth: 430dp`, `maxWideContentWidth: 680dp`).
- **Grid:** Strict `8dp` base unit (`8`, `12`, `16`, `24`, `32`). Horizontal screen padding `16dp`, section spacing `24dp`, card padding `12–16dp`.
- **Corner Radii:**
  - Cards & Containers: `16dp` with `1dp` `#E2E0D8` border (flat, crisp industrial aesthetic).
  - Primary Buttons & Text Fields: `12dp`.
  - Badges & Chips: `8dp` (squared-pill industrial tag look).
- **Touch Targets & Controls:**
  - Standard AppBar: `56dp`.
  - Standard input fields & primary buttons: `52–56dp` height; minimum interactive touch target `48 × 48dp`.
  - Operational workshop buttons (Mixing Guide, Calculator, Scanner, Sign In): **`56dp` height**, pinned inside `SafeArea` thumb-zone bottom bars on focused workflows.
  - Bottom Navigation (`NavigationBar`): `68dp` content height + `SafeArea` system insets; shown on main user destinations (`Home`, `Search`, `Library`, `Requests`) and hidden on focused operational/form workflows.
- **Mobile Form & Data Standards:** Single-column portrait inputs with explicit `TextInputAction`s; modal bottom sheets for short creation flows and Library navigation; `PopupMenuButton` contextual overflow menus on admin lists; horizontally scrollable `ChoiceChip` filters; flexible non-clipping heights verified at `1.35x` Android accessibility text scaling.

---

## 4. Shared Core UI Component Library (`lib/core/widgets/`)

Create these reusable widgets to guarantee 100% visual consistency across all 32 screens:

1. **`IndustrialAppBar`**: Deep Petrol Teal (`#052E34`) background with crisp white title, optional `2dp` ochre bottom accent line, and clean back/action icons.
2. **`ColorCodeBadge`**: High-contrast monospace pill (`#052E34` background, `#E5A910` text) displaying the uppercase factory color code (e.g., `NH-731P`).
3. **`FormulaCard`**: White (`#FFFFFF`) card with `1dp` warm border, left vertical accent bar (`4dp` Petrol Teal for standard, Ochre Yellow for Demo/Custom), `ColorCodeBadge`, Brand/Line subtitle, Version tag, and chevron.
4. **`DemoDataBanner`**: Full-width rounded banner (`#FEF3C7` fill, `#B45309` left border + warning icon) stating *"DEMO DATA ONLY — Not for real paint mixing."*
5. **`TdsGuardBanner`**: High-visibility error/lock banner (`#FEE2E2` fill, `#B91C1C` border) explaining why guided mixing is blocked when `blockReason != null`.
6. **`PrecisionScalePanel`**: Dark Petrol Teal (`#052E34`) elevated card used in Calculator & Mixing Guide. Displays **Add Amount** in crisp white and **Cumulative Scale Target** in oversized `#E5A910` Ochre Gold monospace digits.
7. **`StatusChip`**: Unified color-coded badge for `draft`, `verified`, `published`, `Pending`, `Under Review`, `Approved`, `Rejected`, `Completed`, `Open`, `Resolved`, `Dismissed`, `active`, `suspended`, `deleted`.
8. **`IndustrialTextField` & `IndustrialDropdown`**: Pure white fill, `12dp` radius, `#E2E0D8` resting border, `#0A4D56` focused border (`2dp`), clear prefix icons.
9. **`EmptyStateView`**: Centered petrol-tinted icon circle (`64dp`), concise title, helpful subtitle, and an Ochre Yellow primary action button.
10. **`RespondDialog` (Restyle `lib/core/widgets/respond_dialog.dart`)**: Rounded `20dp` modal with Deep Petrol header strip, clean status dropdown, multi-line response box, and Ochre Yellow submit button.

---

## 5. Complete 32-Screen UI/UX Blueprint

### 5.1 Module 1: Account Access (`lib/features/account_access/`)

| Route | View Class | UI/UX Layout & Visual Specification |
| :--- | :--- | :--- |
| `/login` | `LogInView` | **Split-tone Industrial Hero:** Top 35% Deep Petrol Teal (`#052E34`) with ColorCode geometric swatch logo and tagline in crisp white + ochre dot. Bottom 65% rounded-top (`28dp`) Alabaster sheet holding Email/Password `IndustrialTextField`s, full-width **Ochre Yellow (`#E5A910`) "Sign In" button**, and links for Reset Password & Register. If `blockedMessage != null`, render a prominent crimson alert card above the form. |
| `/register` | `RegisterAccountView` | Clean Alabaster scaffold with `IndustrialAppBar`. Card-wrapped form for Full Name, Email, Password, Confirm Password. Helper note explaining email verification. Full-width Petrol Teal primary CTA. |
| `/reset-password` | `ResetPasswordView` | Centered single-card layout with lock-reset icon in a Petrol Tint circle, email field, and Ochre Yellow "Send Reset Link" button. |
| `/profile` | `ManagePersonalProfileView` | **Profile Header Card:** Deep Petrol Teal banner with overlapping `88dp` circular avatar (with Ochre Yellow camera edit badge for Cloudinary upload), display name, role badge (`USER` / `ADMIN`), and email. Below: two white grouped cards—(1) *Personal Info & Verified Email Change*, and (2) *Account Actions* (outlined crimson Sign Out button). |

### 5.2 Module 2: Personal Library & Dashboard (`lib/features/personal_library/`)

| Route | View Class | UI/UX Layout & Visual Specification |
| :--- | :--- | :--- |
| `/home` | `ViewDashboardView` | **Command Center Layout:** Deep Petrol Teal curved header with greeting, offline-ready status pill, user avatar (links to `/profile`), and a **Hero Quick-Search Bar** paired with an Ochre Yellow OCR camera button. Below: 4-column Quick Action Grid (*Scan Label*, *By Vehicle*, *Code Guide*, *Offline Sync*), followed by **Recent Formulas** (3 `FormulaCard`s with swatch circles) and **Latest Paint Jobs** (3 compact timeline rows with status chips). |
| `/library/recent` | `ViewRecentFormulasView` | Clean vertical list of up to 20 `FormulaCard`s with relative timestamps (`viewedAt`) and quick tap-to-open. |
| `/library/saved` | `ViewSavedFormulasView` | Grid/list of bookmarked `FormulaCard`s with a subtle ochre bookmark icon button for instant removal and `EmptyStateView` when empty. |
| `/library/offline` | `OfflineSavedFormulasView` | Top **Control Card** with Petrol Teal switch for `"Allow offline access on this device"` and an Ochre Yellow **"Synchronize Offline Records"** button showing pending outbox count. Below: downloaded formulas showing a **24h TTL countdown badge** and direct "Open Calculator" action. |
| `/library/custom` | `SaveCustomFormulaView` | List of personal custom formulas with photo thumbnails and unit badges. Floating Ochre Yellow `+ New Custom Formula` button opening a clean form with unit selector (`g`, `kg`, `ml`, `l`), dynamic component rows, and Cloudinary photo picker. |
| `/library/jobs` | `PaintJobHistoryView` | Segmented Petrol Teal filter bar (`All` \| `Mixing` \| `Manual`) above job cards. Floating Ochre Yellow button to open the **Record Manual Job** bottom sheet (with before/after photo upload slots). |
| `/jobs/:id` | `ViewPaintJobDetailsView` | Immutable job snapshot layout: Petrol Teal metadata header (code, brand, date, type badge), side-by-side Before/After photo cards (for manual jobs) or full read-only `PrecisionScalePanel` step table (for mixing sessions), plus notes card. |

### 5.3 Module 3: Color Search & Label OCR (`lib/features/color_search/`)

| Route | View Class | UI/UX Layout & Visual Specification |
| :--- | :--- | :--- |
| `/search-code` | `SearchByFactoryColorCodeView` | Pinned Petrol Teal search header with uppercase monospace input field and clear button. Results render as crisp white cards with `ColorCodeBadge`, color name, and matched vehicle count. |
| `/scan-code` | `ScanFactoryColorCodeView` | Dark Petrol Teal viewfinder/preview card showing the captured or picked paint label photo. Below: **"Capture Photo"** (Ochre Yellow, mobile) and **"Pick from Gallery"** (Petrol Teal) buttons. Extracted OCR candidates appear as large, tappable monospace `ActionChip`s (`#E4F1F3` fill, `#052E34` text) that navigate straight to `/search-code?code=...`. |
| `/browse-vehicle` | `BrowseColorsByVehicleView` | Step-by-step cascading filter card with 3 `IndustrialDropdown`s (`Make` → `Model` → `Year`) and a live results list of matching factory colors below. |
| `/color/:id` | `ColorVariantFinderView` | Hero Factory Color card with `ColorCodeBadge` and vehicle tags. Horizontal scrollable **Color Variant Swatches** (displaying Cloudinary swatch images with active ochre selection rings), followed by published formulas and a primary Ochre Yellow **"Select Brand & Product Line"** CTA. |

### 5.4 Module 4: Formula & Code Guide (`lib/features/formula_code_guide/`)

| Route | View Class | UI/UX Layout & Visual Specification |
| :--- | :--- | :--- |
| `/color/:id/select` | `PaintBrandSelectionView` | Clean 3-step selector card (`Variant` → `Paint Brand` → `Product Line`) with disabled/enabled visual states and an Ochre Yellow **"View Formula"** CTA showing the highest published version. |
| `/formula/:id` | `ViewPaintFormulaView` | Hero Swatch Header displaying color code, name, brand, product line, and version badge. Conditional `DemoDataBanner` if `isDemo == true`. 4-button icon action bar (*Bookmark*, *Offline 24h*, *Export PDF*, *Print* — respecting `exportAllowed`). Ordered **Base Components Table** with monospace weights and dark petrol total footer. Sticky bottom Ochre Yellow **"Open Quantity Calculator"** CTA. Secondary links for Feedback & Report Issue. |
| `/code-guide` | `ViewCodeLocationGuideView` | Vehicle `Make` dropdown at top, followed by a clean white reference card displaying the manufacturer's paint plate location diagram/photo and placement instructions. |

### 5.5 Module 5: Paint Calculation & Mixing (`lib/features/paint_calculation_mixing/`)

| Route | View Class | UI/UX Layout & Visual Specification |
| :--- | :--- | :--- |
| `/calculate/:formulaId` & `/calculate-offline` | `QuantityCalculatorView` | Large monospace **Target Base Amount** input card paired with a 4-option segmented unit selector (`g` \| `kg` \| `ml` \| `l`). Displays **TDS Verified Badge** (or crimson `TdsGuardBanner` if `blockReason != null`). Below: 3-column precision table (`Component` \| `+ Add` \| `Scale Target`) with ochre-tinted rows for Reducer & Hardener additives. Sticky bottom Ochre Yellow **"Start Step-by-Step Mixing"** CTA (`56dp` height). |
| `/mixing-guide` | `StepByStepMixingGuideView` | **High-Contrast Booth Mode:** Deep Petrol Teal top header with `STEP X OF Y` and Ochre progress bar. Centerpiece `PrecisionScalePanel` displaying oversized `40sp` Ochre Gold cumulative target weight and `+ Amount to pour` badge. Tare reminder card below. Bottom glove-friendly controls: `56dp` Ochre Yellow **"Mark Step Complete"** button and outlined Petrol Teal **"Undo Last Step"** button. |
| `/mixing-review` | `CompleteMixingSessionView` | Verification summary card showing formula metadata, final ready-to-spray weight, and step count. Multi-line `IndustrialTextField` for optional mixing notes. Full-width Ochre Yellow **"Save Mixing Session"** button (with clear offline-outbox confirmation banner if saved offline). |

### 5.6 Module 6: Formula Requests & Feedback (`lib/features/formula_request_feedback/`)

| Route | View Class | UI/UX Layout & Visual Specification |
| :--- | :--- | :--- |
| `/request-formula` | `MissingFormulaRequestView` | Card-wrapped form for Vehicle (`Make`, `Model`, `Year`), optional `Color Code`, `Preferred Brand`, and Cloudinary reference photo upload box. Full-width Ochre Yellow **"Submit Request"** CTA. |
| `/requests` | `TrackRequestStatusView` | Petrol Teal 3-tab bar (`Requests` \| `Feedback` \| `Reports`). Each card displays submission details, `StatusChip`, timestamp, and a petrol-tinted **Admin Response** callout box. Completed requests with `publishedFormulaId` show an Ochre Yellow **"Open Published Formula"** button. |
| `/formula/:id/feedback` | `FormulaFeedbackView` | Read-only formula context pill at top (`formulaLabel` + `version`), multi-line feedback input, and Petrol Teal submit button. |
| `/formula/:id/report` | `ReportIncorrectFormulaView` | Formula context pill, `Issue Type` dropdown (`Incorrect quantity`, `Missing component`, etc.), description box, optional evidence photo uploader, and crimson-accented **"Submit Report"** button. |

### 5.7 Module 7: Administration Console (`lib/features/administration/`)

| Route | View Class | UI/UX Layout & Visual Specification |
| :--- | :--- | :--- |
| `/admin` | `AdministrationMenuView` | Deep Petrol Teal admin header with role badge and profile/logout icons. Clean 2-column grid of 8 white industrial management tiles with petrol-tinted icons and clear labels. |
| `/admin/vehicles` | `ManageVehicleRecordsView` | Collapsible/inline "Add Vehicle" card (`Make`, `Model`, `Year`, `Market`) above a searchable list of vehicle records with subtle delete icon buttons. |
| `/admin/brands` | `ManagePaintBrandsView` | Split or tabbed layout for **Paint Brands** and **Product Lines** (highlighting `reducerRatio`, `hardenerRatio`, and `tdsSource` badges in monospace). |
| `/admin/variants` | `ManageColorVariantsView` | Two-section management view for **Factory Colors** (auto-uppercased code chips + linked vehicles) and **Color Variants** (with circular Cloudinary swatch previews). |
| `/admin/formulas` | `ManageFormulaDatabaseView` | Structured formula authoring form: Color/Variant/Brand/Line selectors, dynamic component rows, `source` field, and clean switches for `isDemo` and `exportAllowed`. |
| `/admin/verify` | `VerifyFormulaInformationView` | Status filter bar (`All` \| `Draft` \| `Verified` \| `Published`), copyable Formula ID, component table, and transaction-backed `Verify` / `Publish` governance buttons. |
| `/admin/requests` | `ManageFormulaRequestsView` | Missing formula request cards with vehicle details, `ColorCodeBadge`, evidence photo, `StatusChip`, and `RespondDialog` requiring a published formula ID for `Completed`. |
| `/admin/reviews` | `ReviewFormulaFeedbackAndReportsView` | 2-tab moderation queue (`Feedback` \| `Issue Reports`) with `StatusChip`, issue category tags, evidence photos, and `RespondDialog`. |
| `/admin/users` | `ManageUserAccountsView` | Searchable, filterable user directory with role tags, `StatusChip`, and audited `_ManageUserDialog` preserving admin self-lockout protection and mandatory reasons. |

---

## 6. Official ColorCode Logo Identity & Brand Integration

### 6.1 Preserved Official Logo Concept
The official ColorCode mark retains every defining geometric element of the original logo:
- **Four symmetrical rounded scanner brackets** symbolizing paint-plate code scanning and optical precision.
- **Centered paint droplet** representing automotive pigment formulation.
- **Curved lower-left droplet highlight** (`#FFFFFF`) creating depth without gradients or drop shadows.
- **Bold geometric `ColorCode` wordmark** centered below the symbol in a balanced duotone lockup.

### 6.2 Updated Brand Color Mapping (Acid Green Replaced)

| Logo Element | Original Color | Updated Token & Hex | Dark Background Variant |
| :--- | :--- | :--- | :--- |
| **Scanner brackets** | Black | Deep Petrol Teal (`#052E34`) | Pure White (`#FFFFFF`) |
| **Paint droplet** | Acid Green | Ochre Yellow (`#E5A910`) | Ochre Yellow (`#E5A910`) |
| **Droplet highlight** | White | Pure White (`#FFFFFF`) | Pure White (`#FFFFFF`) |
| **`"Color"` wordmark** | Black | Deep Petrol Teal (`#052E34`) | Pure White (`#FFFFFF`) |
| **`"Code"` wordmark** | Acid Green | Ochre Yellow (`#E5A910`) | Ochre Yellow (`#E5A910`) |
| **Canvas / App Icon bg** | Light grey | Alabaster White (`#F7F6F2`) | Deep Petrol Teal (`#052E34`) |

> **Accessibility Note:** When rendered at small sizes on light surfaces where yellow text may lose legibility, use `ColorCodeLogoVariant.symbolLight` or `ColorCodeLogoVariant.monochromeTeal` (`#052E34`).

### 6.3 Official Asset Directory (`assets/branding/`)

```text
assets/branding/
├── original/                                 # Unmodified archival source PNGs
│   ├── ColorCode-Primary-Logo.png
│   ├── ColorCode-Symbol-Only.png
│   ├── ColorCode-Reverse-Dark-Logo.png
│   ├── ColorCode-Monochrome-Black-Logo.png
│   └── ColorCode-App-Icon.png
├── logos/                                    # Reconstructed vector SVG masters
│   ├── colorcode_primary.svg                 # 1200x800 full light logo
│   ├── colorcode_reverse.svg                 # 1200x800 full dark logo
│   ├── colorcode_symbol_light.svg            # 1024x1024 light symbol
│   ├── colorcode_symbol_dark.svg             # 1024x1024 dark symbol
│   ├── colorcode_monochrome_teal.svg         # 1200x800 Deep Petrol monochrome
│   └── colorcode_monochrome_white.svg        # 1200x800 White monochrome (mask knockout)
├── png/                                      # High-res transparent bundled PNGs
│   ├── colorcode_primary.png
│   ├── colorcode_reverse.png
│   ├── colorcode_symbol_light.png
│   ├── colorcode_symbol_dark.png
│   ├── colorcode_monochrome_teal.png
│   └── colorcode_monochrome_white.png
└── icons/
    └── colorcode_app_icon.png                # 1024x1024 Deep Petrol square app icon
```

### 6.4 Minimum Sizing, Clear Space & Usage Rules
- **Minimum Full Logo Height:** `48dp` (`72dp × 48dp`, preserving `1.5:1` aspect ratio).
- **Minimum Symbol-Only Size:** `24dp × 24dp` (`1:1` aspect ratio).
- **Clear Space:** Maintain at least `20%` of the rendered height (minimum `8dp`) around all sides (`AppBranding.clearSpaceForHeight(height)`).
- **Light Backgrounds (`#F7F6F2`, `#FFFFFF`):** Use `primary`, `symbolLight`, or `monochromeTeal`.
- **Dark Backgrounds (`#052E34`, `#041E22`):** Use `reverse`, `symbolDark`, or `monochromeWhite`.
- **Incorrect Usage (Do NOT):**
  - Do not stretch, skew, or distort the `1.5:1` or `1:1` aspect ratios.
  - Do not reintroduce legacy Acid Green colors.
  - Do not place the light `primary` logo on Deep Petrol Teal backgrounds or the `reverse` logo on Alabaster White backgrounds.
  - Do not add drop shadows, glowing filters, or decorative frames around the scanner brackets.
  - Do not crowd operational screens (Calculator, Mixing Guide, Formula Sheet) with oversized branding.

### 6.5 Centralized Flutter Branding Components
- **`lib/core/theme/app_branding.dart` (`AppBranding`):** Single source of truth for all bundled PNG/SVG/icon paths, aspect ratios, sizing tokens, and clear-space helpers.
- **`lib/core/widgets/colorcode_logo.dart` (`ColorCodeLogo`):** Theme-aware reusable widget supporting `autoFull`, `autoSymbol`, `primary`, `reverse`, `symbolLight`, `symbolDark`, `monochromeTeal`, `monochromeWhite`, and `appIcon` with automatic aspect-ratio locking, `FilterQuality.high`, offline local bundling, and `Semantics` labels.

### 6.6 Application Icon & Screen Placement Matrix

| Location | Logo Variant | Notes |
| :--- | :--- | :--- |
| Android Launcher (`mipmap-mdpi` .. `xxxhdpi`) | `colorcode_app_icon.png` | `48`, `72`, `96`, `144`, `192` px |
| Web Favicon & PWA Icons (`web/`) | App Icon + Maskable App Icon | `favicon.png` (64px), `Icon-192/512`, `Icon-maskable-192/512` |
| `/login` (`LogInView`) | `ColorCodeLogoVariant.reverse` | Deep Petrol hero (`112dp` mobile, `128dp` desktop) |
| `/register` (`RegisterAccountView`) | `ColorCodeLogoVariant.primary` | Centered above form card (`84dp`) |
| `/reset-password` (`ResetPasswordView`) | `ColorCodeLogoVariant.symbolLight` | Centered in `76dp` Petrol Tint circle (`56dp` symbol) |
| `/home` (`ViewDashboardView`) | `ColorCodeLogoVariant.symbolDark` | Compact `36dp` mark in Deep Petrol header |
| `/admin` (`AdministrationMenuView`) | `ColorCodeLogoVariant.reverse` | Compact `48dp` reverse logo in Admin header |
| Loading States (`BrandedLoadingView`) | `ColorCodeLogoVariant.autoSymbol` | Subtle `48dp` symbol above progress spinner |


---

## 7. Centralized Implementation Architecture & Design Governance (Single Source of Truth)

All visual tokens, Material 3 themes, and interactive primitives are centralized under `lib/core/` so global adjustments to colors, spacing, typography, dimensions, corner radii, buttons, bottom sheets, or dialogs can be made once without manually editing individual screens.

### 7.1 Directory Structure

```text
lib/core/
├── theme/
│   ├── app_colors.dart       # Core Petrol/Ochre/Alabaster, Dark Booth, and Semantic palettes
│   ├── app_typography.dart   # Plus Jakarta Sans / Inter / JetBrains Mono + tabular scale
│   ├── app_spacing.dart      # Official spacing scale: 4, 8, 12, 16, 24, 32, 48
│   ├── app_dimensions.dart   # Touch targets, control heights, icon sizes, breakpoints
│   ├── app_radius.dart       # Centralized radii: 2, 4, 8, 12, 16, 20, 24
│   ├── app_branding.dart     # Official ColorCode PNG/SVG/Icon paths & sizing rules
│   └── app_theme.dart        # Material 3 lightTheme & darkTheme component themes
└── widgets/
    ├── design_system.dart    # Single barrel export for all tokens & reusable widgets
    ├── buttons/
    │   └── industrial_buttons.dart  # OchrePrimary, PetrolPrimary, Outlined, Text, Destructive
    ├── dialogs/
    │   ├── industrial_bottom_sheet.dart  # Adaptive, scrollable, SafeArea 24dp bottom sheets
    │   └── industrial_dialog.dart        # Petrol-header 20dp dialogs + confirm delete
    ├── color_code_badge.dart
    ├── colorcode_logo.dart
    ├── formula_card.dart
    ├── industrial_app_bar.dart
    ├── industrial_inputs.dart
    ├── layout_chrome.dart
    ├── precision_scale_panel.dart
    ├── respond_dialog.dart
    ├── safety_banners.dart
    └── status_chip.dart
```

### 7.2 Enforced Token Reference

| Category | Token | Value |
| :--- | :--- | :--- |
| **Spacing (`AppSpacing`)** | `xxs / xs / sm / md / lg / xl / xxl` | `4 / 8 / 12 / 16 / 24 / 32 / 48 dp` |
| **Corner Radii (`AppRadius`)** | `handle / progress / chip / control / card / modal / sheet` | `2 / 4 / 8 / 12 / 16 / 20 / 24 dp` |
| **Control Heights (`AppDimensions`)** | `minTouchTarget / standardControlHeight / operationalButtonHeight / appBarHeight` | `48 / 52 / 56 / 56 dp` |
| **Iconography (`AppDimensions`)** | `iconSm / iconButton / iconMd / iconLg / iconLabelGap` | `18 / 20 / 24 / 28 / 8 dp` |
| **Mobile Widths (`AppDimensions`)** | `maxAuthWidth / maxContentWidth / maxWideContentWidth` | `430 / 540 / 680 dp` |

### 7.3 Mandatory Component Usage Rules

1. **Buttons:** Never instantiate unstyled `ElevatedButton`, `OutlinedButton.icon`, or custom-colored `FilledButton` in feature views. Always use:
   - `OchrePrimaryButton` — Primary action per screen (`#E5A910` bg / `#052E34` fg; `operational: true` for `56dp` shop-floor CTAs).
   - `PetrolPrimaryButton` — Secondary filled CTA (`#0A4D56` bg / `#FFFFFF` fg).
   - `IndustrialOutlinedButton` — Outlined Petrol CTA (`1.25dp` border, `52dp` height).
   - `IndustrialTextButton` — Low-emphasis tertiary action (`48dp` minimum touch target, `20dp` icon).
   - `DestructiveButton` — Outlined or solid semantic error (`#B91C1C`) action.
2. **Bottom Sheets:** Never call raw `showModalBottomSheet` without scrolling/height guards. Always call `showIndustrialBottomSheet(...)` (`isScrollControlled: true`, `useSafeArea: true`, `maxHeightFactor: 0.88`, `viewInsets.bottom`, `SingleChildScrollView`, `SafeArea`, `24dp` top radius).
3. **Sticky Bottom Bars:** Never place an unbounded `ResponsivePageBody` inside `Scaffold.bottomNavigationBar`. Always use `StickyBottomActionBar` (`Center(heightFactor: 1.0)` inside `SafeArea(top: false)`).
4. **Dialogs:** Always compose `IndustrialDialog` or `showConfirmDeleteDialog` for Petrol-header, scrollable, keyboard-safe modals with wrapping footers.
5. **Automotive Swatches:** Actual vehicle color swatches and repair reference photos must never be recolored, tinted, or altered by theme tokens.

### 7.4 Documented Legitimate Exceptions

- **Offline-Safe Font Stacks:** `Plus Jakarta Sans`, `Inter`, and `JetBrains Mono` are declared with platform fallbacks and `FontFeature.tabularFigures()` rather than runtime `google_fonts` downloads so offline paint-booth operation has zero network font failures.
- **Compact Search Submit Icon Buttons:** The inline icon-only search trigger inside `ViewDashboardView` and `SearchByFactoryColorCodeView` uses a compact `52dp` square Ochre `FilledButton` beside the search input so the search field retains maximum width on `320px` phones.
- **GoRouter Imperative Push URLs on Web:** `GoRouter.optionURLReflectsImperativeAPIs` remains at its default (`false`) because `lib/main.dart` and `lib/core/router/app_router.dart` are protected files and Android mobile is the primary target platform.

