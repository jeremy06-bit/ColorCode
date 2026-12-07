import 'dart:convert';
import 'dart:io';

import 'package:colorcode_v2/features/color_search/models/color_variant_model.dart';
import 'package:colorcode_v2/features/color_search/models/factory_color_model.dart';
import 'package:colorcode_v2/features/color_search/models/vehicle_model.dart';
import 'package:colorcode_v2/features/formula_code_guide/models/code_guide_model.dart';
import 'package:colorcode_v2/features/formula_code_guide/models/paint_brand_model.dart';
import 'package:colorcode_v2/features/formula_code_guide/models/paint_formula_model.dart';
import 'package:colorcode_v2/features/formula_code_guide/models/product_line_model.dart';
import 'package:colorcode_v2/features/formula_request_feedback/models/formula_feedback_model.dart';
import 'package:colorcode_v2/features/formula_request_feedback/models/formula_report_model.dart';
import 'package:colorcode_v2/features/formula_request_feedback/models/formula_request_model.dart';
import 'package:colorcode_v2/features/personal_library/models/custom_formula_model.dart';
import 'package:colorcode_v2/features/personal_library/models/paint_job_model.dart';
import 'package:colorcode_v2/features/personal_library/models/saved_formula_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tool/seed_demo_data_lib.dart';

/// Rule-enforcing in-memory Firestore double that simulates ColorCode's
/// deployed ownership-based Firestore Security Rules, server `updateTime`
/// preconditions, and configurable publication failures.
class _RuleEnforcingFirestoreStore implements FirestoreStore {
  _RuleEnforcingFirestoreStore({
    this.denyAdminGetOnNonexistentSubmissions = false,
    this.denyAllSubmissionReads = false,
    this.failFormulaPublishWithPermissionDenied = false,
    this.failFormulaPublishWithConcurrentModification = false,
  });

  static const String testUserUid = 'user_uid_001';
  final bool denyAdminGetOnNonexistentSubmissions;
  final bool denyAllSubmissionReads;
  bool failFormulaPublishWithPermissionDenied;
  bool failFormulaPublishWithConcurrentModification;

  final Map<String, Map<String, dynamic>> docs = {};
  final Map<String, String> updateTimes = {};
  int _versionClock = 0;

  final List<String> ops = [];
  final List<String> writeOps = [];
  final List<({String op, String path, bool useUserAuth})> authAudit = [];

  String _bumpUpdateTime(String path) {
    _versionClock++;
    final ts = DateTime.utc(2026, 12, 7, 14, 0, 0)
        .add(Duration(milliseconds: _versionClock))
        .toIso8601String();
    updateTimes[path] = ts;
    return ts;
  }

  static bool _isSubmissionPath(String path) =>
      path.startsWith('formula_requests/') ||
      path.startsWith('formula_feedback/') ||
      path.startsWith('formula_reports/');

  static bool _isSubmissionCollection(String col) =>
      col == 'formula_requests' ||
      col == 'formula_feedback' ||
      col == 'formula_reports';

  @override
  Future<FirestoreDocumentSnapshot?> getDocWithMetadata(
    String path, {
    bool useUserAuth = false,
  }) async {
    authAudit.add((op: 'GET', path: path, useUserAuth: useUserAuth));
    ops.add('GET:${useUserAuth ? "user" : "admin"}:$path');

    final existing = docs[path];

    if (_isSubmissionPath(path)) {
      if (denyAllSubmissionReads) {
        throw PermissionDeniedException('GET $path -> PERMISSION_DENIED');
      }
      if (useUserAuth) {
        if (existing == null || existing['userId'] != testUserUid) {
          throw PermissionDeniedException(
            'GET $path -> PERMISSION_DENIED: Missing or insufficient permissions.',
          );
        }
      } else if (denyAdminGetOnNonexistentSubmissions && existing == null) {
        throw PermissionDeniedException(
          'GET $path -> PERMISSION_DENIED (nonexistent doc)',
        );
      }
    } else if (path.startsWith('users/')) {
      if (!useUserAuth) {
        throw PermissionDeniedException('GET $path requires user auth');
      }
    }

    if (existing == null) return null;
    return FirestoreDocumentSnapshot(
      data: _deepCopy(existing),
      updateTime: updateTimes[path] ?? _bumpUpdateTime(path),
    );
  }

  @override
  Future<Map<String, dynamic>?> getDoc(
    String path, {
    bool useUserAuth = false,
  }) async {
    final snap = await getDocWithMetadata(path, useUserAuth: useUserAuth);
    return snap?.data;
  }

