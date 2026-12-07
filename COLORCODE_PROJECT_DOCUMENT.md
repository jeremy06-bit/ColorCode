# ColorCode: Vehicle Paint Formula Finder

**In Partial Project Requirement of**  
Mobile Development — CCE106L (3450)  
The University of Mindanao, Davao City  

**Submitted by:** Jeremy Porras  
**Submitted to:** Glenn Angelo Oliva  
**Date:** December 2026 *(Updated after UI/UX Implementation & QA Refinement)*

---

## Chapter 1: Conceptualizing the Mobile Application

### I. Introduction

**ColorCode: Vehicle Paint Formula Finder** is a mobile-first Flutter application that helps car painters, body shop owners, and vehicle owners identify a factory paint color and find a recorded formula for a supported paint system. Users can search by factory color code or browse by vehicle make, model, and year. They can also capture (Android) or select a photo of a vehicle paint label and verify or edit the recognized code before searching.

Finding a paint formula can take time when information is spread across printed formula books, paint brand catalogs, and suppliers. A factory color code may be hard to locate or read, and the same code can have several recorded shade variants. The formula and mixing instructions can also vary by paint brand and product line. Choosing the wrong formula or calculating quantities incorrectly can waste paint and labor, delay the job, or require a repaint.

ColorCode combines color lookup, formula selection, quantity calculation, and guided mixing in a high-contrast, shop-floor-ready interface designed around the **Industrial Precision Meets Modern Atelier** visual system (Deep Petrol Teal `#052E34` / `#0A4D56`, Ochre Yellow `#E5A910`, and Alabaster White `#F7F6F2`). The **Step-by-Step Mixing Guide** displays the current component, the incremental amount to add, and the cumulative target weight or volume in large tabular monospace numerals (`PrecisionScalePanel`), paired with thumb-zone controls for one-handed use. The **Personal Library** keeps bookmarked formulas, recent lookups, custom tinting recipes, offline downloads, and paint job records organized for repeat work.

---

### II. Purpose and Value Proposition

ColorCode links a factory color code or vehicle application to an exact recorded shade variant and a published formula for a selected paint brand and product line. A code location guide, OCR label scanner, manual entry, and vehicle browsing give users multiple reliable ways to proceed when a paint label is difficult to find or read.

After selecting a formula, users can enter the required base paint amount in a compatible mass (`g`/`kg`) or volume (`ml`/`l`) unit and review the scaled quantities and Technical Data Sheet (TDS) additive ratios. A saved mixing session preserves the formula version, quantities, confirmed steps, and optional notes for later reference.

Users can request missing formulas or report suspected errors with optional reference photos. An Admin reviews submissions through a dedicated mobile Administration Console and verifies formula records against authorized sources before publication. Digital swatches are illustrative and never recolored by the app theme; lighting, paint condition, and application technique can affect appearance, so a physical spray-out or professional color check may still be needed.

#### Problems and System Responses

| Problem | System Response |
| :--- | :--- |
| 1. Paint codes can be hard to locate or read. A faded or missing label can prevent a user from starting a search. | Provide a brand-filtered Code Location Guide and let users scan a label photo (with OCR scanner brackets) or enter the code manually. Users can edit the detected text or browse by vehicle make, model, and year when the code is unavailable. |
| 2. A color code alone may not identify the right formula. References are spread across sources, and shade variants and product lines use different formulas. | Search authorized catalog records by code or vehicle, then let users choose an available shade variant, paint brand, and product line with visible TDS verification status. Admins review missing-formula requests and reported errors. |
| 3. Manual calculations and inconsistent job notes make mixes harder to prepare and repeat, and cluttered interfaces slow down workshop mixing. | Scale the formula within its compatible unit family, display incremental amounts and cumulative scale targets on a high-contrast `PrecisionScalePanel` with sticky thumb-zone confirmation/undo buttons, and save completed sessions (online or queued offline) to Paint Job History. |

---

### III. Target Audience

The primary audience includes people who look up automotive paint formulas or prepare paint for repairs and repainting jobs:

- **Car painters:** Professionals who mix and apply automotive paint and need high-contrast scale targets, glove-friendly `52–56dp` controls, reliable formula retrieval, and repeatable mixing records.
- **Body shop owners:** Owners and managers who oversee repainting jobs and need a traceable record of the paint systems, quantities, and before/after photos used for each vehicle.
- **Vehicle owners doing DIY color projects:** Individuals repainting vehicle parts or panels who need guidance locating a paint code, selecting a formula, and following step-by-step mixing instructions.

---

### IV. Core Functionalities

