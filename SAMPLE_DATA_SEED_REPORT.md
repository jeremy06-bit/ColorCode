# ColorCode — Sample Data Seed & Resume Report

**Target Firebase Project:** `colorcode-87805`  
**Manifest:** `ColorCode_Full_System_Sample_Data.json` (`colorcode-demo-seed-manifest-v1`, 365 documents)  
**Seeding Tool:** `tool/seed_demo_data.dart` & `tool/seed_demo_data_lib.dart`  
**Status:** Seeder publication fix verified locally (`flutter analyze` & `40/40` `flutter test` passed); awaiting authorized remote dry-run, single-formula pilot publication (`--pilot-publish`), and final bulk resume (`--apply`) against `colorcode-87805`.

---

## 1. Root Cause of `BEGIN_TX` Publication Failure

During the initial live import into `colorcode-87805`, **210 / 365 documents** were created and verified successfully (including all 60 formulas created as `draft` and all 55 target formulas verified to `verified`), while all **50 target formula publications** failed with:

```text
PermissionDeniedException: BEGIN_TX formulas/ccdemo_formula_001 -> PERMISSION_DENIED: Missing or insufficient permissions.
```

### Investigation Findings

1. **Firestore REST `:beginTransaction` vs. Firebase Auth ID Tokens:**
   - The previous `HttpFirestoreStore.publishFormula` called `POST .../databases/(default)/documents:beginTransaction` using the administrator's Firebase Auth ID token.
   - `:beginTransaction` is a database-wide REST RPC without a document path. Because Firestore Security Rules cannot evaluate document-level rules on `:beginTransaction`, Google Cloud enforces IAM permissions rather than client Security Rules, rejecting Firebase Auth end-user/admin ID tokens with `403 PERMISSION_DENIED`.
   - In contrast, document-level `POST .../databases/(default)/documents:commit` requests using the **same** Admin ID token succeeded for all 145 catalog creates and all 55 `verifyFormula` updates.
2. **Comparison with Flutter App Workflow (`AdministrationService.publishFormula`):**
   - `lib/features/administration/services/administration_service.dart` (lines 141–152) performs a **single-document atomic state transition** on `formulas/{id}`: reads `formulas/{id}`, asserts `status == 'verified'`, and updates only `status: 'published'`, `publishedAt: serverTimestamp()`, and `updatedAt: serverTimestamp()`.
   - There are **no multi-document invariants** in `publishFormula`.
3. **Security Rules:**
   - No local `firestore.rules` file exists in this repository; deployed rules live in `colorcode-87805`.
   - **No security rule changes are required.** Replacing `:beginTransaction` with a conditional single-document atomic `:commit` (`currentDocument.updateTime`) resolves the issue strictly inside the seeding utility without weakening rules or bypassing application authorization.

---

## 2. Implementation Correction & Safe Resume Design

### 2.1 Conditional Single-Document Atomic Formula Publication (`HttpFirestoreStore.publishFormula`)

1. Reads `formulas/{id}` with the administrator token (`GET`), capturing Firestore's server `updateTime`.
2. Confirms the document exists, immutable fields match the seed manifest (ignoring workflow fields `status`, `verifiedBy`, `verifiedAt`, `publishedAt`, `updatedAt`), `status == 'verified'`, `verifiedBy` is non-empty, `verifiedAt` is a valid timestamp, and `isDemo == true`.
3. Submits a conditional update via `POST .../documents:commit` guarded by **`currentDocument: { updateTime: <capturedUpdateTime> }`**:
   - Updates only `status: 'published'` (`updateMask: ['status']`) and server transforms `publishedAt: REQUEST_TIME`, `updatedAt: REQUEST_TIME`.
   - Preserves existing `verifiedBy`, `verifiedAt`, and all formula component/catalog fields verbatim.
   - Fails atomically with `ConcurrentModificationException` (`FAILED_PRECONDITION` / `ABORTED`) if any other operation modifies the document between read and commit — never performs unconditional updates.
4. Reads `formulas/{id}` again (`GET`) to verify `status == 'published'`, `publishedAt` is present, and `verifiedBy`/`verifiedAt` are unchanged.

### 2.2 Safe Resume & Granular Error Reporting (`DemoDataSeeder`)

- **Existing formula records:**
  - Matching `draft` (desired `draft`), `verified` (desired `verified`), or `published` (desired `published`) → **`skipped`**.
  - Matching `verified` (desired `published`) → **`transitioned`** (calls only `publishFormula`, never re-verifying or altering `verifiedBy`/`verifiedAt`).
  - Matching `draft` (desired `verified` or `published`) → **`transitioned`** through `verifyFormula` (and `publishFormula` if desired).
  - Immutable content mismatch or backward status mismatch → **`conflict`** (left completely untouched).
