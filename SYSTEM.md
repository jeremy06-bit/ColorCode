# ColorCode (`colorcode_v2`) — Full System Documentation

**Version:** `1.0.0+1`  
**Platform:** Flutter (Dart SDK `^3.14.0`, Material 3)  
**Backend & Cloud Services:** Firebase (Authentication, Cloud Firestore) & Cloudinary  
**Firebase Project ID:** `colorcode-87805` (Configured for Android & Web; multi-platform Flutter template)

---

## 1. System Overview

**ColorCode** is a cross-platform automotive refinishing and paint formula management system built with Flutter and Firebase. It enables automotive painters, technicians, and DIY users to:

- Locate factory paint color codes via **prefix search**, **camera/photo OCR label scanning**, **vehicle make/model/year browsing**, or **manufacturer code location guides**.
- Inspect verified, published paint formulas across different **color variants**, **paint brands**, and **product lines**.
- Calculate scaled batch quantities, TDS-backed **reducer and hardener additives**, and **cumulative scale weights** with strict unit-family validation.
- Follow an interactive **step-by-step guided mixing workflow** and record completed mixing sessions or manual paint jobs.
- Maintain a **personal library** (recent formulas, bookmarks, custom formulas, paint job history) with **user-scoped offline access** (24-hour formula downloads and an idempotent offline sync outbox).
- Export and print **PDF formula sheets and batch mixing sheets**.
- Submit **missing formula requests**, **formula feedback**, and **incorrect formula reports**, with real-time status tracking and administrator responses.
- Operate a full **Administration console** for managing vehicles, paint brands, product lines, factory colors, color variants, formula drafting, two-stage verification/publishing, user submissions, and user accounts.

---

## 2. Technology Stack & Dependencies

| Category | Package / Technology | Version | Purpose |
| :--- | :--- | :--- | :--- |
| **Framework** | Flutter / Dart SDK | Dart `^3.14.0` | Cross-platform UI & business logic (Material 3, `Colors.deepOrange` seed) |
| **UI Components** | `material_ui`, `cupertino_icons` | `^1.1.0`, `^1.0.8` | UI widgets & icons |
| **State Management** | `provider` | `^6.1.5+1` | `MultiProvider` + `ChangeNotifier` controllers |
| **Routing** | `go_router` | `^18.1.5` | Declarative URL routing, path/query params, auth & RBAC redirects |
| **Authentication** | `firebase_auth`, `firebase_core` | `^7.1.0`, `^5.2.0` | Email/password auth, email verification, password reset, reauthentication |
| **Database** | `cloud_firestore` | `^7.2.0` | Real-time NoSQL database with local persistence enabled (`persistenceEnabled: true`) |
| **Image Hosting** | `cloudinary_public`, `image_picker` | `^0.23.1`, `^1.2.4` | Image capture/selection and unsigned Cloudinary uploads |
| **OCR (Mobile)** | `google_mlkit_text_recognition` | `^1.0.3` | On-device Latin script OCR for Android/iOS paint label photos |
| **OCR (Web)** | `Tesseract.js` (CDN) | `5.1.1` | Browser-side English OCR via JS interop (`window.colorcodeOcr`) |
| **PDF & Printing** | `pdf`, `printing` | `^3.13.1`, `^5.15.1` | A4 PDF formula/batch sheet generation, sharing/downloading, and printing |
| **Local Storage** | `shared_preferences` | `^2.5.6` | User-scoped offline formula cache (24h TTL) and offline record outbox |
| **Linting & Testing** | `flutter_test`, `flutter_lints` | SDK, `^6.0.0` | Unit tests and static analysis rules |

---

## 3. System Architecture

ColorCode uses a **Feature-First Layered Architecture** combining **Provider (`ChangeNotifier`) Controllers**, **Domain Services**, **Immutable Data Models**, and **Declarative GoRouter Navigation**.

```mermaid
flowchart TD
    subgraph Client ["Flutter Client Application (Android / Web / Desktop)"]
        Router["GoRouter (app_router.dart)<br/>Auth & Admin Role Guards"]
        Views["Feature Views (32 Screens)"]
        Controllers["Provider Controllers (7 ChangeNotifiers)"]
        Services["Domain & Core Services"]
        Models["Immutable Models"]
    end

    subgraph Local ["On-Device / Browser Services"]
        SP["SharedPreferences<br/>(OfflineStoreService: 24h Cache & Outbox)"]
        FBCache["Firestore Offline Persistence"]
        OCR["Platform OCR<br/>Mobile: ML Kit | Web: Tesseract.js"]
        PDF["PDF & Printing Engine<br/>(FormulaPdfService)"]
    end

    subgraph Cloud ["External Cloud Services"]
        Auth["Firebase Authentication"]
        DB["Cloud Firestore<br/>(11 Collections + 4 User Subcollections)"]
        CDN["Cloudinary Media CDN<br/>(Swatches, Profiles, Jobs, Requests, Reports)"]
    end

    Router --> Views
    Views <--> Controllers
    Controllers --> Services
    Services --> Models
    Services --> Auth
    Services --> DB
    Services --> CDN
    Services --> SP
    Services --> OCR
    Services --> PDF
    DB <--> FBCache
```