#### 1. Color Search & Label OCR
Users can type a factory color code directly from the Home hero search bar or the Color Search screen, or tap **Scan Paint Label** to capture via camera (Android) or pick an image (Web/Android). A custom scanner bracket frame guides photo inspection, OCR extracts candidate codes, and users tap or edit the confirmed code before searching. **Browse Colors by Vehicle** lets users filter recorded colors by make, model, and year.

Selecting a factory color opens **Color Variant Finder** (showing untouched illustrative swatches when provided) and **Paint Brand Selection** (variant, paint brand, and product line). When no match is found, users can check the code, browse by vehicle, open the Code Location Guide, or submit a missing-formula request.

#### 2. Formula & Code Guide
**View Paint Formula** displays the exact published version, `ColorCodeBadge`, mandatory `DemoDataBanner` (if demo data), `TdsVerifiedBadge` or `TdsGuardBanner`, ordered components in a structured `FormulaComponentTable`, and recorded source. A 2×2 mobile action bar provides Bookmark, Offline Download, Export PDF, and Print actions (controlled by source permissions), plus Feedback and Report links, while a sticky bottom bar anchors **Open Quantity Calculator**.

The **Code Location Guide** filters authorized plate-location guidance and diagrams by vehicle make, falling back to owner's manual/manufacturer advice and a quick link to **Browse colors by vehicle**.

#### 3. Paint Calculation & Mixing
**Quantity Calculator** scales base components strictly within the formula's native unit family (`g`/`kg` for mass formulas; `ml`/`l` for volume formulas) and applies documented reducer and hardener TDS ratios in the specified order. If required TDS instructions are missing, guided mixing is blocked with a high-visibility `TdsGuardBanner`.

**Step-by-Step Mixing Guide** pairs a Deep Petrol progress strip (`X OF Y CONFIRMED`), the `PrecisionScalePanel` (`42sp` Ochre Gold cumulative target + current increment), and a sticky thumb-zone bottom bar containing the `56dp` Ochre **Mark Step Complete** button and tertiary **Undo Last Step** button. Completing all steps opens **Review & Save Mixing Session** to add optional notes and save online or queue offline.

#### 4. Personal Library & Offline Synchronization
The **Library** tab on the bottom navigation bar opens an adaptive, scrollable **Personal Library** bottom sheet providing one-tap access to all five destinations: **Recent Formulas**, **Saved Formulas**, **Offline Formulas & Sync**, **Custom Formulas**, and **Paint Job History**.

Authoritative reactive offline state in `PersonalLibraryController` keeps the Dashboard pending-sync notification and the Offline Formulas screen synchronized in real time. Downloads expire after 24 hours; pending offline sessions queue per account and upload when the user taps **Synchronize offline records**, after which the Dashboard notification disappears and Offline Formulas displays a non-interactive **"All records are synchronized."** state.

---

### V. Technical Feasibility & Flutter Elements

| Area | Flutter Element or Service | Use in ColorCode |
| :--- | :--- | :--- |
| **Design system & theming** | Material 3 (`AppTheme`, `AppColors`, `AppTypography`, `AppSpacing`, `AppDimensions`, `AppRadius`, `AppBranding`) | Single-source-of-truth Industrial Petrol Teal / Ochre Yellow / Alabaster White theme, offline-safe `Plus Jakarta Sans` / `Inter` / `JetBrains Mono` typography with tabular numerals, `4–48dp` spacing scale, `52–56dp` ergonomic controls, and official bundled ColorCode logos. |
| **Layout, navigation & modals** | Flutter, Dart, GoRouter (`35` routes / `34` unique views), `AppBottomNav`, `StickyBottomActionBar`, `IndustrialBottomSheet`, `IndustrialDialog` | Mobile-first portrait layouts (`390×844` reference, adaptive `320×568`–`768×1024`), role-based User/Admin navigation, keyboard-safe scrollable `24dp` bottom sheets, and `20dp` Petrol-header dialogs. |
| **Capture and selection** | `image_picker` (Camera & photo picker) | Chrome opens the file picker for label/reference photos; Android offers **Use Camera** and **Choose Photo**. Manual code entry is always available. |
| **Text recognition (OCR)** | Tesseract.js (Web) and Google ML Kit (Android) | Platform-conditional imports run on-device/in-browser OCR. Users select a candidate and confirm or edit the recognized code before searching. |
| **Identity and access** | Firebase Authentication & Firestore Security Rules | Registration sends a verification email. Security Rules enforce roles, ownership, and account status (`active`, `suspended`, `deleted`). |
| **Online records** | Cloud Firestore | Stores catalog entities, versioned formulas, paint jobs, custom formulas, requests, feedback, reports, audit logs, and Cloudinary image URLs. |
| **Image storage** | Cloudinary unsigned upload | Uploads label, swatch, job, and profile images using an unsigned upload preset and stores the returned HTTPS URL in Firestore (no API secret in client code). |
| **Calculation and state** | Dart & `Provider` (`ChangeNotifier`) | Feature-first MVC (`models`, `views`, `controllers`, `services`) across 7 modules, including reactive authoritative offline sync state in `PersonalLibraryController`. |
| **Catalog & PDF output** | Source permissions + `pdf` / `printing` packages | Formula versions retain their source attribution and permission flags (`exportAllowed`, `offlineAllowed`) governing PDF export, printing, and offline downloads. |
| **Development & testing environment** | Flutter Web (Chrome) & Android + `flutter test` (`28` automated tests) | Runs locally in Chrome (`flutter run -d chrome --web-port 3000`) connected directly to live Firebase and Cloudinary; Android is the primary target platform. No local backend API or public deployment is required. |
| **Offline records** | `shared_preferences` local storage & Firestore cache | User-scoped local downloads (24-hour expiration) and offline mixing outbox stored per UID, synchronized on demand with idempotent outbox handling. |

