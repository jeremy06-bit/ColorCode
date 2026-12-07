import 'dart:convert';
import 'dart:io';

import 'seed_demo_data_lib.dart';

/// ColorCode Full-System Sample Data Seeding CLI
///
/// Safe, non-destructive, create-only Firestore seeding tool.
/// Defaults to DRY-RUN (no writes). Pass `--apply` only after dry-run passes
/// and target project/accounts are explicitly verified.
///
/// Examples:
/// ```
/// # 1. Offline manifest validation + dry-run summary (zero network calls)
/// dart run tool/seed_demo_data.dart --dry-run
///
/// # 2. Live dry-run against Firestore (checks existing docs, skips, conflicts)
/// dart run tool/seed_demo_data.dart --dry-run --check-remote \
///   --test-user-uid UID --admin-email EMAIL
///
/// # 3. Authorized live seeding (using env vars for passwords/tokens)
/// $env:COLORCODE_ADMIN_PASSWORD="..."
/// $env:COLORCODE_USER_PASSWORD="..."
/// dart run tool/seed_demo_data.dart --apply \
///   --admin-email admin@example.com --user-email tester@example.com
///
/// # 4. Verify actual imported record counts
/// dart run tool/seed_demo_data.dart --verify-only \
///   --test-user-uid UID --admin-email admin@example.com
/// ```
Future<void> main(List<String> args) async {
  final opts = _parseArgs(args);
  if (opts['help'] == 'true') {
    _printUsage();
    return;
  }

  final manifestPath = opts['manifest'] ?? 'ColorCode_Full_System_Sample_Data.json';
  final projectId = opts['project'] ?? kDefaultProjectId;
  final apply = opts['apply'] == 'true';
  final verifyOnly = opts['verify-only'] == 'true';
  final pilotPublish = opts['pilot-publish'] == 'true';
  final pilotFormulaId = opts['pilot-formula-id'] ?? 'ccdemo_formula_001';
  final checkRemote =
      opts['check-remote'] == 'true' || apply || verifyOnly || pilotPublish;
  final workflowModeration = opts['direct-submission-create'] != 'true';
  final emulatorHost = opts['emulator-host'] ?? Platform.environment['FIRESTORE_EMULATOR_HOST'];

  final env = Platform.environment;
  var testUserUid = opts['test-user-uid'] ?? env['TEST_USER_UID'];
  var adminUid = opts['admin-uid'] ?? env['COLORCODE_ADMIN_UID'];
  final adminEmail = opts['admin-email'] ?? env['COLORCODE_ADMIN_EMAIL'];
  final adminPassword = env['COLORCODE_ADMIN_PASSWORD'];
  final userEmail = opts['user-email'] ?? env['COLORCODE_USER_EMAIL'];
  final userPassword = env['COLORCODE_USER_PASSWORD'];
  var adminToken = opts['access-token'] ?? env['FIREBASE_ACCESS_TOKEN'];
  String? userToken;

  stdout.writeln('=== ColorCode Sample Data Validator & Seeder ===');
  stdout.writeln('Manifest : $manifestPath');
  stdout.writeln('Project  : $projectId${emulatorHost != null ? " (emulator: $emulatorHost)" : ""}');
  final modeLabel = verifyOnly
      ? 'VERIFY-ONLY'
      : pilotPublish
          ? 'PILOT PUBLISH (single formula: $pilotFormulaId)'
          : apply
              ? 'LIVE APPLY (create-only + safe resume)'
              : checkRemote
                  ? 'REMOTE DRY-RUN (read-only)'
                  : 'LOCAL DRY-RUN (offline)';
  stdout.writeln('Mode     : $modeLabel');

  // 1. Verify firebase.json target project matches unless overridden.
  if (opts['allow-different-project'] != 'true') {
    final configuredProject = _readConfiguredProjectId();
    if (configuredProject != null && configuredProject != projectId) {
      stderr.writeln(
        'ERROR: Target project "$projectId" does not match firebase.json project "$configuredProject". '
        'Pass --allow-different-project to override intentionally.',
      );
      exitCode = 2;
      return;
    }
  }

  // 2. Load & validate manifest programmatically.
  final file = File(manifestPath);
  if (!file.existsSync()) {
    stderr.writeln('ERROR: Manifest file not found: $manifestPath');
    exitCode = 2;
    return;
  }

  final rawJson = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
  final validation = SeedManifestValidator.validate(rawJson);

  _printValidationSummary(validation);

  if (!validation.isValid) {
    stderr.writeln('\nValidation FAILED with ${validation.errors.length} error(s):');
    for (final e in validation.errors.take(30)) {
      stderr.writeln('  $e');
    }
    exitCode = 1;
    return;
  }

  if (validation.warnings.isNotEmpty) {
    stdout.writeln('\nValidation warnings (${validation.warnings.length}):');
    for (final w in validation.warnings.take(20)) {
      stdout.writeln('  $w');
    }
  }

  // Offline dry-run finishes after full schema + in-memory dry-run simulation.
  if (!checkRemote) {
    stdout.writeln('\nRunning offline dry-run simulation (no Firebase network calls)...');
    final simStore = _InMemoryDryRunStore();
    final seeder = DemoDataSeeder(
      store: simStore,
      adminUid: adminUid ?? '<ADMIN_UID_REQUIRED_FOR_LIVE>',
      testUserUid: testUserUid,
      dryRun: true,
      workflowModeration: workflowModeration,
    );
    final report = await seeder.run(validation);
    _printSeedReport(report);
    if (testUserUid == null || testUserUid.trim().isEmpty) {
      stdout.writeln(
        '\nNOTE: --test-user-uid / TEST_USER_UID was not supplied, so 220 user-scoped '
        'records are marked BLOCKED. Supply your existing test account UID before live import.',
      );
    }
    return;
  }

  // 3. Authenticate for remote dry-run, live apply, or verify-only.
  if (emulatorHost == null || emulatorHost.isEmpty) {
    final apiKey = opts['api-key'] ?? _readWebApiKey();
    if (adminToken == null || adminToken.isEmpty) {
      if (adminEmail != null && adminEmail.isNotEmpty) {
        if (adminPassword == null || adminPassword.isEmpty) {
          stderr.writeln(
            'ERROR: COLORCODE_ADMIN_PASSWORD environment variable is required when using --admin-email.',
          );
          exitCode = 2;
          return;
        }
        if (apiKey == null || apiKey.isEmpty) {
          stderr.writeln('ERROR: Could not read Firebase Web API key from lib/firebase_options.dart.');
          exitCode = 2;
          return;
        }
        stdout.writeln('Authenticating admin account ($adminEmail) via Firebase Auth...');
        final auth = await signInWithFirebasePassword(
          apiKey: apiKey,
          email: adminEmail,
          password: adminPassword,
        );
        adminToken = auth.idToken;
        adminUid = auth.uid;
        stdout.writeln('Authenticated admin UID: $adminUid');
      } else {
        stderr.writeln(
          'ERROR: Live Firestore access requires either:\n'
          '  - --admin-email <email> with COLORCODE_ADMIN_PASSWORD env var, OR\n'
          '  - --access-token <token> (or FIREBASE_ACCESS_TOKEN env var) + --admin-uid <uid>, OR\n'
          '  - --emulator-host 127.0.0.1:8080 for local Firestore Emulator.',
        );
        exitCode = 2;
        return;
      }
    }

    if (userEmail != null && userEmail.isNotEmpty) {
      if (userPassword == null || userPassword.isEmpty) {
        stderr.writeln(
          'ERROR: COLORCODE_USER_PASSWORD environment variable is required when using --user-email.',
        );
        exitCode = 2;
        return;
      }
      if (apiKey == null || apiKey.isEmpty) {
        stderr.writeln('ERROR: Could not read Firebase Web API key.');
        exitCode = 2;
        return;
      }
      stdout.writeln('Authenticating test user account ($userEmail) via Firebase Auth...');
      final userAuth = await signInWithFirebasePassword(
        apiKey: apiKey,
        email: userEmail,
        password: userPassword,
      );
      userToken = userAuth.idToken;
      if (testUserUid != null && testUserUid.isNotEmpty && testUserUid != userAuth.uid) {
        stderr.writeln(
          'ERROR: --test-user-uid ($testUserUid) does not match authenticated user UID (${userAuth.uid}).',
        );
        exitCode = 2;
        return;
      }
      testUserUid = userAuth.uid;
      stdout.writeln('Authenticated test user UID: $testUserUid');
    }
  }

  if (!verifyOnly && (adminUid == null || adminUid.trim().isEmpty)) {
    stderr.writeln('ERROR: --admin-uid (or --admin-email) is required so verifiedBy uses a real admin UID.');
    exitCode = 2;
    return;
  }

  final store = HttpFirestoreStore(
    projectId: projectId,
    adminBearerToken: adminToken,
    userBearerToken: userToken,
    emulatorHost: emulatorHost,
  );

  try {
    // 4. Verify admin & test user accounts exist in Firestore (never create fake users).
    if (emulatorHost == null || emulatorHost.isEmpty) {
      if (adminUid != null && adminUid.isNotEmpty) {
        final adminDoc = await store.getDoc('users/$adminUid');
        if (adminDoc == null) {
          stderr.writeln('ERROR: Admin profile users/$adminUid does not exist in Firestore.');
          exitCode = 2;
          return;
        }
        if (adminDoc['role'] != 'admin' || (adminDoc['status'] ?? 'active') != 'active') {
          stderr.writeln(
            'ERROR: Account users/$adminUid is not an active admin '
            '(role=${adminDoc['role']}, status=${adminDoc['status']}).',
          );
          exitCode = 2;
          return;
        }
        stdout.writeln('Verified active admin profile: users/$adminUid (role=admin)');
      }

      if (testUserUid != null && testUserUid.trim().isNotEmpty) {
        final userDoc = await store.getDoc(
          'users/$testUserUid',
          useUserAuth: userToken != null,
        );
        if (userDoc == null) {
          stderr.writeln(
            'ERROR: Designated test user profile users/$testUserUid does not exist in Firestore. '
            'No fake user accounts will be created.',
          );
          exitCode = 2;
          return;
        }
        if (userDoc['status'] == 'deleted') {
          stderr.writeln('ERROR: Designated test user users/$testUserUid is marked deleted.');
          exitCode = 2;
          return;
        }
        stdout.writeln(
          'Verified existing test user profile: users/$testUserUid '
          '(role=${userDoc['role'] ?? 'user'}, status=${userDoc['status'] ?? 'active'})',
        );
      }
    }

    if (verifyOnly) {
      final summary = await verifySeededData(
        store: store,
        manifest: validation,
        testUserUid: testUserUid,
      );
      _printVerificationSummary(summary);
      if (summary.missingIds.isNotEmpty ||
          !summary.allDemoFlagsPreserved ||
          !summary.allTdsSourcesEmpty) {
        exitCode = 1;
      }
      return;
    }

    if (pilotPublish) {
      final target = validation.collections['formulas']!
          .where((f) => f.id == pilotFormulaId)
          .firstOrNull;
      if (target == null) {
        stderr.writeln('ERROR: Pilot formula "$pilotFormulaId" not found in manifest.');
        exitCode = 2;
        return;
      }
      if (target.desiredStatus != 'published') {
        stderr.writeln(
          'ERROR: Pilot formula "$pilotFormulaId" has desiredStatus="${target.desiredStatus}", not "published".',
        );
        exitCode = 2;
        return;
      }
      final prepared = prepareDocumentData(target.data);
      stdout.writeln('\n--- Pilot Single-Formula Publication ($pilotFormulaId) ---');
      final before = await store.getDocWithMetadata('formulas/$pilotFormulaId');
      if (before == null) {
        stderr.writeln('ERROR: formulas/$pilotFormulaId does not exist in Firestore yet.');
        exitCode = 1;
        return;
      }
      stdout.writeln('Before status     : ${before.data['status']}');
      stdout.writeln('Before updateTime : ${before.updateTime}');
      stdout.writeln('Before verifiedBy : ${before.data['verifiedBy']}');
      stdout.writeln('Before verifiedAt : ${before.data['verifiedAt']}');

      if (before.data['status'] == 'published') {
        stdout.writeln('Formula $pilotFormulaId is already published; no write performed.');
        return;
      }

      final result = await store.publishFormula(
        pilotFormulaId,
        expectedManifestData: prepared,
      );
      stdout.writeln('Pilot publication SUCCEEDED (conditional updateTime CAS + post-read confirmed):');
      stdout.writeln('  Formula ID        : ${result.formulaId}');
      stdout.writeln('  Status            : verified -> published');
      stdout.writeln('  verifiedBy        : ${result.verifiedBy} (preserved)');
      stdout.writeln('  verifiedAt        : ${result.verifiedAt.toIso8601String()} (preserved)');
      stdout.writeln('  publishedAt       : ${result.publishedAt.toIso8601String()} (server)');
      stdout.writeln('  updateTime        : ${result.previousUpdateTime} -> ${result.newUpdateTime}');
      stdout.writeln('  isDemo            : true');
      return;
    }

    // 5. Execute dry-run or live apply.
    final seeder = DemoDataSeeder(
      store: store,
      adminUid: adminUid!,
      testUserUid: testUserUid,
      dryRun: !apply,
      workflowModeration: workflowModeration,
    );
    final report = await seeder.run(validation);
    _printSeedReport(report, isRemote: checkRemote);

    if (!apply &&
        (report.failures.isNotEmpty ||
            report.partials.isNotEmpty ||
            report.conflicts.isNotEmpty)) {
      exitCode = 1;
    }

    // 6. If live apply was executed, immediately verify actual imported counts!
    if (apply) {
      stdout.writeln('\nVerifying actual imported records in Firestore...');
      final summary = await verifySeededData(
        store: store,
        manifest: validation,
        testUserUid: testUserUid,
      );
      _printVerificationSummary(summary);
      if (report.failures.isNotEmpty ||
          report.partials.isNotEmpty ||
          report.conflicts.isNotEmpty) {
        exitCode = 1;
      }
    }
  } finally {
    store.close();
  }
}