### 3.1 Initialization & Dependency Injection

1. **`lib/main.dart`**:
   - Calls `WidgetsFlutterBinding.ensureInitialized()`.
   - Initializes Firebase via `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`.
   - Enables Firestore offline cache: `FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true)`.
   - Launches `ColorCodeApp`.
2. **`lib/app.dart`**:
   - Instantiates `AccountAccessController(AccountAccessService())` and passes it as `refreshListenable` to `buildRouter(_auth)`.
   - Registers all 7 feature controllers in `MultiProvider`:
     - `AccountAccessController`
     - `AdministrationController`
     - `FormulaRequestFeedbackController`
     - `ColorSearchController`
     - `FormulaCodeGuideController`
     - `PaintCalculationMixingController`
     - `PersonalLibraryController`
   - Configures `MaterialApp.router` with title `'ColorCode'` and Material 3 theme seeded with `Colors.deepOrange`.

### 3.2 Directory Structure

```text
colorcode_v2/
├── lib/
│   ├── main.dart                                   # Entry point, Firebase init, Firestore persistence
│   ├── app.dart                                    # Root ColorCodeApp, MultiProvider, MaterialApp.router
│   ├── firebase_options.dart                       # Generated FlutterFire config (Android & Web)
│   ├── core/
│   │   ├── config/cloudinary_config.dart           # Cloudinary cloudName & uploadPreset
│   │   ├── router/app_router.dart                  # All 32 GoRouter routes & redirect guards
│   │   ├── services/
│   │   │   ├── cloudinary_service.dart             # Singleton image upload service (bytes-based)
│   │   │   └── offline_store_service.dart          # User-scoped SharedPreferences cache & outbox
│   │   ├── utils/time_utils.dart                   # Timestamp conversion, sorting & date formatting
│   │   └── widgets/respond_dialog.dart             # Shared Admin response modal dialog
│   └── features/
│       ├── account_access/                         # Auth, profile, email change
│       ├── administration/                         # Admin CRUD, verification, moderation, users
│       ├── color_search/                           # Code search, vehicle browse, variants, OCR
│       ├── formula_code_guide/                     # Brand/line selection, formula view, PDF, guides
│       ├── formula_request_feedback/               # Requests, feedback, issue reports, tracking
│       ├── paint_calculation_mixing/               # Scaling calculator, guided mixing, session save
│       └── personal_library/                       # Dashboard, recent, bookmarks, custom, jobs, offline
├── test/
│   ├── formula_pdf_service_test.dart               # PDF header/generation verification
│   ├── label_ocr_test.dart                         # OCR candidate extraction unit tests
│   └── paint_calculation_mixing_service_test.dart  # Scaling, additive, unit conversion, format tests
├── tool/
│   └── scaffold.dart                               # Non-destructive feature module scaffolding script
├── web/index.html                                  # Web bootstrap + Tesseract.js v5.1.1 OCR bridge
└── android/app/src/main/AndroidManifest.xml        # Android manifest configuration
```

---

## 4. Roles, Authentication & Route Guarding

### 4.1 User Roles & Account Statuses

| Field | Allowed Values | Behavior |
| :--- | :--- | :--- |
| `role` | `user` (default), `admin` | Determines home landing route (`/home` vs `/admin`) and grants access to `/admin/*` routes. |
| `status` | `active` (default), `suspended`, `deleted` | Non-active users are immediately signed out on auth state change and shown a `blockedMessage` (including `statusReason`) on `/login`. |

### 4.2 Authentication Lifecycle

- **Registration (`/register`)**: Creates Firebase Auth user, updates display name, creates `users/{uid}` document (`role: 'user'`, `status: 'active'`, `createdAt`), and sends a Firebase email verification link.
- **Profile Auto-Sync**: On login (`fetchOrCreateProfile`), if the Firestore profile is missing it is auto-created. If the user's verified Firebase Auth email differs from Firestore's stored email (after a verified email change), Firestore is automatically updated.
- **Email Change (`/profile`)**: Reauthenticates the user with `EmailAuthProvider.credential` and invokes `verifyBeforeUpdateEmail(newEmail)`. The email only updates once the user opens the verification link.
- **Password Reset (`/reset-password`)**: Sends Firebase password reset email via `sendPasswordResetEmail`.

### 4.3 Route Guard Logic (`app_router.dart`)