---

## Chapter 2: Designing and Specifying the Mobile Application

### VI. Implemented User Interface Screens (Updated from Pre-Implementation Wireframes)

> **Note for Final Print/DOCX Submission:** Replace the earlier pre-implementation wireframe screenshots (Figures 1–27) with captures of the final redesigned ColorCode UI running in Chrome Device Toolbar at **`390 × 844`** (reference mobile viewport). The updated descriptions below reflect the exact implemented presentation layer.

#### Account Access (Figures 1–3)
- **Figure 1 — Sign In (`/login`):** Deep Petrol Teal hero header featuring the official Reverse Dark ColorCode logo (white scanner brackets, Ochre Yellow paint droplet, `ColorCode` wordmark) above a rounded Alabaster card with `Email address` and `Password` fields (visibility toggle), `Forgot password?`, a full-width `52dp` Ochre Yellow **Sign In** button, and a **Create account** link.
- **Figure 2 — Create Account (`/register`):** Centered Primary Light ColorCode logo above single-column inputs (`Full name`, `Email address`, `Password (6+ chars)`, `Confirm password`), email-verification `InlineFeedbackBanner`, full-width Deep Petrol Teal **Create account** button, and **Back to sign in**.
- **Figure 3 — Reset Password (`/reset-password`):** Symbol-Only Light ColorCode logo inside a tinted Petrol circle, `Email address` input, full-width Ochre Yellow **Send Reset Link** button, and **Back to sign in**.

#### Dashboard & Color Search (Figures 4–6)
- **Figure 4 — Home Dashboard (`/home`):** Compact Deep Petrol Teal header with the official ColorCode symbol, greeting, and profile avatar; prominent factory code quick-search card with a `56dp` Ochre **Scan Paint Label** CTA; conditional offline sync notification (hidden completely when pending count is `0`); uniform 2×2 Quick Actions (**By Vehicle**, **Saved Formulas**, **Code Guide**, **Request Code**); Recent Formulas (`FormulaCard`); Latest Paint Jobs; and 4-tab `AppBottomNav` (**Home**, **Search**, **Library**, **Requests**).
- **Figure 5 — Search by Factory Color Code (`/search-code`):** Pinned Deep Petrol Teal search header with monospace code input, Ochre search button, and **Scan Paint Label** / **Browse by Vehicle** action chips above matching factory color results and `AppBottomNav`.
- **Figure 6 — Scan Factory Color Code (`/scan-code`):** Industrial scanner viewfinder with Ochre Yellow rounded corner brackets, **Use Camera** (Android) / **Choose Photo** controls, **Read Paint Label** OCR action, `48dp+` candidate chips, editable monospace confirmation field, **Search This Code** operational CTA, and **Where is my paint code?** link.

#### Vehicle Browsing, Code Guide & Formula Selection (Figures 7–9)
- **Figure 7 — Browse Colors by Vehicle (`/browse-vehicle`):** Single-column cascading dropdowns (`Make`, `Model`, `Year`), **Browse Colors** CTA, and matching factory color cards.
- **Figure 8 — Code Location Guide (`/code-guide`):** Make selector displaying authorized paint-plate location instructions and reference diagrams when available, plus a fallback info banner and **Browse colors by vehicle** `IndustrialOutlinedButton`.
- **Figure 9 — Color Variant Finder (`/color/:id`) & Paint Brand Selection (`/color/:id/select`):** Neutral framed cards preserving true automotive swatch photography without recoloring, followed by variant, paint brand, and product line selectors displaying TDS verification badges.