void _printValidationSummary(ManifestValidationResult v) {
  stdout.writeln('\n--- Manifest Validation Summary ---');
  stdout.writeln('Format          : ${v.format}');
  stdout.writeln('Total Documents : ${v.totalDocuments}');
  stdout.writeln('Errors          : ${v.errors.length}');
  stdout.writeln('Warnings        : ${v.warnings.length}');
  stdout.writeln('Demo Safety     : nonDemoFormulas=${v.nonDemoFormulaCount} (must be 0), '
      'exportRestricted=${v.exportRestrictedFormulaCount}');
  stdout.writeln('TDS Guardrail   : nonEmptyTdsProductLines=${v.nonEmptyTdsCount} (must be 0)');
  if (v.earliestTimestamp != null && v.latestTimestamp != null) {
    stdout.writeln(
      'Timestamp Span  : ${v.earliestTimestamp!.toIso8601String()} -> ${v.latestTimestamp!.toIso8601String()}',
    );
  }
  stdout.writeln('Collection Counts:');
  for (final e in v.collections.entries) {
    stdout.writeln('  ${e.key.padRight(20)} : ${e.value.length}');
  }
  for (final e in v.userSubcollections.entries) {
    stdout.writeln('  ${("users/{uid}/${e.key}").padRight(20)} : ${e.value.length}');
  }
  stdout.writeln('Formula Targets : ${v.formulaDesiredStatusCounts}');
  stdout.writeln('Request Statuses: ${v.requestStatusCounts}');
  stdout.writeln('Feedback Status : ${v.feedbackStatusCounts}');
  stdout.writeln('Report Statuses : ${v.reportStatusCounts}');
  stdout.writeln('Report Issues   : ${v.reportIssueTypeCounts}');
  stdout.writeln('Paint Job Types : ${v.paintJobTypeCounts}');
}