```mermaid
flowchart TD
    Start["Navigation Attempt"] --> Loading{"auth.loading?"}
    Loading -- Yes --> Stay["Allow current route (wait)"]
    Loading -- No --> LoggedIn{"auth.isLoggedIn?"}
    LoggedIn -- No --> IsPublic1{"Route in<br/>/login, /register, /reset-password?"}
    IsPublic1 -- Yes --> Allow1["Allow"]
    IsPublic1 -- No --> ToLogin["Redirect -> /login"]
    LoggedIn -- Yes --> IsPublic2{"Is public auth route?"}
    IsPublic2 -- Yes --> IsAdmin1{"auth.isAdmin?"}
    IsAdmin1 -- Yes --> ToAdmin["Redirect -> /admin"]
    IsAdmin1 -- No --> ToHome1["Redirect -> /home"]
    IsPublic2 -- No --> AdminRoute{"Path starts with /admin?"}
    AdminRoute -- Yes --> IsAdmin2{"auth.isAdmin?"}
    IsAdmin2 -- No --> ToHome2["Redirect -> /home"]
    IsAdmin2 -- Yes --> Allow2["Allow"]
    AdminRoute -- No --> Allow3["Allow"]
```

---

## 5. Complete Routing Table

| Route Path | Parameters | View Class | Access | Description |
| :--- | :--- | :--- | :--- | :--- |
| `/login` | — | `LogInView` | Public | User/Admin sign-in; displays blocked-account notices |
| `/register` | — | `RegisterAccountView` | Public | New account creation + email verification dispatch |
| `/reset-password` | — | `ResetPasswordView` | Public | Password reset email trigger |
| `/home` | — | `ViewDashboardView` | Auth | User home dashboard (search, library, 3 recent formulas, 3 latest jobs) |
| `/profile` | — | `ManagePersonalProfileView` | Auth | Edit name, upload profile photo, initiate verified email change, sign out |
| `/search-code` | `?code=` (query) | `SearchByFactoryColorCodeView` | Auth | Prefix search on factory color codes (accepts prefilled OCR code) |
| `/scan-code` | — | `ScanFactoryColorCodeView` | Auth | Capture/pick paint label photo, run OCR, select code candidate |
| `/browse-vehicle` | — | `BrowseColorsByVehicleView` | Auth | Cascading Make → Model → Year vehicle color browser |
| `/color/:id` | `id` (path) | `ColorVariantFinderView` | Auth | Displays factory color, swatch variants, and published formulas |
| `/color/:id/select` | `id` (path) | `PaintBrandSelectionView` | Auth | Cascading Variant → Paint Brand → Product Line selector |
| `/formula/:id` | `id` (path) | `ViewPaintFormulaView` | Auth | Formula details, ordered components, PDF/print, bookmark, offline download |
| `/code-guide` | — | `ViewCodeLocationGuideView` | Auth | Vehicle make selector showing where factory paint code plates are located |
| `/calculate/:formulaId` | `formulaId` (path) | `QuantityCalculatorView` | Auth | Online batch calculator (loads formula + product line from Firestore) |
| `/calculate-offline` | `preloaded: true` | `QuantityCalculatorView` | Auth | Offline batch calculator (uses in-memory downloaded formula & product line) |
| `/mixing-guide` | — | `StepByStepMixingGuideView` | Auth | Interactive step-by-step scale guide with progress bar, confirm & undo |
| `/mixing-review` | — | `CompleteMixingSessionView` | Auth | Final summary, optional mixing notes, save online or queue to offline outbox |
| `/library/recent` | — | `ViewRecentFormulasView` | Auth | Up to 20 recently viewed formulas |
| `/library/saved` | — | `ViewSavedFormulasView` | Auth | Bookmarked formulas with quick removal |
| `/library/offline` | — | `OfflineSavedFormulasView` | Auth | Offline toggle, 24h downloaded formulas list, manual outbox sync trigger |
| `/library/custom` | — | `SaveCustomFormulaView` | Auth | Create, view, and delete personal custom paint formulas with photos |
| `/library/jobs` | — | `PaintJobHistoryView` | Auth | Filterable (`all` / `mixing` / `manual`) job history + record manual job sheet |
| `/jobs/:id` | `id` (path) | `ViewPaintJobDetailsView` | Auth | Detailed view of a mixing snapshot or manual job (including before/after photos) |
| `/request-formula` | — | `MissingFormulaRequestView` | Auth | Request a missing vehicle/color formula with optional reference photo |
| `/requests` | — | `TrackRequestStatusView` | Auth | 3-tab tracker (Requests, Feedback, Reports) with admin replies & formula links |
| `/formula/:id/feedback` | `id` (path) | `FormulaFeedbackView` | Auth | Submit general feedback tied to a specific formula & version |
| `/formula/:id/report` | `id` (path) | `ReportIncorrectFormulaView` | Auth | Report formula issue by category with optional reference photo |
| `/admin` | — | `AdministrationMenuView` | Admin | Central menu linking all 8 administrative workflows + profile/logout |
| `/admin/vehicles` | — | `ManageVehicleRecordsView` | Admin | Add & delete vehicle records (make, model, year, market) |
| `/admin/brands` | — | `ManagePaintBrandsView` | Admin | Add/delete paint brands & product lines (with reducer/hardener ratios & TDS) |
| `/admin/variants` | — | `ManageColorVariantsView` | Admin | Add/delete factory colors (linked to vehicles) & color variants with swatches |
| `/admin/formulas` | — | `ManageFormulaDatabaseView` | Admin | Author draft formulas with components, source, demo flag, export permission |
| `/admin/verify` | — | `VerifyFormulaInformationView` | Admin | Review all formulas; transition `draft` → `verified` → `published`, or delete |
| `/admin/requests` | — | `ManageFormulaRequestsView` | Admin | Review & respond to missing formula requests; attach published formula ID |
| `/admin/reviews` | — | `ReviewFormulaFeedbackAndReportsView` | Admin | 2-tab moderation queue for user feedback and issue reports |
| `/admin/users` | — | `ManageUserAccountsView` | Admin | Search/filter accounts; rename, suspend, remove, or reactivate with audit reason |