  @override
  Future<Map<String, Map<String, dynamic>>> listCollectionDocs(
    String collectionPath, {
    bool useUserAuth = false,
  }) async {
    authAudit.add((op: 'LIST', path: collectionPath, useUserAuth: useUserAuth));
    ops.add('LIST:${useUserAuth ? "user" : "admin"}:$collectionPath');

    if (_isSubmissionCollection(collectionPath)) {
      if (denyAllSubmissionReads || useUserAuth) {
        throw PermissionDeniedException(
          'LIST $collectionPath -> PERMISSION_DENIED',
        );
      }
    }

    final prefix = '$collectionPath/';
    final out = <String, Map<String, dynamic>>{};
    for (final entry in docs.entries) {
      if (entry.key.startsWith(prefix)) {
        final rest = entry.key.substring(prefix.length);
        if (!rest.contains('/')) {
          out[rest] = _deepCopy(entry.value);
        }
      }
    }
    return out;
  }

  @override
  Future<void> createDoc(
    String path,
    Map<String, dynamic> data, {
    bool useUserAuth = false,
  }) async {
    authAudit.add((op: 'CREATE', path: path, useUserAuth: useUserAuth));
    if (docs.containsKey(path)) {
      throw AlreadyExistsException(path);
    }

    if (_isSubmissionPath(path)) {
      if (!useUserAuth) {
        throw PermissionDeniedException('CREATE $path must use test user auth');
      }
      if (data['userId'] != testUserUid) {
        throw PermissionDeniedException('CREATE $path userId mismatch');
      }
      final expectedStatus =
          path.startsWith('formula_requests/') ? 'Pending' : 'Open';
      if (data['status'] != expectedStatus) {
        throw PermissionDeniedException(
          'CREATE $path rejected non-initial status "${data['status']}"',
        );
      }
      if (data.containsKey('adminResponse') ||
          data.containsKey('publishedFormulaId') ||
          data.containsKey('respondedAt')) {
        throw PermissionDeniedException(
          'CREATE $path rejected admin-only moderation fields on user create',
        );
      }
    } else if (path.startsWith('users/')) {
      if (!useUserAuth) {
        throw PermissionDeniedException('CREATE $path requires user auth');
      }
    } else {
      if (useUserAuth) {
        throw PermissionDeniedException('CREATE $path requires admin auth');
      }
    }

    docs[path] = _deepCopy(data);
    _bumpUpdateTime(path);
    ops.add('CREATE:${useUserAuth ? "user" : "admin"}:$path');
    writeOps.add('CREATE:$path');
  }

  @override
  Future<void> verifyFormula(String formulaId, String adminUid) async {
    authAudit.add((op: 'VERIFY', path: 'formulas/$formulaId', useUserAuth: false));
    final path = 'formulas/$formulaId';
    final d = docs[path];
    if (d == null) throw StateError('Missing $path');
    final now = DateTime.utc(2026, 12, 7, 13, 30, _versionClock % 60);
    d['status'] = 'verified';
    d['verifiedBy'] = adminUid;
    d['verifiedAt'] = now;
    d['updatedAt'] = now;
    _bumpUpdateTime(path);
    ops.add('VERIFY:$formulaId');
    writeOps.add('VERIFY:$formulaId');
  }

  @override
  Future<FormulaPublishResult> publishFormula(
    String formulaId, {
    Map<String, dynamic>? expectedManifestData,
  }) async {
    authAudit.add((op: 'PUBLISH', path: 'formulas/$formulaId', useUserAuth: false));
    final path = 'formulas/$formulaId';
    if (failFormulaPublishWithPermissionDenied) {
      throw PermissionDeniedException(
        'PUBLISH $path -> PERMISSION_DENIED: Missing or insufficient permissions.',
      );
    }
    final before = await getDocWithMetadata(path, useUserAuth: false);
    if (before == null) throw StateError('Formula $formulaId does not exist.');
    if (expectedManifestData != null &&
        !firestoreDataMatches(
          before.data,
          expectedManifestData,
          ignoreKeys: kFormulaWorkflowFields,
        )) {
      throw StateError('Formula $formulaId content differs from manifest.');
    }
    if (before.data['status'] != 'verified') {
      throw StateError('Only a verified formula can be published.');
    }
    final verifiedBy = '${before.data['verifiedBy'] ?? ''}'.trim();
    final verifiedAt = before.data['verifiedAt'];
    if (verifiedBy.isEmpty || verifiedAt is! DateTime) {
      throw StateError('Missing verifiedBy/verifiedAt metadata.');
    }
    if (failFormulaPublishWithConcurrentModification) {
      throw ConcurrentModificationException(
        'PUBLISH $path -> FAILED_PRECONDITION: updateTime mismatch.',
      );
    }

    final prevUpdate = before.updateTime!;
    final publishedAt = DateTime.now().toUtc();
    final d = docs[path]!;
    d['status'] = 'published';
    d['publishedAt'] = publishedAt;
    d['updatedAt'] = publishedAt;
    final newUpdate = _bumpUpdateTime(path);
    ops.add('PUBLISH:$formulaId');
    writeOps.add('PUBLISH:$formulaId');

    return FormulaPublishResult(
      formulaId: formulaId,
      verifiedBy: verifiedBy,
      verifiedAt: verifiedAt,
      publishedAt: publishedAt,
      previousUpdateTime: prevUpdate,
      newUpdateTime: newUpdate,
    );
  }