void _printSeedReport(SeedRunReport report, {bool isRemote = false}) {
  stdout.writeln('\n--- ${report.dryRun ? (isRemote ? "Remote Dry-Run (Read-Only)" : "Offline Dry-Run") : "Live Seed"} Results ---');
  if (report.dryRun) {
    stdout.writeln('Planned Document Creations   : ${report.countKind(SeedOutcomeKind.created)} (0 writes executed)');
    stdout.writeln('Planned Status Transitions   : ${report.countKind(SeedOutcomeKind.transitioned)} (0 writes executed)');
    stdout.writeln('Already Existing (Skipped)   : ${report.countKind(SeedOutcomeKind.skipped)}');
    stdout.writeln('Conflicts                    : ${report.countKind(SeedOutcomeKind.conflict)}');
    stdout.writeln('Blocked (Missing Deps/UID)   : ${report.countKind(SeedOutcomeKind.blocked)}');
    stdout.writeln('Failed                       : ${report.countKind(SeedOutcomeKind.failed)}');
  } else {
    stdout.writeln('Created (Full Workflow)      : ${report.countKind(SeedOutcomeKind.created)}');
    stdout.writeln('Transitioned (Resumed)       : ${report.countKind(SeedOutcomeKind.transitioned)}');
    stdout.writeln('Partially Completed          : ${report.countKind(SeedOutcomeKind.partial)}');
    stdout.writeln('Already Existing (Skipped)   : ${report.countKind(SeedOutcomeKind.skipped)}');
    stdout.writeln('Conflicts                    : ${report.countKind(SeedOutcomeKind.conflict)}');
    stdout.writeln('Blocked (Missing Deps/UID)   : ${report.countKind(SeedOutcomeKind.blocked)}');
    stdout.writeln('Failed                       : ${report.countKind(SeedOutcomeKind.failed)}');
    stdout.writeln('\nGranular Step Counters:');
    stdout.writeln('  Documents Created          : ${report.documentsCreated}');
    stdout.writeln('  Documents Already Existing : ${report.documentsAlreadyExisting}');
    stdout.writeln('  Formulas Verified          : ${report.formulasVerified}');
    stdout.writeln('  Formulas Published         : ${report.formulasPublished}');
    stdout.writeln('  Submissions Moderated      : ${report.submissionsModerated}');
    stdout.writeln('  Permission Errors          : ${report.permissionErrors.length}');
    stdout.writeln('  Concurrent Mod Errors      : ${report.concurrentModificationErrors.length}');
  }

  if (report.dryRun && isRemote) {
    stdout.writeln('\nRead-Only Validation vs. Write Verification:');
    stdout.writeln('  [VERIFIED]     Admin & test user auth, Firestore user profiles, read/existence');
    stdout.writeln('                 checks (Admin auth for catalog + submissions; User auth for');
    stdout.writeln('                 users/{uid}/* subcollections), dependency order, and conflicts.');
    stdout.writeln('  [NOT EXECUTED] Firestore create (currentDocument.exists=false), conditional');
    stdout.writeln('                 formula publication (currentDocument.updateTime), user');
    stdout.writeln('                 submission creates, and admin moderation updates. Test one');
    stdout.writeln('                 formula with --pilot-publish before running --apply.');
  }

  stdout.writeln('\nBreakdown by collection:');
  final breakdown = report.breakdownByCollection();
  for (final entry in breakdown.entries) {
    stdout.writeln('  ${entry.key.padRight(20)} : ${entry.value}');
  }

  if (report.partials.isNotEmpty) {
    stdout.writeln('\nPartially Completed (${report.partials.length}):');
    for (final p in report.partials.take(30)) {
      stdout.writeln('  ${p.collection}/${p.id}: ${p.detail}');
    }
  }
  if (report.conflicts.isNotEmpty) {
    stdout.writeln('\nConflicts (${report.conflicts.length}):');
    for (final c in report.conflicts.take(30)) {
      stdout.writeln('  ${c.collection}/${c.id}: ${c.detail}');
    }
  }
  if (report.failures.isNotEmpty) {
    stdout.writeln('\nFailures (${report.failures.length}):');
    for (final f in report.failures.take(30)) {
      stdout.writeln('  ${f.collection}/${f.id}: ${f.detail}');
    }
  }
}