---

## 6. Feature Modules Breakdown

### 6.1 Account Access (`lib/features/account_access/`)
- **Models:** `AppUserModel`
- **Service:** `AccountAccessService`
- **Controller:** `AccountAccessController`
- **Views:** `LogInView`, `RegisterAccountView`, `ResetPasswordView`, `ManagePersonalProfileView`
- **Key Logic:**
  - Listens continuously to `FirebaseAuth.instance.authStateChanges()`.
  - Enforces account status (`active` vs `suspended`/`deleted`) upon login; forces sign-out if blocked.
  - Uploads profile photos via Cloudinary (`colorcode/profiles`, max width `800px`, quality `80%`).

### 6.2 Color Search & Label OCR (`lib/features/color_search/`)
- **Models:** `VehicleModel`, `FactoryColorModel`, `ColorVariantModel`
- **Services:** `ColorSearchService`, `label_ocr_service.dart` (conditional export: `label_ocr_mobile.dart`, `label_ocr_web.dart`, `label_ocr_stub.dart`)
- **Controller:** `ColorSearchController`
- **Views:** `SearchByFactoryColorCodeView`, `BrowseColorsByVehicleView`, `ColorVariantFinderView`, `ScanFactoryColorCodeView`
- **Key Logic:**
  - **Code Prefix Search:** Uppercases query `c` and queries Firestore with `code >= c` and `code < '$c\uf8ff'`.
  - **Vehicle Browsing:** Fetches vehicles, builds sorted unique dropdown lists for `make` → `model` → `year`, then queries `factory_colors` where `vehicleIds` contains matching vehicle IDs and merges results by ID.
  - **Cross-Platform OCR Pipeline:**
    - *Mobile (`dart.library.io`):* Uses `google_mlkit_text_recognition` (`TextRecognitionScript.latin`) on `InputImage.fromFilePath(file.path)`. Camera capture is available on non-web platforms.
    - *Web (`dart.library.js_interop`):* Encodes picked image bytes as base64 JPEG data URL and calls `window.colorcodeOcr(dataUrl)` backed by `Tesseract.js 5.1.1` (`eng`) in `web/index.html`.
    - *Fallback (`label_ocr_stub.dart`):* Throws `UnsupportedError`.
    - *Candidate Extraction (`extractCodeCandidates`):* Uppercases raw OCR text, splits on delimiters `[\s/\\:;,|()\[\]]+`, strips non-`[A-Z0-9\-]` characters, retains unique tokens of length **2–8** containing **at least one digit**, and returns up to **10 candidates** as tappable `ActionChip`s.

### 6.3 Formula & Code Guide (`lib/features/formula_code_guide/`)
- **Models:** `PaintBrandModel`, `ProductLineModel`, `FormulaComponentModel`, `PaintFormulaModel`, `CodeGuideModel`
- **Services:** `FormulaCodeGuideService`, `FormulaPdfService`
- **Controller:** `FormulaCodeGuideController`
- **Views:** `PaintBrandSelectionView`, `ViewPaintFormulaView`, `ViewCodeLocationGuideView`
- **Key Logic:**
  - **Brand/Line Selection:** Streams published formulas for a `colorId` and narrows via cascading dropdowns: `Variant` (defaults to `Standard (no variant)` when empty) → `Paint Brand` → `Product Line`. If multiple published versions exist, the **highest `version`** wins.
  - **View Paint Formula:** Auto-records the view into `recent_formulas` silently. Displays a prominent amber **DEMO DATA ONLY** banner if `isDemo == true`, lists components in mixing order, computes total weight/volume when units are uniform, and conditionally shows Export/Print controls based on `exportAllowed`.
  - **PDF Generation (`FormulaPdfService`):**
    - Builds A4 PDFs with header, demo warning banner (if `isDemo`), formula metadata, structured table (`# | Component | Amount` for formula sheets; `# | Component | Add | Scale should read` for batch mixing sheets), and a mandatory reference/TDS/spray-out disclaimer footer.
    - Filename format: `ColorCode-<colorCode>-<brandName>-<productLineName>-(formula|batch).pdf`.
    - Export uses `Printing.sharePdf`; Print uses `Printing.layoutPdf`.