#### Main Transaction: Formula Review, Calculation & Guided Mixing (Figures 10–13)
- **Figure 10 — View Paint Formula (`/formula/:id`):** Header with `ColorCodeBadge`, `DemoDataBanner` (when demo), `TdsVerifiedBadge` or `TdsGuardBanner`, structured `FormulaComponentTable`, 2×2 utility actions (Bookmark, Offline Download, Export PDF, Print) + Feedback/Report actions, and a `StickyBottomActionBar` anchoring **Open Quantity Calculator**.
- **Figure 11 — Quantity Calculator (`/calculate/:formulaId` & `/calculate-offline`):** Base paint amount input, unit-family isolated `SegmentedButton` (`g`/`kg` for mass; `ml`/`l` for volume), **Calculate Quantities** CTA, scaled `FormulaComponentTable`, **Export PDF** / **Print Batch** `IndustrialOutlinedButton`s, and `StickyBottomActionBar` anchoring **Start Step-by-Step Mixing**.
- **Figure 12 — Step-by-Step Mixing Guide (`/mixing-guide`):** Deep Petrol progress header (`X OF Y CONFIRMED` + Ochre progress bar), dark-mode high-contrast `PrecisionScalePanel` (`42sp` Ochre cumulative target + pour increment), scrollable step breakdown, and `StickyBottomActionBar` anchoring the `56dp` Ochre **Mark Step Complete** button and tertiary **Undo Last Step** button.
- **Figure 13 — Complete Mixing Session (`/mixing-review`):** Verified session summary card, optional mixing notes input, and `StickyBottomActionBar` anchoring **Complete & Save Session**.

#### Personal Library & Offline Access (Figures 14–18)
- **Figure 14 — Personal Library Adaptive Bottom Sheet (`AppBottomNav` → Library):** Scrollable `IndustrialBottomSheet` (`24dp` top radius, drag handle, close button, SafeArea) displaying all five destinations (**Recent Formulas**, **Saved Formulas**, **Offline Formulas & Sync**, **Custom Formulas**, **Paint Job History**) without overflow on compact screens or elevated text scales.
- **Figure 15 — Paint Job History (`/library/jobs`):** Centralized `SegmentedButton` (`All`, `Mixing`, `Manual`), job cards with `ColorCodeBadge` and `StatusChip`, and an extended Ochre FAB opening the keyboard-safe **Record Paint Job** `IndustrialBottomSheet` (with before/after photo upload slots).
- **Figure 16 — Paint Job Details (`/jobs/:id`):** Complete job metadata, sync/type status chips, mixing snapshot table, notes, and uploaded before/after photos.
- **Figure 17 — Custom Formulas (`/library/custom`):** Expandable personal formula tiles with delete confirmation (`showConfirmDeleteDialog`) and an extended Ochre FAB opening the scrollable **Create Personal Formula** `IndustrialBottomSheet`.
- **Figure 18 — Offline Formulas & Sync (`/library/offline`):** Offline access toggle, authoritative live pending counter badge, active **Synchronize offline records** button (replaced by a non-interactive emerald **"All records are synchronized."** box when pending is `0`), and 24-hour downloaded formula cards.

#### Formula Requests, Feedback & Profile (Figures 19–22)
- **Figure 19 — Track Request Status (`/requests`):** Tabbed view (**Requests**, **Feedback**, **Reports**) with unified `StatusChip` indicators, expandable Admin replies, **Open published formula** action on completed requests, and an extended Ochre FAB (**Request**) with `96dp` bottom clearance above `AppBottomNav`.
- **Figure 20 — Missing Formula Request (`/request-formula`):** Single-column vehicle/code/brand form with `ImageUploadSlot` and full-width Ochre **Submit Formula Request** CTA.
- **Figure 21 — Formula Feedback (`/formula/:id/feedback`) & Report Incorrect Formula (`/formula/:id/report`):** Formula context header, issue-type selector (for reports), details field, optional reference photo upload, and primary submission button.
- **Figure 22 — Manage Personal Profile (`/profile`):** Display name input, **Change profile photo** `IndustrialOutlinedButton`, **Save profile** CTA, verified email change section, and **Sign Out** button.

#### Administration Console (Figures 23–27)
- **Figure 23 — Administration Menu (`/admin`):** Deep Petrol header with Reverse Dark ColorCode logo, `ADMIN CONSOLE` badge, and account overflow menu, above a mobile-first 2-column grid organized into **Catalog & Formulas** and **Governance & Support**.
- **Figure 24 — Manage User Accounts (`/admin/users`):** Search input, status filter chips (`All`, `Active`, `Suspended`, `Deleted`), user cards with `StatusChip`s, and the Petrol-header `IndustrialDialog` (`_ManageUserDialog`) enforcing mandatory audit reasons and self-suspension protection.
- **Figure 25 — Catalog Management (`/admin/vehicles`, `/admin/brands`, `/admin/variants`):** Mobile-first single-column CRUD screens featuring tabbed organization (Brands/Product Lines, Factory Colors/Variants), the **Add Vehicle** `IndustrialBottomSheet`, and `showConfirmDeleteDialog` protection on all delete actions.
- **Figure 26 — Manage Formula Database (`/admin/formulas`) & Verify Formula Information (`/admin/verify`):** Single-column draft creation with stacked component cards, scrollable `ChoiceChip` status filters, one-tap Copy Formula ID, and separate **Verify** and **Publish** actions.
- **Figure 27 — Manage Formula Requests (`/admin/requests`) & Review Feedback/Reports (`/admin/reviews`):** Queue cards with evidence photos and the centralized `RespondDialog` (`IndustrialDialog`) enforcing a published formula ID when marking a request `Completed`.