void _printVerificationSummary(VerificationSummary s) {
  stdout.writeln('\n--- Post-Import Firestore Verification ---');
  stdout.writeln('Total Present / Expected : ${s.totalPresent} / ${s.totalExpected}');
  for (final e in s.expectedCounts.entries) {
    final got = s.presentCounts[e.key] ?? 0;
    stdout.writeln('  ${e.key.padRight(20)} : $got / ${e.value}');
  }
  stdout.writeln('Formula Actual Statuses  : ${s.formulaActualStatuses}');
  stdout.writeln('VerifiedBy Populated     : ${s.verifiedByAdminCount} / 55');
  stdout.writeln('Request Actual Statuses  : ${s.requestActualStatuses}');
  stdout.writeln('Feedback Actual Statuses : ${s.feedbackActualStatuses}');
  stdout.writeln('Report Actual Statuses   : ${s.reportActualStatuses}');
  stdout.writeln('Paint Job Actual Types   : ${s.paintJobActualTypes}');
  stdout.writeln('All isDemo == true       : ${s.allDemoFlagsPreserved}');
  stdout.writeln('All tdsSource empty      : ${s.allTdsSourcesEmpty}');
  stdout.writeln('Missing IDs              : ${s.missingIds.length}');
}

String? _readConfiguredProjectId() {
  final f = File('firebase.json');
  if (!f.existsSync()) return null;
  try {
    final json = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    final flutter = json['flutter'] as Map<String, dynamic>?;
    final platforms = flutter?['platforms'] as Map<String, dynamic>?;
    final android = platforms?['android'] as Map<String, dynamic>?;
    final def = android?['default'] as Map<String, dynamic>?;
    return def?['projectId'] as String?;
  } catch (_) {
    return null;
  }
}