### 6.4 Paint Calculation & Mixing (`lib/features/paint_calculation_mixing/`)
- **Models:** `MixingStepModel`, `MixingSessionModel`
- **Service:** `PaintCalculationMixingService`
- **Controller:** `PaintCalculationMixingController`
- **Views:** `QuantityCalculatorView`, `StepByStepMixingGuideView`, `CompleteMixingSessionView`
- **Pure Mathematical Functions:**
  - `scale(parts, baseAmount)`: Validates `baseAmount > 0`; scales each part proportionally: `baseAmount * part / sum(parts)`.
  - `additive(baseAmount, ratio)`: Computes `baseAmount * ratio` for Reducer and Hardener using ratios from the formula's `ProductLineModel`.
  - `cumulative(amounts)`: Running sum representing target digital scale reading after each pour.
  - `convert(amount, from, to)`: Converts strictly within unit families:
    - Mass: `g` (`1.0`), `kg` (`1000.0`)
    - Volume: `ml` (`1.0`), `l` (`1000.0`)
    - Cross-family conversion (e.g., `ml` to `g`) throws `ArgumentError`.
  - `format(v)`: Formats to up to 2 decimal places, trimming trailing zeros (e.g., `62.50` → `"62.5"`, `50.00` → `"50"`).
- **Safety & Workflow Rules:**
  - Rejects formulas with mixed component units.
  - Rounds scaled quantities to 2 decimal places before computing cumulative readings so displayed additions match displayed scale targets.
  - **Guided Mixing Block Guard:** Sets `blockReason` (disabling "Start mixing guide") if `productLine == null` OR `productLine.tdsSource.trim().isEmpty`.
  - **Step-by-Step Guide:** Displays progress bar, current component amount, cumulative target scale reading, tare reminder, **Mark step complete**, and **Undo last step**.
  - **Session Saving:** Requires all steps confirmed. Creates a self-contained snapshot (`MixingSessionModel`) so future formula edits never alter historical jobs. Uses a client-generated Firestore document ID with an **8-second timeout**; on `TimeoutException`, queues the record in `OfflineStoreService` (`paint_jobs`) for later idempotent sync.

### 6.5 Personal Library & Offline Mode (`lib/features/personal_library/`)
- **Models:** `SavedFormulaModel`, `CustomFormulaModel`, `PaintJobModel`, `OfflineFormulaModel`
- **Service:** `PersonalLibraryService`
- **Controller:** `PersonalLibraryController`
- **Views:** `ViewDashboardView`, `ViewRecentFormulasView`, `ViewSavedFormulasView`, `SaveCustomFormulaView`, `PaintJobHistoryView`, `ViewPaintJobDetailsView`, `OfflineSavedFormulasView`
- **Key Logic:**
  - **Dashboard:** Entry hub with quick navigation actions plus live previews of the 3 most recently opened formulas and 3 latest paint jobs.
  - **Bookmarks & Recents:** Stored per user in `saved_formulas` and `recent_formulas` subcollections keyed by `formulaId`.
  - **Custom Formulas:** User-authored personal formulas with chosen unit (`g`, `kg`, `ml`, `l`), dynamic component rows, and optional Cloudinary photo (`colorcode/custom_formulas`).
  - **Paint Job History:** Unified feed of both `mixing` (from guided sessions) and `manual` (logged via modal bottom sheet with optional `before` and `after` photos in `colorcode/paint_jobs`) records, filterable by type.
  - **Offline Mode:**
    - Opt-in per user via `"Allow offline access on this device"` switch.
    - Downloading a formula requires offline access enabled AND `formula.exportAllowed == true`; saves both the formula JSON and its `ProductLineModel` locally in `SharedPreferences`.
    - Downloads automatically **expire after 24 hours** (`OfflineStoreService.downloadLifetime`); expired entries are pruned on read and cannot launch calculations.
    - Users can run the full Quantity Calculator & Guided Mixing workflow offline via `/calculate-offline`.
    - **Synchronize Offline Records:** Iterates through the local user-scoped outbox, writes each record back to Firestore using its original pre-generated document ID (preventing duplicates) with `syncedFromOffline: true`, and removes successfully synced entries from the outbox.

### 6.6 Formula Requests & Feedback (`lib/features/formula_request_feedback/`)
- **Models:** `FormulaRequestModel`, `FormulaFeedbackModel`, `FormulaReportModel`
- **Service:** `FormulaRequestFeedbackService`
- **Controller:** `FormulaRequestFeedbackController`
- **Views:** `MissingFormulaRequestView`, `FormulaFeedbackView`, `ReportIncorrectFormulaView`, `TrackRequestStatusView`
- **Key Logic:**
  - **Missing Formula Request:** Captures vehicle (`make`, `model`, `year`), optional color code, optional preferred brand, and optional photo (`colorcode/requests`). Status starts at `'Pending'`.
  - **Formula Feedback:** Captures free-text feedback tied to `formulaId`, `formulaLabel`, and `formulaVersion`. Status starts at `'Open'`.
  - **Report Incorrect Formula:** Captures issue category (`Incorrect quantity`, `Missing component`, `Incorrect vehicle information`, `Unexpected color result`, `Other`), description, and optional photo (`colorcode/reports`). Status starts at `'Open'`.
  - **Tracking:** Client-side newest-first sorting (`newestFirstKey`) avoids needing custom composite Firestore indexes. When a request is `'Completed'` with a `publishedFormulaId`, an `"Open published formula"` button links directly to `/formula/:id`.