---

### VII. Task Analysis

| Step | User Action | System Response |
| :--- | :--- | :--- |
| 1. Open Home | Tap **Search** on the bottom navigation bar, type into the Home quick-search bar, or tap **Scan Paint Label**. | Opens Color Search or Scan Factory Color Code with code entry, OCR viewfinder, and vehicle-browsing shortcut. |
| 2. Find the factory color | Enter a code, capture/select a label photo and confirm the OCR code, or browse by vehicle make/model/year. | Displays matching factory colors. An unmatched search offers **Request Missing Formula**. |
| 3. Select the formula | Open a color result, review shade variants, and choose the variant, paint brand, and product line. | Opens **View Paint Formula** displaying the exact published version, components, source, and TDS status. |
| 4. Set the batch size | Tap **Open Quantity Calculator** in the sticky bottom bar, enter the base paint amount, select a compatible unit (`g`/`kg` or `ml`/`l`), and tap **Calculate Quantities**. | Displays scaled increments and TDS additive ratios. Missing TDS instructions block guided mixing with a `TdsGuardBanner`. |
| 5. Follow the mixing guide | Tap **Start Step-by-Step Mixing**. Read the pour amount and cumulative target on `PrecisionScalePanel`, then tap **Mark Step Complete** (or **Undo Last Step** if needed). | Progress bar and confirmed step count update immediately. Completing all steps enables **Review & Save Mixing Session**. |
| 6. Complete the session | Add optional mixing notes and tap **Complete & Save Session** in the sticky bottom bar. | Saves the formula snapshot and quantities to Firestore Paint Job History, or queues the record in the user-scoped offline outbox and updates live pending count. |
| 7. Check the record | Tap **Library** in the bottom bar → **Paint Job History**, then select the saved record. | Opens **Paint Job Details** showing status, notes, photos, and the saved mixing snapshot. |

#### Alternative & Exception Paths
- **Unreadable code:** Select a clearer photo, edit the recognized text, type the code manually, open **Code Location Guide**, or **Browse Colors by Vehicle**.
- **Formula unavailable:** Tap **Request Missing Formula** and submit vehicle details with optional factory code, preferred brand, and reference photo.
- **Invalid batch or missing TDS instructions:** Calculator enforces positive numeric input and isolates compatible mass/volume unit families; guided mixing stays locked until documented TDS additive ratios exist.

---

### VIII. Use Case

*(Retain Figure 28 — ColorCode Use Case Diagram from the original document; the two actors — **User** and **Admin** — and all seven modules comprising 44 use-case actions remain 100% preserved across the 35 GoRouter routes.)*

- **Account & Access (5 functions):** Register, log in, log out, manage profile/verified email change, reset password.
- **Color Search (4 functions):** Enter factory code, scan paint label (OCR), browse by vehicle, view color variants.
- **Formula & Code Guide (5 functions):** Select paint brand/product line, view published formula, consult code location guide, export formula PDF, print formula.
- **Paint Calculation & Mixing (8 functions):** Enter base quantity & compatible unit, scale base components, compute TDS reducer/hardener ratios, export/print batch, step-by-step guided mixing, confirm step, undo step, complete & save mixing session.
- **Personal Library (8 functions):** Dashboard overview, recent formulas, bookmarked saved formulas, private custom formulas, manual paint job logging, paint job details, 24-hour offline formula downloads, authoritative offline outbox synchronization.
- **Formula Request & Feedback (6 functions):** Submit missing-formula request, track request/submission status, view Admin response & open published formula, submit formula feedback, report incorrect formula, attach reference photos.
- **Administration (8 functions):** Manage user accounts (audited), manage vehicle records, manage paint brands & product lines/TDS, manage factory colors & variants, manage formula drafts, verify & publish formulas (separate actions), manage formula requests, review feedback & error reports.

---

### IX. Conceptual Framework

*(Retain Figure 29 — ColorCode Input–Process–Output (IPO) Model, with one factual correction to the fourth Process bullet:)*