- **Partial completion tracking (`SeedOutcomeKind.partial`):**
  - If a formula is created/verified but fails publication (or a submission is created as `Pending`/`Open` but fails admin moderation), it is reported as **`partial`** (never misreported as a complete creation failure), and dependent operations requiring `published` status are automatically **stopped / blocked**.
- **Pilot single-formula publication mode (`--pilot-publish`):**
  - Added `--pilot-publish` (defaulting to `ccdemo_formula_001`, overridable via `--pilot-formula-id <id>`) to verify one authorized formula publication end-to-end before resuming the remaining 49 publications and 155 missing documents.

---

## 3. Current Verified Live Firebase State (`colorcode-87805`, Pre-Resume)

| Collection / Subcollection | Expected | Present (Verified) | Missing | Planned Action on Resume |
|---|---:|---:|---:|---|
| `vehicles` | 15 | 15 | 0 | 15 skipped |
| `factory_colors` | 25 | 25 | 0 | 25 skipped |
| `color_variants` | 25 | 25 | 0 | 25 skipped |
| `paint_brands` | 5 | 5 | 0 | 5 skipped |
| `product_lines` | 10 | 10 | 0 | 10 skipped |
| `formulas` | 60 | 60 (55 verified, 5 draft, 0 published) | 0 | 10 skipped (5 draft, 5 verified), **50 transitioned (`verified → published`)** |
| `code_guides` | 5 | 5 | 0 | 5 skipped |
| `formula_requests` | 50 | 35 (non-Completed) | 15 (Completed) | 35 skipped, **15 created + moderated** |
| `formula_feedback` | 50 | 0 | 50 | **50 created + moderated** |
| `formula_reports` | 50 | 0 | 50 | **50 created + moderated** |
| `users/{uid}/saved_formulas` | 5 | 0 | 5 | **5 created** |
| `users/{uid}/recent_formulas` | 10 | 0 | 10 | **10 created** |
| `users/{uid}/custom_formulas` | 5 | 5 | 0 | 5 skipped |
| `users/{uid}/paint_jobs` | 50 | 25 (manual) | 25 (mixing) | 25 skipped, **25 created** |
| **Total** | **365** | **210** | **155** | **160 skipped, 50 transitioned, 155 created** |

*(All 60 formulas retain `isDemo: true`; all 10 `product_lines` retain empty `tdsSource: ""`; all image URL fields remain `null`; no user roles or auth accounts were modified.)*

---

## 4. Automated Verification Results

- **`flutter analyze tool/seed_demo_data.dart tool/seed_demo_data_lib.dart test/seed_demo_data_test.dart`:** `No issues found!`
- **`flutter test` (with `NO_PROXY=127.0.0.1,localhost`):** **All 40 tests passed** (`12/12` in `test/seed_demo_data_test.dart` + all `28` existing tests), covering:
  - 365-record manifest schema, referential integrity, and Dart model deserialization parity
  - Exact 210-document interrupted import simulation → 50 `partial` formulas + 155 `blocked` dependents
  - Read-only remote dry-run on 210-doc state (`0` writes; `160` skipped, `50` planned transitions, `155` planned creations)
  - Single-formula pilot publication (`ccdemo_formula_001`) + preservation of `verifiedBy`/`verifiedAt`
  - Safe resume of remaining 49 publications + 155 missing records → verified `365/365` with `0` conflicts/duplicates
  - Real HTTP `HttpFirestoreStore.publishFormula` test against a loopback mock Firestore server verifying `currentDocument.updateTime` CAS commit, zero `:beginTransaction` calls, `ConcurrentModificationException` on stale `updateTime`, and post-publish read confirmation
  - Idempotent rerun (`365/365` skipped, `0` writes)

---

## 5. Pending Live Resume & Post-Import Verification Commands

Because account credentials are kept in your local PowerShell session (not stored in code or git), execute the steps in order:

```powershell
# Step 1: Read-only remote dry-run on existing 210-doc state (expect 160 skipped, 50 planned transitions, 155 planned creations, 0 failures)
dart run tool/seed_demo_data.dart --dry-run --check-remote `
  --admin-email "<admin-email>" --user-email "<test-user-email>"

# Step 2: Pilot ONE authorized formula publication (ccdemo_formula_001)
dart run tool/seed_demo_data.dart --pilot-publish --pilot-formula-id ccdemo_formula_001 `
  --admin-email "<admin-email>"

# Step 3 (after pilot succeeds and is approved): Resume remaining 49 publications + 155 missing documents + auto-verify 365/365
dart run tool/seed_demo_data.dart --apply `
  --admin-email "<admin-email>" --user-email "<test-user-email>"

# Step 4 (optional): Standalone read-only verification of all 365 documents
dart run tool/seed_demo_data.dart --verify-only `
  --admin-email "<admin-email>" --user-email "<test-user-email>"
```

*(Live post-import verification counts will be recorded in this report once Steps 1–3 have been executed against `colorcode-87805`.)*