### 6.7 Administration (`lib/features/administration/`)
- **Service:** `AdministrationService`
- **Controller:** `AdministrationController`
- **Views:** `AdministrationMenuView`, `ManageVehicleRecordsView`, `ManagePaintBrandsView`, `ManageColorVariantsView`, `ManageFormulaDatabaseView`, `VerifyFormulaInformationView`, `ManageFormulaRequestsView`, `ReviewFormulaFeedbackAndReportsView`, `ManageUserAccountsView`
- **Key Logic:**
  - **Catalog Management:** Real-time Firestore CRUD streams for vehicles, paint brands, product lines (including `reducerRatio`, `hardenerRatio`, `tdsSource`), factory colors (auto-uppercased codes), and color variants (with Cloudinary swatch uploads to `colorcode/swatches`).
  - **Formula Governance:**
    - Drafting always sets `status: 'draft'` and `version: 1`.
    - Verification sets `status: 'verified'`, `verifiedBy`, and `verifiedAt`.
    - Publishing runs inside a **Firestore Transaction** (`_db.runTransaction`) that throws `StateError` unless `status == 'verified'`, then sets `status: 'published'` and `publishedAt`.
    - Published formulas cannot be deleted from the verification screen (`if (f.status != 'published')`).
  - **Request Completion Integrity:** Setting a formula request to `'Completed'` requires a `publishedFormulaId` that is verified against Firestore to exist and have `status == 'published'`.
  - **User Account Governance:** Search by name/email, filter by status (`all` / `active` / `suspended` / `deleted`). Every administrative action (`name`, `suspend`, `remove`, `reactivate`) requires a non-empty `reason` and records audit metadata (`lastChangeReason`, `lastChangedBy`, `lastChangedAt`). Admins are blocked from suspending or removing their own account.

---

## 7. Cloud Firestore Data Model

### 7.1 Entity-Relationship Diagram

```mermaid
erDiagram
    USERS ||--o{ SAVED_FORMULAS : bookmarks
    USERS ||--o{ RECENT_FORMULAS : views
    USERS ||--o{ CUSTOM_FORMULAS : owns
    USERS ||--o{ PAINT_JOBS : records
    USERS ||--o{ FORMULA_REQUESTS : submits
    USERS ||--o{ FORMULA_FEEDBACK : submits
    USERS ||--o{ FORMULA_REPORTS : submits

    VEHICLES }o--o{ FACTORY_COLORS : "linked via vehicleIds[]"
    FACTORY_COLORS ||--o{ COLOR_VARIANTS : has
    FACTORY_COLORS ||--o{ FORMULAS : "referenced by colorId"
    COLOR_VARIANTS |o--o{ FORMULAS : "optional variantId"
    PAINT_BRANDS ||--o{ PRODUCT_LINES : contains
    PAINT_BRANDS ||--o{ FORMULAS : "referenced by brandId"
    PRODUCT_LINES ||--o{ FORMULAS : "referenced by productLineId"

    FORMULAS ||--o{ FORMULA_FEEDBACK : receives
    FORMULAS ||--o{ FORMULA_REPORTS : receives
    FORMULAS |o--o{ FORMULA_REQUESTS : "fulfills via publishedFormulaId"
```

### 7.2 Top-Level Collections (11 Collections)