  @override
  Future<void> respondToRequest(
    String requestId, {
    required String status,
    required String response,
    String publishedFormulaId = '',
  }) async {
    authAudit.add((
      op: 'RESPOND_REQ',
      path: 'formula_requests/$requestId',
      useUserAuth: false,
    ));
    final path = 'formula_requests/$requestId';
    final d = docs[path];
    if (d == null) throw StateError('Missing $path');
    if (status == 'Completed') {
      final f = docs['formulas/$publishedFormulaId'];
      if (f == null || f['status'] != 'published') {
        throw StateError('Published formula required for Completed request.');
      }
      d['publishedFormulaId'] = publishedFormulaId;
    }
    d['status'] = status;
    d['adminResponse'] = response;
    d['respondedAt'] = DateTime.now().toUtc();
    _bumpUpdateTime(path);
    ops.add('RESPOND_REQ:$requestId:$status');
    writeOps.add('RESPOND_REQ:$requestId:$status');
  }

  @override
  Future<void> respondToSubmission(
    String collection,
    String id, {
    required String status,
    required String response,
  }) async {
    authAudit.add((
      op: 'RESPOND_SUB',
      path: '$collection/$id',
      useUserAuth: false,
    ));
    final path = '$collection/$id';
    final d = docs[path];
    if (d == null) throw StateError('Missing $path');
    d['status'] = status;
    d['adminResponse'] = response;
    d['respondedAt'] = DateTime.now().toUtc();
    _bumpUpdateTime(path);
    ops.add('RESPOND_SUB:$collection/$id:$status');
    writeOps.add('RESPOND_SUB:$collection/$id:$status');
  }

  static Map<String, dynamic> _deepCopy(Map<String, dynamic> m) {
    return {
      for (final e in m.entries)
        e.key: e.value is Map<String, dynamic>
            ? _deepCopy(e.value as Map<String, dynamic>)
            : e.value is List
                ? [
                    for (final item in e.value as List)
                      item is Map<String, dynamic> ? _deepCopy(item) : item,
                  ]
                : e.value,
    };
  }
}

Map<String, dynamic> _loadRealManifest() {
  final f = File('ColorCode_Full_System_Sample_Data.json');
  expect(f.existsSync(), isTrue, reason: 'Manifest must exist in project root.');
  return jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
}