String? _readWebApiKey() {
  final f = File('lib/firebase_options.dart');
  if (!f.existsSync()) return null;
  final text = f.readAsStringSync();
  final webSection = text.indexOf('static const FirebaseOptions web');
  if (webSection < 0) return null;
  final sub = text.substring(webSection);
  final match = RegExp(r"apiKey:\s*'([^']+)'").firstMatch(sub);
  return match?.group(1);
}

Map<String, String> _parseArgs(List<String> args) {
  final map = <String, String>{};
  for (var i = 0; i < args.length; i++) {
    final a = args[i];
    if (a == '-h' || a == '--help') {
      map['help'] = 'true';
    } else if (a.startsWith('--')) {
      final eq = a.indexOf('=');
      if (eq > 0) {
        map[a.substring(2, eq)] = a.substring(eq + 1);
      } else {
        final key = a.substring(2);
        if (const {
          'dry-run',
          'apply',
          'verify-only',
          'pilot-publish',
          'check-remote',
          'workflow-moderation',
          'direct-submission-create',
          'allow-different-project',
        }.contains(key)) {
          map[key] = 'true';
        } else if (i + 1 < args.length) {
          map[key] = args[++i];
        }
      }
    }
  }
  return map;
}

void _printUsage() {
  stdout.writeln('''
ColorCode Full-System Sample Data Seeding Utility

Usage:
  dart run tool/seed_demo_data.dart [options]

Options:
  --manifest <path>           Path to manifest JSON (default: ColorCode_Full_System_Sample_Data.json)
  --project <id>              Target Firebase project ID (default: colorcode-87805)
  --dry-run                   Validate and preview without writing (default)
  --check-remote              Read existing Firestore docs during dry-run to detect skips/conflicts
  --apply                     Execute non-destructive, create-only Firestore writes & safe resume
  --pilot-publish             Test publishing ONE verified demo formula (default: ccdemo_formula_001)
  --pilot-formula-id <id>     Formula ID to publish in --pilot-publish mode
  --verify-only               Read back and verify actual imported counts in Firestore
  --test-user-uid <uid>       Existing test user UID (or TEST_USER_UID env var)
  --admin-uid <uid>           Existing admin UID (or COLORCODE_ADMIN_UID env var)
  --admin-email <email>       Admin email (uses COLORCODE_ADMIN_PASSWORD env var)
  --user-email <email>        Test user email (uses COLORCODE_USER_PASSWORD env var)
  --access-token <token>      OAuth2 Bearer token (or FIREBASE_ACCESS_TOKEN env var)
  --emulator-host <host:port> Target local Firestore Emulator (or FIRESTORE_EMULATOR_HOST)
  --workflow-moderation       Use authorized user submit + admin moderation (default: enabled)
  --direct-submission-create  Attempt direct create on submissions (for emulator/test overrides)
  --allow-different-project   Allow targeting a project ID other than firebase.json
  -h, --help                  Show this help message
''');
}