- **Input:** Factory color code, label photo, or vehicle make/model/year; shade variant, paint brand, and product line; batch amount and compatible unit; requests, feedback, reports, and authorized Admin source records.
- **Process:**
  1. Authenticate the account via **Firebase Authentication** and enforce role/status access via **Firestore Security Rules**.
  2. Recognize paint label text via **Tesseract.js** (Web) or **Google ML Kit** (Android) and allow manual code confirmation/editing.
  3. Scale the selected published formula within its unit family, apply documented TDS additive ratios, and track step-by-step mixing confirmations.
  4. Persist online catalog/job/submission records directly to **Cloud Firestore**, upload images directly via **Cloudinary unsigned upload**, and manage per-account 24-hour offline downloads and outbox synchronization locally. *(No separate local HTTPS API is used.)*
- **Output:** Matching colors and published formula versions; scaled component quantities, cumulative targets, and permitted PDF/print sheets; synchronized paint jobs and offline status; request statuses, Admin replies, and audited catalog updates.

---

### X. Gantt Chart

*(Retain the 8-week schedule from Chapter 2, Section X, noting that Weeks 7–8 now include the completed UI/UX Design System Implementation, Official ColorCode Logo Adaptation, Mobile-First Refinement, Automated Regression Testing, and 7-Viewport Chrome QA.)*

---

### XI. Test Cases

The test matrix below distinguishes **automated Flutter logic/widget/regression tests** (`28 / 28` passing via `flutter test`) and **live Chrome QA checks** (`7 / 7` viewports passing) from **signed-in Firebase acceptance checks** that remain pending manual execution with verified test accounts.

#### Core Functional Test Cases (TC-01 to TC-18)

| ID | Scenario | Expected Result | Actual Result | Status |
| :--- | :--- | :--- | :--- | :--- |
| **TC-01** | Valid sign-in | Home dashboard opens with User access. | Live signed-in check pending verified credentials. | Pending (Live Auth) |
| **TC-02** | Invalid sign-in | Live Firebase rejects sign-in and stays on `/login`. | Live Firebase Auth rejected invalid credentials. | **Passed** |
| **TC-03** | Search a known code | Color search lists matching factory color(s). | Live signed-in catalog check pending. | Pending (Live Auth) |
| **TC-04** | Correct a scanned code | OCR parser extracts candidate; edited code drives search. | OCR extraction unit test (`label_ocr_test.dart`) passed; live camera/UI flow pending. | Partial |
| **TC-05** | Browse by vehicle | Only colors linked to selected make/model/year appear. | Live signed-in catalog check pending. | Pending (Live Auth) |
| **TC-06** | Scale a valid batch | 20/30/50 fixture scaled to 250 g yields 50 g, 75 g, 125 g. | `mixing_math_test.dart` passed. | **Passed** |
| **TC-07** | Reject an invalid batch | Rejects zero, negative values, or incompatible unit families. | `mixing_math_test.dart` + `QuantityCalculatorView` unit-family isolation tests passed. | **Passed** |
| **TC-08** | Complete guided mixing | Targets 50 g, 125 g, 250 g; step confirm & undo work cleanly. | `mixing_math_test.dart` + `StepByStepMixingGuideView` widget tests passed; live browser save pending. | Partial |
| **TC-09** | Save and reopen a job | Saved formula, quantities, and notes appear in Paint Job History. | Live signed-in check pending. | Pending (Live Auth) |
| **TC-10** | Request a missing formula | Saved request appears in Requests & Feedback. | Live signed-in check pending. | Pending (Live Auth) |
| **TC-11** | Review a submission (Admin) | Updated status and reply appear to submitting User. | `RespondDialog` widget test passed; live Admin/User round-trip pending. | Partial |
| **TC-12** | Restrict Admin access | Regular User is blocked from `/admin/*` routes and writes. | GoRouter redirect & Firestore rules verified by audit; live check pending. | Pending (Live Auth) |
| **TC-13** | Open a downloaded formula | Permitted download opens offline within 24 hours; expires after 24h. | `offline_store_test.dart` (24h expiration) passed; live offline browser check pending. | Partial |
| **TC-14** | Export and print a formula | PDF builds with version, source, and ordered components. | `formula_pdf_service_test.dart` passed; live browser download/print check pending. | Partial |
| **TC-15** | Block output by source permission | Export/print hidden and offline download refused when disallowed. | Code audit verified; live catalog check pending. | Pending (Live Auth) |
| **TC-16** | Suspend an account (Admin) | Suspended User cannot sign in and sees audit reason. | `_ManageUserDialog` verified; live Auth check pending. | Pending (Live Auth) |
| **TC-17** | Synchronize an offline session | Outbox queues offline job, syncs once without duplicates, updates pending count to 0, isolates accounts. | `qa_regression_test.dart` authoritative offline sync suite (queue, sync, idempotent repeat, partial failure, account isolation, retry) passed; live Firestore sync pending. | Partial |
| **TC-18** | Complete a formula request | Draft formula ID refused; published formula ID accepted. | `RespondDialog` & controller validation verified; live Admin check pending. | Pending (Live Auth) |