void main() {
  group('ColorCode_Full_System_Sample_Data.json validation & schema parity', () {
    late Map<String, dynamic> raw;
    late ManifestValidationResult validation;

    setUpAll(() {
      raw = _loadRealManifest();
      validation = SeedManifestValidator.validate(raw);
    });

    test('validates all 365 records with zero errors and zero warnings', () {
      expect(validation.errors, isEmpty);
      expect(validation.warnings, isEmpty);
      expect(validation.isValid, isTrue);
      expect(validation.totalDocuments, 365);

      expect(validation.collections['vehicles']!.length, 15);
      expect(validation.collections['factory_colors']!.length, 25);
      expect(validation.collections['color_variants']!.length, 25);
      expect(validation.collections['paint_brands']!.length, 5);
      expect(validation.collections['product_lines']!.length, 10);
      expect(validation.collections['formulas']!.length, 60);
      expect(validation.collections['code_guides']!.length, 5);
      expect(validation.collections['formula_requests']!.length, 50);
      expect(validation.collections['formula_feedback']!.length, 50);
      expect(validation.collections['formula_reports']!.length, 50);

      expect(validation.userSubcollections['saved_formulas']!.length, 5);
      expect(validation.userSubcollections['recent_formulas']!.length, 10);
      expect(validation.userSubcollections['custom_formulas']!.length, 5);
      expect(validation.userSubcollections['paint_jobs']!.length, 50);

      expect(validation.formulaDesiredStatusCounts, {
        'published': 50,
        'draft': 5,
        'verified': 5,
      });
      expect(validation.nonDemoFormulaCount, 0);
      expect(validation.nonEmptyTdsCount, 0);
      expect(validation.paintJobTypeCounts, {'mixing': 25, 'manual': 25});
    });

    test('every manifest record deserializes cleanly via existing Dart models', () {
      for (final r in validation.collections['vehicles']!) {
        final m = VehicleModel.fromMap(r.id, r.data);
        expect(m.make, isNotEmpty);
        expect(m.model, isNotEmpty);
        expect(m.year, isNotEmpty);
      }
      for (final r in validation.collections['factory_colors']!) {
        final m = FactoryColorModel.fromMap(r.id, r.data);
        expect(m.code, equals(m.code.toUpperCase()));
        expect(m.vehicleIds, isNotEmpty);
      }
      for (final r in validation.collections['color_variants']!) {
        final m = ColorVariantModel.fromMap(r.id, r.data);
        expect(m.colorId, isNotEmpty);
        expect(m.description, isNotEmpty);
      }
      for (final r in validation.collections['paint_brands']!) {
        final m = PaintBrandModel.fromMap(r.id, r.data);
        expect(m.name, isNotEmpty);
      }
      for (final r in validation.collections['product_lines']!) {
        final m = ProductLineModel.fromMap(r.id, r.data);
        expect(m.brandId, isNotEmpty);
        expect(m.tdsSource.trim(), isEmpty);
      }
      for (final r in validation.collections['formulas']!) {
        final m = PaintFormulaModel.fromMap(r.id, r.data);
        expect(m.isDemo, isTrue);
        expect(m.status, 'draft');
        expect(m.components, isNotEmpty);
      }
      for (final r in validation.collections['code_guides']!) {
        final m = CodeGuideModel.fromMap(r.id, r.data);
        expect(m.make, isNotEmpty);
        expect(m.location, isNotEmpty);
      }
      for (final r in validation.collections['formula_requests']!) {
        final d = prepareDocumentData(r.data, testUserUid: 'test_uid_123');
        final m = FormulaRequestModel.fromMap(r.id, {
          ...d,
          'createdAt': (d['createdAt'] as DateTime).millisecondsSinceEpoch,
        });
        expect(m.userId, 'test_uid_123');
        expect(m.createdAt, isNotNull);
      }
      for (final r in validation.collections['formula_feedback']!) {
        final d = prepareDocumentData(r.data, testUserUid: 'test_uid_123');
        final m = FormulaFeedbackModel.fromMap(r.id, {
          ...d,
          'createdAt': (d['createdAt'] as DateTime).millisecondsSinceEpoch,
        });
        expect(m.userId, 'test_uid_123');
        expect(m.formulaId, isNotEmpty);
      }
      for (final r in validation.collections['formula_reports']!) {
        final d = prepareDocumentData(r.data, testUserUid: 'test_uid_123');
        final m = FormulaReportModel.fromMap(r.id, {
          ...d,
          'createdAt': (d['createdAt'] as DateTime).millisecondsSinceEpoch,
        });
        expect(m.userId, 'test_uid_123');
        expect(kValidReportIssueTypes, contains(m.issueType));
      }
      for (final r in validation.userSubcollections['saved_formulas']!) {
        final m = SavedFormulaModel.fromMap(r.id, r.data);
        expect(m.isDemo, isTrue);
      }
      for (final r in validation.userSubcollections['recent_formulas']!) {
        final m = SavedFormulaModel.fromMap(r.id, r.data);
        expect(m.isDemo, isTrue);
      }
      for (final r in validation.userSubcollections['custom_formulas']!) {
        final m = CustomFormulaModel.fromMap(r.id, r.data);
        expect(m.components, isNotEmpty);
      }
      for (final r in validation.userSubcollections['paint_jobs']!) {
        final d = prepareDocumentData(r.data, testUserUid: 'test_uid_123');
        final m = PaintJobModel.fromMap(r.id, {
          ...d,
          'createdAt': (d['createdAt'] as DateTime).millisecondsSinceEpoch,
        });
        expect(m.createdAt, isNotNull);
        if (m.isMixing) {
          expect(m.isDemo, isTrue);
          expect(m.steps, isNotEmpty);
        }
      }
    });
  });

  group('Ownership-based security rules, token routing, and moderation workflow', () {
    late ManifestValidationResult validation;

    setUpAll(() {
      validation = SeedManifestValidator.validate(_loadRealManifest());
    });

    test('remote dry-run performs zero writes and passes all 365 checks under ownership rules', () async {
      final store = _RuleEnforcingFirestoreStore();
      final seeder = DemoDataSeeder(
        store: store,
        adminUid: 'admin_uid_001',
        testUserUid: 'user_uid_001',
        dryRun: true,
      );
      final report = await seeder.run(validation);

      expect(store.docs, isEmpty);
      expect(store.writeOps, isEmpty);
      expect(report.countKind(SeedOutcomeKind.created), 365);
      expect(report.conflicts, isEmpty);
      expect(report.blocked, isEmpty);
      expect(report.failures, isEmpty);

      final submissionGets = store.authAudit.where(
        (a) =>
            a.op == 'GET' &&
            (a.path.startsWith('formula_requests/') ||
                a.path.startsWith('formula_feedback/') ||
                a.path.startsWith('formula_reports/')),
      );
      expect(submissionGets.length, 150);
      expect(submissionGets.every((a) => a.useUserAuth == false), isTrue);

      final userSubGets = store.authAudit.where(
        (a) => a.op == 'GET' && a.path.startsWith('users/user_uid_001/'),
      );
      expect(userSubGets.length, 70);
      expect(userSubGets.every((a) => a.useUserAuth == true), isTrue);
    });

    test('falls back to authorized Admin LIST when Admin GET on nonexistent submission is denied', () async {
      final store = _RuleEnforcingFirestoreStore(
        denyAdminGetOnNonexistentSubmissions: true,
      );
      final seeder = DemoDataSeeder(
        store: store,
        adminUid: 'admin_uid_001',
        testUserUid: 'user_uid_001',
        dryRun: true,
      );
      final report = await seeder.run(validation);

      expect(store.writeOps, isEmpty);
      expect(report.countKind(SeedOutcomeKind.created), 365);
      expect(report.failures, isEmpty);
      expect(
        store.authAudit.where((a) => a.op == 'LIST' && a.useUserAuth == false).length,
        3,
      );
    });

    test('never treats PERMISSION_DENIED as nonexistent when both Admin GET and LIST are denied', () async {
      final store = _RuleEnforcingFirestoreStore(denyAllSubmissionReads: true);
      final seeder = DemoDataSeeder(
        store: store,
        adminUid: 'admin_uid_001',
        testUserUid: 'user_uid_001',
        dryRun: false,
      );
      final report = await seeder.run(validation);

      expect(report.failures.length, 150);
      expect(report.permissionErrors.length, 150);
      expect(
        store.docs.keys.where(
          (k) =>
              k.startsWith('formula_requests/') ||
              k.startsWith('formula_feedback/') ||
              k.startsWith('formula_reports/'),
        ),
        isEmpty,
      );
    });

    test('interrupted 210-doc import reports 50 partial formulas, stops 155 dependents, pilots 1 publish, and resumes cleanly to 365/365', () async {
      // Phase 1: Simulate exact interrupted live run (publication denied on all 50 target formulas).
      final store = _RuleEnforcingFirestoreStore(
        failFormulaPublishWithPermissionDenied: true,
      );
      final liveSeeder = DemoDataSeeder(
        store: store,
        adminUid: 'admin_uid_001',
        testUserUid: 'user_uid_001',
        dryRun: false,
      );
      final interrupted = await liveSeeder.run(validation);

      // Exact live state reproduced: 210 docs created, 50 partial formulas, 155 blocked dependents!
      expect(store.docs.length, 210);
      expect(interrupted.documentsCreated, 210);
      expect(interrupted.formulasVerified, 55);
      expect(interrupted.formulasPublished, 0);
      expect(interrupted.partials.length, 50);
      expect(interrupted.permissionErrors.length, 50);
      expect(interrupted.blocked.length, 155);
      expect(interrupted.conflicts, isEmpty);
      expect(interrupted.failures, isEmpty);

      // Capture original verifiedBy / verifiedAt metadata on all 55 verified formulas.
      final originalVerifiedMeta = <String, ({String by, DateTime at})>{};
      for (final f in validation.collections['formulas']!) {
        final doc = store.docs['formulas/${f.id}']!;
        if (doc['status'] == 'verified') {
          originalVerifiedMeta[f.id] = (
            by: doc['verifiedBy'] as String,
            at: doc['verifiedAt'] as DateTime,
          );
        }
      }
      expect(originalVerifiedMeta.length, 55);

      // Phase 2: Re-enable publication and run read-only remote DRY-RUN on the 210-doc state.
      store.failFormulaPublishWithPermissionDenied = false;
      final writesBeforeDryRun = store.writeOps.length;
      final dryRunSeeder = DemoDataSeeder(
        store: store,
        adminUid: 'admin_uid_001',
        testUserUid: 'user_uid_001',
        dryRun: true,
      );
      final resumeDryRun = await dryRunSeeder.run(validation);

      expect(store.writeOps.length, writesBeforeDryRun); // 0 writes!
      expect(resumeDryRun.countKind(SeedOutcomeKind.skipped), 160);
      expect(resumeDryRun.countKind(SeedOutcomeKind.transitioned), 50); // 50 verified -> published
      expect(resumeDryRun.countKind(SeedOutcomeKind.created), 155); // 155 missing docs
      expect(resumeDryRun.conflicts, isEmpty);
      expect(resumeDryRun.blocked, isEmpty);
      expect(resumeDryRun.failures, isEmpty);

      // Phase 3: Pilot ONE single formula publication (ccdemo_formula_001) before bulk resume.
      final f1 = validation.collections['formulas']!.first;
      final pilotResult = await store.publishFormula(
        f1.id,
        expectedManifestData: prepareDocumentData(f1.data),
      );
      expect(pilotResult.formulaId, 'ccdemo_formula_001');
      expect(store.docs['formulas/ccdemo_formula_001']!['status'], 'published');
      expect(
        store.docs['formulas/ccdemo_formula_001']!['verifiedBy'],
        originalVerifiedMeta['ccdemo_formula_001']!.by,
      );
      expect(
        store.docs['formulas/ccdemo_formula_001']!['verifiedAt'],
        originalVerifiedMeta['ccdemo_formula_001']!.at,
      );

      // Phase 4: Resume bulk live import for the remaining 49 publications + 155 missing records.
      final resumed = await liveSeeder.run(validation);
      expect(resumed.countKind(SeedOutcomeKind.skipped), 161); // 160 + pilot formula
      expect(resumed.countKind(SeedOutcomeKind.transitioned), 49);
      expect(resumed.countKind(SeedOutcomeKind.created), 155);
      expect(resumed.documentsCreated, 155);
      expect(resumed.formulasVerified, 0); // NEVER re-verified already-verified formulas!
      expect(resumed.formulasPublished, 49);
      expect(resumed.partials, isEmpty);
      expect(resumed.conflicts, isEmpty);
      expect(resumed.blocked, isEmpty);
      expect(resumed.failures, isEmpty);
      expect(store.docs.length, 365);

      // Verify ALL 55 original verifiedBy and verifiedAt timestamps were preserved verbatim.
      for (final entry in originalVerifiedMeta.entries) {
        final doc = store.docs['formulas/${entry.key}']!;
        expect(doc['verifiedBy'], entry.value.by);
        expect(doc['verifiedAt'], entry.value.at);
      }

      // Post-import verification confirms exact 365/365 counts & statuses.
      final summary = await verifySeededData(
        store: store,
        manifest: validation,
        testUserUid: 'user_uid_001',
      );
      expect(summary.totalPresent, 365);
      expect(summary.missingIds, isEmpty);
      expect(summary.formulaActualStatuses, {
        'published': 50,
        'draft': 5,
        'verified': 5,
      });
      expect(summary.requestActualStatuses, {
        'Pending': 12,
        'Under Review': 10,
        'Approved': 8,
        'Rejected': 5,
        'Completed': 15,
      });
      expect(summary.feedbackActualStatuses, {
        'Open': 12,
        'Under Review': 8,
        'Resolved': 25,
        'Dismissed': 5,
      });
      expect(summary.reportActualStatuses, {
        'Open': 15,
        'Under Review': 10,
        'Resolved': 20,
        'Dismissed': 5,
      });
      expect(summary.paintJobActualTypes, {'mixing': 25, 'manual': 25});
      expect(summary.verifiedByAdminCount, 55);
      expect(summary.allDemoFlagsPreserved, isTrue);
      expect(summary.allTdsSourcesEmpty, isTrue);

      // Phase 5: Idempotent rerun writes ZERO documents.
      final writesBeforeRerun = store.writeOps.length;
      final rerun = await liveSeeder.run(validation);
      expect(rerun.countKind(SeedOutcomeKind.skipped), 365);
      expect(rerun.countKind(SeedOutcomeKind.created), 0);
      expect(rerun.countKind(SeedOutcomeKind.transitioned), 0);
      expect(rerun.conflicts, isEmpty);
      expect(rerun.failures, isEmpty);
      expect(store.writeOps.length, writesBeforeRerun);
    });

    test('concurrent modification failure stops publication and blocks dependent records safely', () async {
      final store = _RuleEnforcingFirestoreStore(
        failFormulaPublishWithConcurrentModification: true,
      );
      final seeder = DemoDataSeeder(
        store: store,
        adminUid: 'admin_uid_001',
        testUserUid: 'user_uid_001',
        dryRun: false,
      );
      final report = await seeder.run(validation);

      expect(report.partials.length, 50);
      expect(report.concurrentModificationErrors.length, 50);
      expect(report.blocked.length, 155);
      expect(
        store.docs['formulas/ccdemo_formula_001']!['status'],
        'verified',
      );
    });

    test('detects submission/catalog conflicts without overwriting and resumes unfinished transitions', () async {
      final store = _RuleEnforcingFirestoreStore();

      store.docs['vehicles/ccdemo_vehicle_015'] = {
        'make': 'Hyundai',
        'model': 'Accent CUSTOM EDIT',
        'year': '2022',
        'market': 'Philippines - DEMO catalog',
        'createdAt': DateTime.parse('2026-11-16T23:00:00Z').toUtc(),
      };

      final f1 = validation.collections['formulas']!.first;
      store.docs['formulas/${f1.id}'] = prepareDocumentData(f1.data);

      final f51 = validation.collections['formulas']!
          .firstWhere((f) => f.id == 'ccdemo_formula_051');
      store.docs['formulas/${f51.id}'] = {
        ...prepareDocumentData(f51.data),
        'status': 'published',
      };

      final completedReq = validation.collections['formula_requests']!
          .firstWhere((r) => r.data['status'] == 'Completed');
      final prepReq = prepareDocumentData(completedReq.data, testUserUid: 'user_uid_001');
      store.docs['formula_requests/${completedReq.id}'] = {
        'userId': prepReq['userId'],
        'make': prepReq['make'],
        'model': prepReq['model'],
        'year': prepReq['year'],
        'colorCode': prepReq['colorCode'],
        'preferredBrand': prepReq['preferredBrand'],
        'photoUrl': prepReq['photoUrl'],
        'status': 'Pending',
        'createdAt': prepReq['createdAt'],
      };

      final fb1 = validation.collections['formula_feedback']!.first;
      final prepFb = prepareDocumentData(fb1.data, testUserUid: 'user_uid_001');
      store.docs['formula_feedback/${fb1.id}'] = {
        ...prepFb,
        'message': 'USER EDITED FEEDBACK',
      };

      final rp1 = validation.collections['formula_reports']!.first;
      final prepRp = prepareDocumentData(rp1.data, testUserUid: 'user_uid_001');
      store.docs['formula_reports/${rp1.id}'] = {
        ...prepRp,
        'status': 'Dismissed',
        'adminResponse': 'Manual admin override',
      };

      final seeder = DemoDataSeeder(
        store: store,
        adminUid: 'admin_uid_001',
        testUserUid: 'user_uid_001',
        dryRun: false,
      );
      final report = await seeder.run(validation);

      expect(store.docs['vehicles/ccdemo_vehicle_015']!['model'], 'Accent CUSTOM EDIT');
      expect(report.conflicts.any((c) => c.id == 'ccdemo_vehicle_015'), isTrue);

      expect(store.docs['formulas/ccdemo_formula_001']!['status'], 'published');
      expect(
        report.outcomes.any(
          (o) => o.id == 'ccdemo_formula_001' && o.kind == SeedOutcomeKind.transitioned,
        ),
        isTrue,
      );

      expect(store.docs['formulas/ccdemo_formula_051']!['status'], 'published');
      expect(report.conflicts.any((c) => c.id == 'ccdemo_formula_051'), isTrue);

      expect(store.docs['formula_requests/${completedReq.id}']!['status'], 'Completed');
      expect(
        report.outcomes.any(
          (o) => o.id == completedReq.id && o.kind == SeedOutcomeKind.transitioned,
        ),
        isTrue,
      );

      expect(store.docs['formula_feedback/${fb1.id}']!['message'], 'USER EDITED FEEDBACK');
      expect(report.conflicts.any((c) => c.id == fb1.id), isTrue);

      expect(store.docs['formula_reports/${rp1.id}']!['status'], 'Dismissed');
      expect(report.conflicts.any((c) => c.id == rp1.id), isTrue);
      expect(report.blocked, isNotEmpty);
    });

    test('createDoc enforces create-only precondition (AlreadyExistsException never overwrites)', () async {
      final store = _RuleEnforcingFirestoreStore();
      await store.createDoc('vehicles/v1', {'make': 'Toyota'}, useUserAuth: false);
      await expectLater(
        store.createDoc('vehicles/v1', {'make': 'Honda'}, useUserAuth: false),
        throwsA(isA<AlreadyExistsException>()),
      );
      expect(store.docs['vehicles/v1']!['make'], 'Toyota');
    });

    test('blocks user-scoped records safely when testUserUid is missing', () async {
      final store = _RuleEnforcingFirestoreStore();
      final seeder = DemoDataSeeder(
        store: store,
        adminUid: 'admin_uid_001',
        testUserUid: null,
        dryRun: false,
      );
      final report = await seeder.run(validation);
      expect(report.countKind(SeedOutcomeKind.created), 145);
      expect(report.countKind(SeedOutcomeKind.blocked), 220);
      expect(report.failures, isEmpty);
    });
  });

  group('HttpFirestoreStore conditional updateTime publish over HTTP', () {
    test('uses conditional currentDocument.updateTime commit (never beginTransaction), confirms post-publish read, and rejects concurrent modification', () async {
      var serverUpdateTime = '2026-12-07T13:50:00.123456Z';
      final verifiedAt = '2026-12-07T13:45:00.000Z';
      var status = 'verified';
      String? publishedAt;
      var simulateConcurrentEditBeforeCommit = false;
      var sawBeginTransaction = false;
      Map<String, dynamic>? capturedCommitBody;

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) async {
        final path = req.uri.path;
        if (path.endsWith(':beginTransaction')) {
          sawBeginTransaction = true;
          req.response.statusCode = 403;
          req.response.write(jsonEncode({
            'error': {'status': 'PERMISSION_DENIED', 'message': 'beginTransaction forbidden'},
          }));
          await req.response.close();
          return;
        }

        if (req.method == 'GET' && path.endsWith('/formulas/ccdemo_formula_001')) {
          final fields = FirestoreCodec.encodeFields({
            'colorId': 'ccdemo_color_001',
            'status': status,
            'isDemo': true,
            'verifiedBy': 'admin_real_uid',
            'verifiedAt': verifiedAt,
            'publishedAt': ?publishedAt,
          });
          req.response.statusCode = 200;
          req.response.write(jsonEncode({
            'name': 'projects/colorcode-87805/databases/(default)/documents/formulas/ccdemo_formula_001',
            'fields': fields,
            'updateTime': serverUpdateTime,
          }));
          await req.response.close();
          return;
        }

        if (req.method == 'POST' && path.endsWith(':commit')) {
          final rawBody = await utf8.decoder.bind(req).join();
          capturedCommitBody = jsonDecode(rawBody) as Map<String, dynamic>;
          final write = (capturedCommitBody!['writes'] as List).first as Map<String, dynamic>;
          final precond = write['currentDocument'] as Map<String, dynamic>?;
          if (simulateConcurrentEditBeforeCommit ||
              precond?['updateTime'] != serverUpdateTime) {
            req.response.statusCode = 400;
            req.response.write(jsonEncode({
              'error': {
                'status': 'FAILED_PRECONDITION',
                'message': 'the stored version does not match the required base version.',
              },
            }));
            await req.response.close();
            return;
          }
          status = 'published';
          publishedAt = '2026-12-07T14:00:00.000Z';
          serverUpdateTime = '2026-12-07T14:00:00.654321Z';
          req.response.statusCode = 200;
          req.response.write(jsonEncode({'writeResults': [{}]}));
          await req.response.close();
          return;
        }

        req.response.statusCode = 404;
        await req.response.close();
      });

      final store = HttpFirestoreStore(
        projectId: 'colorcode-87805',
        adminBearerToken: 'fake_admin_jwt',
        emulatorHost: '127.0.0.1:${server.port}',
      );

      try {
        // 1. Concurrent modification between GET and :commit MUST fail with ConcurrentModificationException.
        simulateConcurrentEditBeforeCommit = true;
        await expectLater(
          store.publishFormula('ccdemo_formula_001'),
          throwsA(isA<ConcurrentModificationException>()),
        );
        expect(status, 'verified'); // unmodified!
        expect(sawBeginTransaction, isFalse);

        // 2. Normal conditional publish succeeds, sends updateTime precondition + status mask, and preserves metadata.
        simulateConcurrentEditBeforeCommit = false;
        final result = await store.publishFormula('ccdemo_formula_001');
        expect(sawBeginTransaction, isFalse);
        expect(result.formulaId, 'ccdemo_formula_001');
        expect(result.verifiedBy, 'admin_real_uid');
        expect(result.verifiedAt, DateTime.parse(verifiedAt).toUtc());
        expect(result.publishedAt, DateTime.parse('2026-12-07T14:00:00.000Z').toUtc());
        expect(result.previousUpdateTime, '2026-12-07T13:50:00.123456Z');
        expect(result.newUpdateTime, '2026-12-07T14:00:00.654321Z');

        final write = (capturedCommitBody!['writes'] as List).first as Map<String, dynamic>;
        expect(write['currentDocument'], {'updateTime': '2026-12-07T13:50:00.123456Z'});
        expect(write['updateMask'], {'fieldPaths': ['status']});
      } finally {
        store.close();
        await server.close(force: true);
      }
    });
  });

  group('FirestoreCodec round-trip', () {
    test('encodes documented timestamps as timestampValue and decodes back to UTC DateTime', () {
      final encoded = FirestoreCodec.encodeFields({
        'name': 'Demo',
        'version': 2,
        'ratio': 0.5,
        'isDemo': true,
        'photoUrl': null,
        'createdAt': '2026-11-02T09:00:00Z',
        'vehicleIds': ['v1', 'v2'],
      });
      expect(encoded['createdAt'], {'timestampValue': '2026-11-02T09:00:00.000Z'});
      expect(encoded['version'], {'integerValue': '2'});
      expect(encoded['ratio'], {'doubleValue': 0.5});
      expect(encoded['isDemo'], {'booleanValue': true});
      expect(encoded['photoUrl'], {'nullValue': null});

      final decoded = FirestoreCodec.decodeFields(encoded);
      expect(decoded['createdAt'], DateTime.parse('2026-11-02T09:00:00Z').toUtc());
      expect(decoded['version'], 2);
      expect(decoded['ratio'], 0.5);
      expect(decoded['vehicleIds'], ['v1', 'v2']);
    });
  });
}