| Collection | Key Fields & Types | Notes / Indexing |
| :--- | :--- | :--- |
| **`users`** (doc ID = Firebase `uid`) | `name` (String), `email` (String), `role` (`'user'` \| `'admin'`), `status` (`'active'` \| `'suspended'` \| `'deleted'`), `statusReason` (String), `photoUrl` (String?), `lastChangeReason` (String?), `lastChangedBy` (String?), `lastChangedAt` (Timestamp?), `createdAt` (Timestamp) | Created on registration or first login; audited on admin changes. |
| **`vehicles`** | `make` (String), `model` (String), `year` (String), `market` (String), `createdAt` (Timestamp) | Ordered by `make` in admin views. |
| **`factory_colors`** | `code` (String, UPPERCASE), `name` (String), `vehicleIds` (`List<String>`), `createdAt` (Timestamp) | Prefix-queried on `code`; `arrayContains` queried on `vehicleIds`. |
| **`color_variants`** | `colorId` (String), `description` (String), `swatchUrl` (String?), `createdAt` (Timestamp) | Queried by `colorId`. |
| **`paint_brands`** | `name` (String), `createdAt` (Timestamp) | Ordered by `name`. |
| **`product_lines`** | `brandId` (String), `name` (String), `reducerRatio` (double), `hardenerRatio` (double), `tdsSource` (String), `createdAt` (Timestamp) | Ratios are parts per 1 part base paint; non-empty `tdsSource` required for guided mixing. |
| **`formulas`** | `colorId`, `colorCode`, `variantId`, `variantName`, `brandId`, `brandName`, `productLineId`, `productLineName`, `status` (`'draft'` \| `'verified'` \| `'published'`), `source` (String), `version` (int), `isDemo` (bool), `exportAllowed` (bool), `components` (`List<{name, amount, unit}>`), `verifiedBy` (String?), `verifiedAt` (Timestamp?), `publishedAt` (Timestamp?), `updatedAt` (Timestamp) | Denormalizes labels (`colorCode`, `brandName`, etc.) for fast display. Users only query `status == 'published'`. |
| **`code_guides`** | `make` (String), `location` (String), `imageUrl` (String?) | Ordered by `make`; read-only reference for paint plate locations. |
| **`formula_requests`** | `userId`, `make`, `model`, `year`, `colorCode`, `preferredBrand`, `photoUrl` (String?), `status` (`Pending` \| `Under Review` \| `Approved` \| `Rejected` \| `Completed`), `adminResponse` (String), `publishedFormulaId` (String), `createdAt` (Timestamp), `respondedAt` (Timestamp?) | Sorted newest-first client-side. |
| **`formula_feedback`** | `userId`, `formulaId`, `formulaLabel`, `formulaVersion` (int), `message`, `status` (`Open` \| `Under Review` \| `Resolved` \| `Dismissed`), `adminResponse` (String), `createdAt` (Timestamp), `respondedAt` (Timestamp?) | Sorted newest-first client-side. |
| **`formula_reports`** | `userId`, `formulaId`, `formulaLabel`, `formulaVersion` (int), `issueType`, `message`, `photoUrl` (String?), `status` (`Open` \| `Under Review` \| `Resolved` \| `Dismissed`), `adminResponse` (String), `createdAt` (Timestamp), `respondedAt` (Timestamp?) | Sorted newest-first client-side. |

### 7.3 User Subcollections (`users/{uid}/...`)

| Subcollection | Document ID | Key Fields & Types |
| :--- | :--- | :--- |
| **`saved_formulas`** | `formulaId` | `colorCode`, `variantName`, `brandName`, `productLineName`, `version` (int), `isDemo` (bool), `savedAt` (Timestamp) |
| **`recent_formulas`** | `formulaId` | `colorCode`, `variantName`, `brandName`, `productLineName`, `version` (int), `isDemo` (bool), `viewedAt` (Timestamp) |
| **`custom_formulas`** | Auto ID | `colorName` (String), `unit` (String), `components` (`List<{name, amount, unit}>`), `photoUrl` (String?), `createdAt` (Timestamp) |
| **`paint_jobs`** | Auto ID (pre-generated on device for mixing sessions) | **Common:** `type` (`'mixing'` \| `'manual'`), `status` (`'completed'`), `colorCode`, `brandName`, `productLineName`, `notes`, `createdAt` (Timestamp)<br/>**Mixing-specific:** `formulaId`, `variantName`, `source`, `formulaVersion` (int), `isDemo` (bool), `baseAmount` (double), `baseUnit`, `steps` (`List<{name, amount, unit, cumulative, isAdditive}>`), `syncedFromOffline` (bool?)<br/>**Manual-specific:** `vehicle`, `quantityText`, `beforePhotoUrl` (String?), `afterPhotoUrl` (String?) |

---

## 8. Local Storage & External Integrations

### 8.1 Offline Storage (`OfflineStoreService`)
Uses `SharedPreferences` scoped strictly by Firebase `uid` so multiple accounts on a shared device never collide:

| Key Pattern | Value Structure | Lifecycle / Policy |
| :--- | :--- | :--- |
| `offline_enabled_<uid>` | `bool` | Opt-in toggle controlling whether formulas may be downloaded for offline use. |
| `offline_downloads_<uid>` | JSON Map: `{ formulaId: { savedAt: ms, formula: Map, productLine: Map? } }` | **24-hour TTL**. Expired records are automatically pruned when `downloads(uid)` is read. |
| `offline_outbox_<uid>` | JSON Map: `{ docId: { collection: 'paint_jobs', queuedAt: ms, data: Map } }` | Holds mixing sessions that timed out (> 8s). Reuses `docId` on sync for idempotency; removed upon confirmed Firestore write. |

### 8.2 Cloudinary Media Storage (`CloudinaryService`)
- **Cloud Name:** `ebw7dkp5` | **Upload Preset:** `colorcode` (unsigned preset via `CloudinaryPublic`)
- **Cross-Platform Reading:** Uses `file.readAsBytes()` so uploads work identically on Web and Mobile.
- **Folder Organization:**
  - `colorcode/profiles` — User avatars
  - `colorcode/swatches` — Admin color variant reference swatches
  - `colorcode/custom_formulas` — User custom formula photos
  - `colorcode/paint_jobs` — Manual paint job before/after photos
  - `colorcode/requests` — Missing formula request label/vehicle photos
  - `colorcode/reports` — Incorrect formula report evidence photos

---

## 9. Core State Machines & Workflows

### 9.1 Formula Publishing Lifecycle