#### UI/UX, Responsive & Accessibility QA Test Cases (TC-19 to TC-24 — Added Post-Implementation)

| ID | Scenario | Expected Result | Actual Result | Status |
| :--- | :--- | :--- | :--- | :--- |
| **TC-19** | Static analysis & design token governance | Zero analyzer errors/warnings in redesigned code; tokens match official spec (`4–48dp` spacing, `24dp` sheet, `52–56dp` controls). | `flutter analyze`: **0 issues** in all modified/created files (30 pre-existing `info` hints strictly in untouched protected files). `design_system_standards_test.dart` passed. | **Passed** |
| **TC-20** | Sticky bottom bar & full screen rendering | `StickyBottomActionBar` preserves full `Scaffold.body` height on Formula, Calculator, Mixing Guide, and Review screens. | `qa_regression_test.dart` verified full body rendering and bottom CTA placement (`dy > 680` on `390×844`). | **Passed** |
| **TC-21** | Personal Library bottom sheet overflow & accessibility | All 5 Personal Library destinations render without overflow across `320×568`, `360×800`, `390×844`, `768×1024`, and `1.4×` text scale. | `design_system_standards_test.dart` passed with **0 RenderFlex overflows**; 5th item scrolled and tapped cleanly. | **Passed** |
| **TC-22** | Keyboard-open bottom sheets & narrow dialogs | `IndustrialBottomSheet` (with `240px` keyboard inset) and `IndustrialDialog` / `RespondDialog` (`1.35×` text scale) render on `320×568` with zero overflow. | `design_system_standards_test.dart` passed with **0 overflow exceptions**. | **Passed** |
| **TC-23** | Shared button hierarchy & states | All 5 button variants enforce `48–56dp` heights, `20dp` icons, loading spinners, and disabled states. | `design_system_standards_test.dart` passed. | **Passed** |
| **TC-24** | Live Chrome 7-viewport visual & branding QA | `/login`, `/register`, `/reset-password` render cleanly across `320×568`, `360×800`, `375×812`, `390×844`, `412×915`, `430×932`, and `768×1024` with `ColorCode` title & `favicon.png?v=2`. | Live Chrome QA at `http://127.0.0.1:8099` passed: `0` console errors, `0` RenderFlex warnings, `50/50` HTTP `200` requests, crisp adapted ColorCode logos, and centered `430dp` portrait layout on `768×1024`. | **Passed** |

---

## Chapter 3: Demonstrating the Mobile Application

### XII. User Interface Manual

Start ColorCode locally with `flutter run -d chrome --web-port 3000` and open `http://localhost:3000` in Google Chrome using the **Device Toolbar** set to **`390 × 844`** to demonstrate the mobile layout (Android smartphones are the primary target platform).

#### Create an Account and Sign In (Figures 1–4)
1. On **Sign In**, tap **Create account**. Enter your full name, email address, and a password of at least 6 characters (with confirmation), then tap **Create account**. ColorCode opens **Home** and sends a verification email.
2. On later visits, enter your email and password and tap **Sign In**. Technicians open **Home**; authorized Admins open the **Administration** console. Suspended or removed accounts remain on Sign In and display the recorded reason.
3. If you forget your password, tap **Forgot password?**, enter your account email, and tap **Send Reset Link**.

#### Find a Color and Select a Formula (Figures 5–10)
1. From **Home**, enter a factory color code directly in the search card, tap **Scan Paint Label**, or use the **Search** tab on the bottom navigation bar.
2. On **Scan Factory Color Code**, tap **Use Camera** (Android) or **Choose Photo**, then tap **Read Paint Label**. Tap a recognized candidate chip (or type manually), verify the code in **Confirm or edit paint code**, and tap **Search This Code**.
3. To search without a label, tap **By Vehicle** on Home (or **Browse by Vehicle** on Search), select Make, Model, and Year, and tap **Browse Colors**. Open a color to view its recorded variants and select the variant, paint brand, and product line to open **View Paint Formula**.

#### Calculate, Mix, and Save Paint Work (Figures 10–13)
1. On **View Paint Formula**, review the published version, `ColorCodeBadge`, source attribution, TDS verification status, and ordered components, then tap **Open Quantity Calculator** in the sticky bottom bar.
2. On **Quantity Calculator**, enter the base paint amount, select a compatible unit (`g`/`kg` for mass formulas; `ml`/`l` for volume formulas), and tap **Calculate Quantities**.
3. Review the scaled increments and TDS additive ratios. When eligible, tap **Start Step-by-Step Mixing** in the sticky bottom bar.
4. On **Step-by-Step Mixing Guide**, read the pour increment and cumulative target on `PrecisionScalePanel` and tap **Mark Step Complete** after each pour. Tap **Undo Last Step** if you need to step back.
5. After confirming all steps, tap **Review & Save Mixing Session**, add optional mixing notes, and tap **Complete & Save Session**. Without an internet connection, the session is queued locally for synchronization.