/// Offline no-op store used only for local dry-run simulation.
class _InMemoryDryRunStore implements FirestoreStore {
  @override
  Future<Map<String, dynamic>?> getDoc(String path, {bool useUserAuth = false}) async => null;

  @override
  Future<FirestoreDocumentSnapshot?> getDocWithMetadata(
    String path, {
    bool useUserAuth = false,
  }) async =>
      null;

  @override
  Future<Map<String, Map<String, dynamic>>> listCollectionDocs(
    String collectionPath, {
    bool useUserAuth = false,
  }) async =>
      const {};

  @override
  Future<void> createDoc(String path, Map<String, dynamic> data, {bool useUserAuth = false}) async {}

  @override
  Future<void> verifyFormula(String formulaId, String adminUid) async {}

  @override
  Future<FormulaPublishResult> publishFormula(
    String formulaId, {
    Map<String, dynamic>? expectedManifestData,
  }) async =>
      FormulaPublishResult(
        formulaId: formulaId,
        verifiedBy: 'dry_run',
        verifiedAt: DateTime.now().toUtc(),
        publishedAt: DateTime.now().toUtc(),
        previousUpdateTime: 'dry_run',
        newUpdateTime: 'dry_run',
      );

  @override
  Future<void> respondToRequest(
    String requestId, {
    required String status,
    required String response,
    String publishedFormulaId = '',
  }) async {}

  @override
  Future<void> respondToSubmission(
    String collection,
    String id, {
    required String status,
    required String response,
  }) async {}
}