```mermaid
stateDiagram-v2
    [*] --> draft : Admin creates formula<br/>(ManageFormulaDatabaseView)
    draft --> verified : Admin verifies<br/>(records verifiedBy & verifiedAt)
    draft --> [*] : Admin deletes
    verified --> published : Admin publishes<br/>(Firestore transaction check + publishedAt)
    verified --> [*] : Admin deletes
    published --> [*] : Live to all users<br/>(delete disabled in verify UI)
```

### 9.2 Guided Mixing & Offline Sync Flow

```mermaid
sequenceDiagram
    actor User
    participant Calc as QuantityCalculatorView
    participant Ctrl as PaintCalculationMixingController
    participant Guide as StepByStepMixingGuideView
    participant Svc as PaintCalculationMixingService
    participant FS as Cloud Firestore
    participant Local as OfflineStoreService

    User->>Calc: Enter baseAmount & unit
    Calc->>Ctrl: calculate(raw, unit)
    Ctrl->>Ctrl: Validate unit family, scale components,<br/>add Reducer/Hardener, compute cumulative
    alt ProductLine missing or tdsSource empty
        Ctrl-->>Calc: Set blockReason (guided mixing disabled)
    else Valid TDS source
        User->>Guide: Start Mixing Guide
        loop For each step
            User->>Guide: Pour to cumulative scale reading & Confirm
            Guide->>Ctrl: confirmStep()
        end
        User->>Ctrl: Complete & Save Session (+ notes)
        Ctrl->>Svc: saveMixingSession(uid, snapshot)
        Svc->>FS: set(users/{uid}/paint_jobs/{docId}) [8s timeout]
        alt Online success
            FS-->>Svc: OK
            Svc-->>User: "Mixing session saved."
        else Timeout / Offline
            Svc->>Local: queueRecord(uid, docId, 'paint_jobs', data)
            Svc-->>User: "Saved on this device. Will sync when online."
            User->>Local: Later: Tap "Synchronize offline records"
            Local->>FS: set(docId, data + syncedFromOffline: true)
            Local->>Local: removeRecord(uid, docId)
        end
    end
```

---

## 10. Safety, Compliance & Data Integrity Guardrails

1. **Demo Data Disclaimers:** Formulas flagged with `isDemo: true` display high-visibility amber warning banners across Formula View, Calculator, Offline View, and generated PDF sheets (*"DEMO DATA ONLY. Not for real paint mixing."*).
2. **TDS Enforcement for Guided Mixing:** The guided mixing workflow cannot start unless the associated `ProductLineModel` exists and specifies a non-empty `tdsSource` (Technical Data Sheet reference).
3. **Source Licensing (`exportAllowed`):** Formulas whose source disallows redistribution block PDF export, printing, and offline downloading at both UI and controller layers.
4. **Strict Unit-Family Isolation:** Converting between mass (`g`, `kg`) and volume (`ml`, `l`) is prohibited; formulas with mixed component units cannot be scaled.
5. **Immutable Job Snapshots:** Completed mixing sessions embed full formula metadata, version, source, and step-by-step quantities so future edits to catalog formulas never alter historical records.
6. **Two-Step Formula Publication:** Formulas must pass through `draft` → `verified` → `published`, with publishing protected by a Firestore transaction.
7. **Request Fulfillment Verification:** Administrators cannot mark a missing formula request as `Completed` unless they supply an existing, `published` formula ID.
8. **Admin Self-Lockout Prevention & Audit Trail:** Administrators cannot suspend or remove their own account, and every user account modification requires a mandatory `reason` stored alongside `lastChangedBy` and `lastChangedAt`.
9. **24-Hour Offline Expiration:** Cached offline formulas expire automatically after 24 hours to prevent technicians from mixing with stale formulas.

---

## 11. Testing, Tooling & Development Setup

### 11.1 Automated Unit Tests (`test/`)

| Test File | Scope Covered |
| :--- | :--- |
| `test/paint_calculation_mixing_service_test.dart` | Proportional scaling (`20/30/50` at `250g`), cumulative sums, invalid/non-positive batch rejection, reducer/hardener additive math, mass/volume unit conversion, incompatible unit rejection, decimal zero trimming. |
| `test/label_ocr_test.dart` | Extracting valid alphanumeric color code candidates from raw OCR strings, ignoring plain alpha words and deduplicating matches. |
| `test/formula_pdf_service_test.dart` | Building a `PaintFormulaModel` into a valid PDF byte stream starting with `%PDF`. |

### 11.2 Scaffolding Tool (`tool/scaffold.dart`)
A utility Dart script that defines all 7 feature modules (`spec`) and generates boilerplate `models/`, `views/`, `controllers/`, `services/`, and `core/` directories without overwriting existing files.

### 11.3 Common Development Commands

```powershell
# Install dependencies
flutter pub get

# Run unit tests
flutter test

# Run static analysis
flutter analyze

# Run on Chrome (Web — uses Tesseract.js OCR)
flutter run -d chrome

# Run on Android device/emulator (uses Google ML Kit OCR)
flutter run -d android
```