#### Manage Personal Library, Jobs & Offline Records (Figures 14–18)
1. Tap **Library** in the bottom navigation bar to open the **Personal Library** sheet and choose **Recent Formulas**, **Saved Formulas**, **Offline Formulas & Sync**, **Custom Formulas**, or **Paint Job History**.
2. Tap **Bookmark** on any published formula to save it to **Saved Formulas**.
3. In **Custom Formulas**, tap the **New Formula** FAB to open the **Create Personal Formula** bottom sheet, enter the color name, measurement unit, components, and optional photo, and tap **Save Personal Formula**.
4. In **Paint Job History**, filter by **All**, **Mixing**, or **Manual**, tap a job to inspect its full snapshot, or tap the **Record Paint Job** FAB to log a manual job with optional before/after photos.
5. In **Offline Formulas & Sync**, enable **Allow offline access** while signed in online. On permitted formulas, tap **Offline Download** (valid for 24 hours). After reconnecting, tap **Synchronize offline records**; once synced, the pending count returns to `0`, the Dashboard banner disappears, and Offline Formulas displays **"All records are synchronized."**

#### Requests, Profile, and Administration (Figures 19–27)
1. Tap **Request Code** on Home (or the **Request** FAB on **Requests**) to submit a missing-formula request with vehicle details, optional code/brand, and optional photo.
2. Open the **Requests** tab to track **Requests**, **Feedback**, and **Reports**, read Admin responses, or tap **Open published formula** on completed requests.
3. From **View Paint Formula**, use **Feedback** or **Report** to submit version-linked comments or error reports.
4. Tap the profile avatar on **Home** to open **My Profile**, update your display name or photo, initiate a verified email change, or sign out.
5. As an authorized **Admin**, use the **Administration** 2-column mobile console to manage **Vehicles** (via the **Add Vehicle** sheet), **Paint Brands & Product Lines (TDS)**, **Factory Colors & Variants**, **Formula Database**, **Verify & Publish Formulas**, **Formula Requests**, **Feedback & Reports** (via `RespondDialog`), and **User Accounts** (via audited `_ManageUserDialog`).

---

### XIII. Feature Highlights

- **Industrial Mobile-First Design System:** Unified Deep Petrol Teal (`#052E34` / `#0A4D56`), Ochre Yellow (`#E5A910`), and Alabaster White (`#F7F6F2`) visual identity with official adapted ColorCode logos, tabular monospace measurements, `52–56dp` shop-floor touch targets, sticky thumb-zone action bars, and adaptive keyboard-safe bottom sheets and dialogs.
- **Account & Access:** Verified email/password authentication, password recovery, profile management, and role-based routing with audited Admin suspension/reactivation.
- **Color Search & Label OCR:** Direct factory code search, platform-native OCR (ML Kit on Android, Tesseract.js on Web) with editable confirmation, vehicle browsing, and untouched automotive swatch display.
- **Formula & Code Guide:** Exact published formula versions, code location guidance, mandatory demo/TDS safety banners, and source-permission-controlled PDF export, printing, and offline downloads.
- **Paint Calculation & Guided Mixing:** Unit-family-isolated scaling (`g`/`kg` vs `ml`/`l`), documented TDS additive ordering, high-contrast `PrecisionScalePanel` cumulative targets, undo support, and mixing session snapshots.
- **Personal Library & Authoritative Offline Sync:** One-tap bottom sheet access to Recent, Saved, Offline, Custom, and Job History screens, 24-hour user-scoped offline downloads, and real-time synchronized outbox status across Dashboard and Offline Formulas.
- **Formula Request, Feedback & Administration:** End-to-end missing-formula requests, version-linked error reports, separate draft/verify/publish workflow, and audited account governance.

#### Classroom Demonstration Note
Use a verified development account for the live Chrome walkthrough at `390 × 844`. Catalog lookup and mixing depend on authorized published records (or demo-labeled synthetic fixtures displaying the mandatory `DemoDataBanner`). Automated tests (`28/28` passing) and 7-viewport Chrome QA verify the design system, layout integrity, calculator logic, PDF generation, OCR parsing, and offline synchronization mechanics; live signed-in Firebase acceptance cases (`TC-01`, `TC-03`, `TC-05`, `TC-09`, `TC-10`, `TC-12`, `TC-15`, `TC-16`, `TC-18`) can be demonstrated directly during the live classroom walkthrough.
