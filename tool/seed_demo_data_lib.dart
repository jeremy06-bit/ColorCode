import 'dart:convert';
import 'dart:io';

/// Expected Firebase project ID from lib/firebase_options.dart and firebase.json.
const String kDefaultProjectId = 'colorcode-87805';

/// Placeholder token used inside the seed manifest for user-scoped records.
const String kTestUserUidPlaceholder = r'${TEST_USER_UID}';

/// All supported unit values in ColorCode (PaintCalculationMixingService).
const Set<String> kValidUnits = {'g', 'kg', 'ml', 'l'};

/// Valid formula workflow states.
const Set<String> kValidFormulaStatuses = {'draft', 'verified', 'published'};

/// Valid formula_requests status strings (FormulaRequestModel / ManageFormulaRequestsView).
const Set<String> kValidRequestStatuses = {
  'Pending',
  'Under Review',
  'Approved',
  'Rejected',
  'Completed',
};

/// Valid formula_feedback and formula_reports status strings.
const Set<String> kValidSubmissionStatuses = {
  'Open',
  'Under Review',
  'Resolved',
  'Dismissed',
};

/// Valid formula_reports issueType strings (ReportIncorrectFormulaView).
const Set<String> kValidReportIssueTypes = {
  'Incorrect quantity',
  'Missing component',
  'Incorrect vehicle information',
  'Unexpected color result',
  'Other',
};

/// Documented timestamp field names across all collections/subcollections.
const Set<String> kTimestampFields = {
  'createdAt',
  'updatedAt',
  'savedAt',
  'viewedAt',
  'respondedAt',
  'verifiedAt',
  'publishedAt',
};

/// Workflow-managed fields on formulas that may differ after legitimate
/// draft -> verified -> published transitions.
const Set<String> kFormulaWorkflowFields = {
  'status',
  'verifiedBy',
  'verifiedAt',
  'publishedAt',
  'updatedAt',
};

/// Top-level collection keys in strict dependency import order.
const List<String> kCatalogCollectionsOrder = [
  'vehicles',
  'factory_colors',
  'color_variants',
  'paint_brands',
  'product_lines',
  'formulas',
  'code_guides',
];

const List<String> kSubmissionCollectionsOrder = [
  'formula_requests',
  'formula_feedback',
  'formula_reports',
];

const List<String> kUserSubcollectionsOrder = [
  'saved_formulas',
  'recent_formulas',
  'custom_formulas',
  'paint_jobs',
];

class SeedRecord {
  const SeedRecord({
    required this.collection,
    required this.id,
    required this.data,
    this.desiredStatus,
    this.isUserSubcollection = false,
  });

  final String collection;
  final String id;
  final Map<String, dynamic> data;
  final String? desiredStatus;
  final bool isUserSubcollection;
}

class ValidationIssue {
  const ValidationIssue({
    required this.severity, // 'error' | 'warning'
    required this.path,
    required this.message,
  });

  final String severity;
  final String path;
  final String message;

  @override
  String toString() => '[${severity.toUpperCase()}] $path: $message';
}

class ManifestValidationResult {
  ManifestValidationResult({
    required this.format,
    required this.notice,
    required this.collections,
    required this.userSubcollections,
    required this.issues,
    required this.formulaDesiredStatusCounts,
    required this.requestStatusCounts,
    required this.feedbackStatusCounts,
    required this.reportStatusCounts,
    required this.reportIssueTypeCounts,
    required this.paintJobTypeCounts,
    required this.nonEmptyTdsCount,
    required this.nonDemoFormulaCount,
    required this.exportRestrictedFormulaCount,
    required this.earliestTimestamp,
    required this.latestTimestamp,
  });

  final String format;
  final String notice;
  final Map<String, List<SeedRecord>> collections;
  final Map<String, List<SeedRecord>> userSubcollections;
  final List<ValidationIssue> issues;
  final Map<String, int> formulaDesiredStatusCounts;
  final Map<String, int> requestStatusCounts;
  final Map<String, int> feedbackStatusCounts;
  final Map<String, int> reportStatusCounts;
  final Map<String, int> reportIssueTypeCounts;
  final Map<String, int> paintJobTypeCounts;
  final int nonEmptyTdsCount;
  final int nonDemoFormulaCount;
  final int exportRestrictedFormulaCount;
  final DateTime? earliestTimestamp;
  final DateTime? latestTimestamp;

  List<ValidationIssue> get errors =>
      issues.where((i) => i.severity == 'error').toList();
  List<ValidationIssue> get warnings =>
      issues.where((i) => i.severity == 'warning').toList();

  bool get isValid => errors.isEmpty;

  int get totalDocuments {
    var total = 0;
    for (final list in collections.values) {
      total += list.length;
    }
    for (final list in userSubcollections.values) {
      total += list.length;
    }
    return total;
  }
}

/// Validates the ColorCode seed manifest programmatically against
/// SYSTEM.md and the Dart models/services in lib/.
class SeedManifestValidator {
  static final RegExp _isoUtcRegex =
      RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$');

  static ManifestValidationResult validate(
    Map<String, dynamic> raw, {
    DateTime? referenceNow,
  }) {
    final now = (referenceNow ?? DateTime.now()).toUtc();
    final issues = <ValidationIssue>[];

    final format = '${raw['format'] ?? ''}';
    final notice = '${raw['notice'] ?? ''}';
    if (format.isEmpty) {
      issues.add(const ValidationIssue(
        severity: 'error',
        path: 'format',
        message: 'Missing manifest format identifier.',
      ));
    }

    final rawCollections = raw['collections'];
    final rawUserSub = raw['userSubcollections'];
    if (rawCollections is! Map<String, dynamic>) {
      issues.add(const ValidationIssue(
        severity: 'error',
        path: 'collections',
        message: 'Missing or invalid top-level collections map.',
      ));
      return _emptyResult(format, notice, issues);
    }

    final rawUserCols = rawUserSub is Map<String, dynamic> &&
            rawUserSub['collections'] is Map<String, dynamic>
        ? rawUserSub['collections'] as Map<String, dynamic>
        : <String, dynamic>{};

    final parsedCols = <String, List<SeedRecord>>{};
    final parsedUserCols = <String, List<SeedRecord>>{};

    for (final col in [...kCatalogCollectionsOrder, ...kSubmissionCollectionsOrder]) {
      parsedCols[col] = _parseRecordList(
        rawCollections[col],
        col,
        false,
        issues,
      );
    }

    for (final col in kUserSubcollectionsOrder) {
      parsedUserCols[col] = _parseRecordList(
        rawUserCols[col],
        col,
        true,
        issues,
      );
    }

    // Build lookup indexes and check duplicate IDs.
    final vehicleMap = _indexById(parsedCols['vehicles']!, 'vehicles', issues);
    final colorMap =
        _indexById(parsedCols['factory_colors']!, 'factory_colors', issues);
    final variantMap =
        _indexById(parsedCols['color_variants']!, 'color_variants', issues);
    final brandMap =
        _indexById(parsedCols['paint_brands']!, 'paint_brands', issues);
    final lineMap =
        _indexById(parsedCols['product_lines']!, 'product_lines', issues);
    final formulaMap = _indexById(parsedCols['formulas']!, 'formulas', issues);
    _indexById(parsedCols['code_guides']!, 'code_guides', issues);
    _indexById(parsedCols['formula_requests']!, 'formula_requests', issues);
    _indexById(parsedCols['formula_feedback']!, 'formula_feedback', issues);
    _indexById(parsedCols['formula_reports']!, 'formula_reports', issues);
    _indexById(parsedUserCols['saved_formulas']!, 'saved_formulas', issues);
    _indexById(parsedUserCols['recent_formulas']!, 'recent_formulas', issues);
    _indexById(parsedUserCols['custom_formulas']!, 'custom_formulas', issues);
    _indexById(parsedUserCols['paint_jobs']!, 'paint_jobs', issues);

    DateTime? minTs;
    DateTime? maxTs;

    DateTime? checkIso(dynamic value, String path, {bool allowNull = false}) {
      if (value == null) {
        if (!allowNull) {
          issues.add(ValidationIssue(
            severity: 'error',
            path: path,
            message: 'Required timestamp is null.',
          ));
        }
        return null;
      }
      if (value is! String || !_isoUtcRegex.hasMatch(value)) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: path,
          message: 'Invalid ISO-8601 UTC timestamp: $value',
        ));
        return null;
      }
      final dt = DateTime.tryParse(value)?.toUtc();
      if (dt == null) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: path,
          message: 'Unparseable timestamp: $value',
        ));
        return null;
      }
      if (dt.isAfter(now.add(const Duration(minutes: 5)))) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: path,
          message: 'Timestamp is in the future: $value (now: ${now.toIso8601String()})',
        ));
      }
      if (minTs == null || dt.isBefore(minTs!)) minTs = dt;
      if (maxTs == null || dt.isAfter(maxTs!)) maxTs = dt;
      return dt;
    }

    void checkNullableUrl(dynamic value, String path) {
      if (value == null) return;
      if (value is! String) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: path,
          message: 'Image URL must be String or null.',
        ));
        return;
      }
      final uri = Uri.tryParse(value);
      if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: path,
          message: 'Invalid image URL: $value',
        ));
      }
    }

    // 1. Vehicles
    for (final v in parsedCols['vehicles']!) {
      final p = 'vehicles/${v.id}';
      final d = v.data;
      _requireNonEmptyString(d['make'], '$p.make', issues);
      _requireNonEmptyString(d['model'], '$p.model', issues);
      _requireNonEmptyString(d['year'], '$p.year', issues);
      if (d['market'] is! String) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.market',
          message: 'market must be a String.',
        ));
      }
      checkIso(d['createdAt'], '$p.createdAt');
    }

    // 2. Factory Colors
    for (final fc in parsedCols['factory_colors']!) {
      final p = 'factory_colors/${fc.id}';
      final d = fc.data;
      final code = d['code'];
      if (code is! String || code.trim().isEmpty) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.code',
          message: 'code must be a non-empty String.',
        ));
      } else if (code != code.toUpperCase()) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.code',
          message: 'code must be UPPERCASE (found "$code").',
        ));
      }
      _requireNonEmptyString(d['name'], '$p.name', issues);
      final vids = d['vehicleIds'];
      if (vids is! List || vids.isEmpty) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.vehicleIds',
          message: 'vehicleIds must be a non-empty list of vehicle IDs.',
        ));
      } else {
        for (final vid in vids) {
          if (vid is! String || !vehicleMap.containsKey(vid)) {
            issues.add(ValidationIssue(
              severity: 'error',
              path: '$p.vehicleIds',
              message: 'References missing vehicle ID: $vid',
            ));
          }
        }
      }
      checkIso(d['createdAt'], '$p.createdAt');
    }

    // 3. Color Variants
    for (final cv in parsedCols['color_variants']!) {
      final p = 'color_variants/${cv.id}';
      final d = cv.data;
      final colorId = d['colorId'];
      if (colorId is! String || !colorMap.containsKey(colorId)) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.colorId',
          message: 'References missing factory_color ID: $colorId',
        ));
      }
      _requireNonEmptyString(d['description'], '$p.description', issues);
      checkNullableUrl(d['swatchUrl'], '$p.swatchUrl');
      checkIso(d['createdAt'], '$p.createdAt');
    }

    // 4. Paint Brands
    for (final b in parsedCols['paint_brands']!) {
      final p = 'paint_brands/${b.id}';
      final d = b.data;
      _requireNonEmptyString(d['name'], '$p.name', issues);
      checkIso(d['createdAt'], '$p.createdAt');
    }

    // 5. Product Lines
    var nonEmptyTds = 0;
    for (final pl in parsedCols['product_lines']!) {
      final p = 'product_lines/${pl.id}';
      final d = pl.data;
      final brandId = d['brandId'];
      if (brandId is! String || !brandMap.containsKey(brandId)) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.brandId',
          message: 'References missing paint_brand ID: $brandId',
        ));
      }
      _requireNonEmptyString(d['name'], '$p.name', issues);
      if (d['reducerRatio'] is! num || (d['reducerRatio'] as num) < 0) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.reducerRatio',
          message: 'reducerRatio must be a non-negative number.',
        ));
      }
      if (d['hardenerRatio'] is! num || (d['hardenerRatio'] as num) < 0) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.hardenerRatio',
          message: 'hardenerRatio must be a non-negative number.',
        ));
      }
      final tds = d['tdsSource'];
      if (tds is! String) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.tdsSource',
          message: 'tdsSource must be a String.',
        ));
      } else if (tds.trim().isNotEmpty) {
        nonEmptyTds++;
        issues.add(ValidationIssue(
          severity: 'warning',
          path: '$p.tdsSource',
          message: 'Non-empty tdsSource on synthetic product line; verify TDS safety guard.',
        ));
      }
      checkIso(d['createdAt'], '$p.createdAt');
    }

    // 6. Formulas
    final desiredCounts = <String, int>{};
    var nonDemoFormulas = 0;
    var exportRestricted = 0;
    for (final f in parsedCols['formulas']!) {
      final p = 'formulas/${f.id}';
      final d = f.data;
      final desired = f.desiredStatus ?? 'draft';
      desiredCounts[desired] = (desiredCounts[desired] ?? 0) + 1;
      if (!kValidFormulaStatuses.contains(desired)) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.desiredStatus',
          message: 'Invalid desiredStatus: $desired',
        ));
      }
      if (d['status'] != 'draft') {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.status',
          message: 'Initial formula data.status must be "draft" (found "${d['status']}").',
        ));
      }
      if (d.containsKey('desiredStatus')) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.data.desiredStatus',
          message: 'desiredStatus is a manifest directive and must not exist inside Firestore data.',
        ));
      }
      if (d['isDemo'] != true) {
        nonDemoFormulas++;
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.isDemo',
          message: 'Demo formula must have isDemo == true.',
        ));
      }
      if (d['exportAllowed'] is! bool) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.exportAllowed',
          message: 'exportAllowed must be a bool.',
        ));
      } else if (d['exportAllowed'] == false) {
        exportRestricted++;
      }
      _requireNonEmptyString(d['source'], '$p.source', issues);
      if (d['version'] is! int || (d['version'] as int) < 1) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.version',
          message: 'version must be a positive int.',
        ));
      }

      final color = colorMap[d['colorId']];
      if (color == null) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.colorId',
          message: 'References missing factory_color ID: ${d['colorId']}',
        ));
      } else if (color.data['code'] != d['colorCode']) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.colorCode',
          message: 'Denormalized colorCode "${d['colorCode']}" != "${color.data['code']}".',
        ));
      }

      final variantId = '${d['variantId'] ?? ''}';
      if (variantId.isNotEmpty) {
        final variant = variantMap[variantId];
        if (variant == null) {
          issues.add(ValidationIssue(
            severity: 'error',
            path: '$p.variantId',
            message: 'References missing color_variant ID: $variantId',
          ));
        } else {
          if (variant.data['colorId'] != d['colorId']) {
            issues.add(ValidationIssue(
              severity: 'error',
              path: '$p.variantId',
              message: 'Variant belongs to color "${variant.data['colorId']}" != "${d['colorId']}".',
            ));
          }
          if (variant.data['description'] != d['variantName']) {
            issues.add(ValidationIssue(
              severity: 'error',
              path: '$p.variantName',
              message: 'Denormalized variantName mismatch.',
            ));
          }
        }
      }

      final brand = brandMap[d['brandId']];
      if (brand == null) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.brandId',
          message: 'References missing paint_brand ID: ${d['brandId']}',
        ));
      } else if (brand.data['name'] != d['brandName']) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.brandName',
          message: 'Denormalized brandName mismatch.',
        ));
      }

      final line = lineMap[d['productLineId']];
      if (line == null) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.productLineId',
          message: 'References missing product_line ID: ${d['productLineId']}',
        ));
      } else {
        if (line.data['brandId'] != d['brandId']) {
          issues.add(ValidationIssue(
            severity: 'error',
            path: '$p.productLineId',
            message: 'Product line brandId "${line.data['brandId']}" != "${d['brandId']}".',
          ));
        }
        if (line.data['name'] != d['productLineName']) {
          issues.add(ValidationIssue(
            severity: 'error',
            path: '$p.productLineName',
            message: 'Denormalized productLineName mismatch.',
          ));
        }
      }

      _validateComponents(d['components'], '$p.components', issues);
      checkIso(d['updatedAt'], '$p.updatedAt');
    }

    // 7. Code Guides
    for (final g in parsedCols['code_guides']!) {
      final p = 'code_guides/${g.id}';
      final d = g.data;
      _requireNonEmptyString(d['make'], '$p.make', issues);
      _requireNonEmptyString(d['location'], '$p.location', issues);
      checkNullableUrl(d['imageUrl'], '$p.imageUrl');
    }

    // 8. Formula Requests
    final reqStatuses = <String, int>{};
    for (final r in parsedCols['formula_requests']!) {
      final p = 'formula_requests/${r.id}';
      final d = r.data;
      final status = '${d['status'] ?? ''}';
      reqStatuses[status] = (reqStatuses[status] ?? 0) + 1;
      if (!kValidRequestStatuses.contains(status)) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.status',
          message: 'Invalid request status: $status',
        ));
      }
      _requireNonEmptyString(d['userId'], '$p.userId', issues);
      _requireNonEmptyString(d['make'], '$p.make', issues);
      _requireNonEmptyString(d['model'], '$p.model', issues);
      _requireNonEmptyString(d['year'], '$p.year', issues);
      checkNullableUrl(d['photoUrl'], '$p.photoUrl');
      final createdAt = checkIso(d['createdAt'], '$p.createdAt');
      final respondedAt =
          checkIso(d['respondedAt'], '$p.respondedAt', allowNull: true);
      if (createdAt != null &&
          respondedAt != null &&
          respondedAt.isBefore(createdAt)) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.respondedAt',
          message: 'respondedAt precedes createdAt.',
        ));
      }
      if (status == 'Completed') {
        final pubId = '${d['publishedFormulaId'] ?? ''}';
        final target = formulaMap[pubId];
        if (pubId.isEmpty || target == null) {
          issues.add(ValidationIssue(
            severity: 'error',
            path: '$p.publishedFormulaId',
            message: 'Completed request references missing formula: $pubId',
          ));
        } else if (target.desiredStatus != 'published') {
          issues.add(ValidationIssue(
            severity: 'error',
            path: '$p.publishedFormulaId',
            message:
                'Completed request references formula "$pubId" whose desiredStatus is "${target.desiredStatus}", not "published".',
          ));
        }
      }
    }

    // 9. Formula Feedback
    final fbStatuses = <String, int>{};
    for (final fb in parsedCols['formula_feedback']!) {
      final p = 'formula_feedback/${fb.id}';
      final d = fb.data;
      final status = '${d['status'] ?? ''}';
      fbStatuses[status] = (fbStatuses[status] ?? 0) + 1;
      if (!kValidSubmissionStatuses.contains(status)) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.status',
          message: 'Invalid feedback status: $status',
        ));
      }
      _requireNonEmptyString(d['userId'], '$p.userId', issues);
      _requireNonEmptyString(d['formulaLabel'], '$p.formulaLabel', issues);
      _requireNonEmptyString(d['message'], '$p.message', issues);
      final target = formulaMap[d['formulaId']];
      if (target == null) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.formulaId',
          message: 'References missing formula: ${d['formulaId']}',
        ));
      } else {
        if (target.desiredStatus != 'published') {
          issues.add(ValidationIssue(
            severity: 'error',
            path: '$p.formulaId',
            message: 'Feedback references non-published formula: ${d['formulaId']}',
          ));
        }
        if (target.data['version'] != d['formulaVersion']) {
          issues.add(ValidationIssue(
            severity: 'error',
            path: '$p.formulaVersion',
            message: 'formulaVersion mismatch against referenced formula.',
          ));
        }
      }
      final createdAt = checkIso(d['createdAt'], '$p.createdAt');
      final respondedAt =
          checkIso(d['respondedAt'], '$p.respondedAt', allowNull: true);
      if (createdAt != null &&
          respondedAt != null &&
          respondedAt.isBefore(createdAt)) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.respondedAt',
          message: 'respondedAt precedes createdAt.',
        ));
      }
    }

    // 10. Formula Reports
    final rpStatuses = <String, int>{};
    final rpTypes = <String, int>{};
    for (final rp in parsedCols['formula_reports']!) {
      final p = 'formula_reports/${rp.id}';
      final d = rp.data;
      final status = '${d['status'] ?? ''}';
      final issueType = '${d['issueType'] ?? ''}';
      rpStatuses[status] = (rpStatuses[status] ?? 0) + 1;
      rpTypes[issueType] = (rpTypes[issueType] ?? 0) + 1;
      if (!kValidSubmissionStatuses.contains(status)) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.status',
          message: 'Invalid report status: $status',
        ));
      }
      if (!kValidReportIssueTypes.contains(issueType)) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.issueType',
          message: 'Invalid report issueType: $issueType',
        ));
      }
      _requireNonEmptyString(d['userId'], '$p.userId', issues);
      _requireNonEmptyString(d['formulaLabel'], '$p.formulaLabel', issues);
      _requireNonEmptyString(d['message'], '$p.message', issues);
      checkNullableUrl(d['photoUrl'], '$p.photoUrl');
      final target = formulaMap[d['formulaId']];
      if (target == null) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.formulaId',
          message: 'References missing formula: ${d['formulaId']}',
        ));
      } else {
        if (target.desiredStatus != 'published') {
          issues.add(ValidationIssue(
            severity: 'error',
            path: '$p.formulaId',
            message: 'Report references non-published formula: ${d['formulaId']}',
          ));
        }
        if (target.data['version'] != d['formulaVersion']) {
          issues.add(ValidationIssue(
            severity: 'error',
            path: '$p.formulaVersion',
            message: 'formulaVersion mismatch against referenced formula.',
          ));
        }
      }
      final createdAt = checkIso(d['createdAt'], '$p.createdAt');
      final respondedAt =
          checkIso(d['respondedAt'], '$p.respondedAt', allowNull: true);
      if (createdAt != null &&
          respondedAt != null &&
          respondedAt.isBefore(createdAt)) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.respondedAt',
          message: 'respondedAt precedes createdAt.',
        ));
      }
    }

    // 11. User Subcollections: saved_formulas & recent_formulas
    for (final colName in ['saved_formulas', 'recent_formulas']) {
      final tsKey = colName == 'saved_formulas' ? 'savedAt' : 'viewedAt';
      for (final item in parsedUserCols[colName]!) {
        final p = '$colName/${item.id}';
        final d = item.data;
        final target = formulaMap[item.id];
        if (target == null) {
          issues.add(ValidationIssue(
            severity: 'error',
            path: p,
            message: 'Document ID must match a formula ID (missing ${item.id}).',
          ));
        } else {
          if (target.desiredStatus != 'published') {
            issues.add(ValidationIssue(
              severity: 'error',
              path: p,
              message: 'References non-published formula ${item.id}.',
            ));
          }
          for (final k in const [
            'colorCode',
            'variantName',
            'brandName',
            'productLineName',
            'version',
            'isDemo',
          ]) {
            if (d[k] != target.data[k]) {
              issues.add(ValidationIssue(
                severity: 'error',
                path: '$p.$k',
                message: 'Denormalized $k mismatch (${d[k]} vs ${target.data[k]}).',
              ));
            }
          }
        }
        checkIso(d[tsKey], '$p.$tsKey');
      }
    }

    // 12. User Subcollections: custom_formulas
    for (final cf in parsedUserCols['custom_formulas']!) {
      final p = 'custom_formulas/${cf.id}';
      final d = cf.data;
      _requireNonEmptyString(d['colorName'], '$p.colorName', issues);
      final unit = '${d['unit'] ?? ''}';
      if (!kValidUnits.contains(unit)) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.unit',
          message: 'Invalid unit: $unit',
        ));
      }
      _validateComponents(
        d['components'],
        '$p.components',
        issues,
        expectedUnit: unit,
      );
      checkNullableUrl(d['photoUrl'], '$p.photoUrl');
      checkIso(d['createdAt'], '$p.createdAt');
    }

    // 13. User Subcollections: paint_jobs
    final jobTypes = <String, int>{};
    for (final pj in parsedUserCols['paint_jobs']!) {
      final p = 'paint_jobs/${pj.id}';
      final d = pj.data;
      final type = '${d['type'] ?? ''}';
      jobTypes[type] = (jobTypes[type] ?? 0) + 1;
      if (type != 'mixing' && type != 'manual') {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.type',
          message: 'Invalid paint_job type: $type',
        ));
      }
      if (d['status'] != 'completed') {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$p.status',
          message: 'paint_job status must be "completed".',
        ));
      }
      checkIso(d['createdAt'], '$p.createdAt');

      if (type == 'mixing') {
        final target = formulaMap[d['formulaId']];
        if (target == null) {
          issues.add(ValidationIssue(
            severity: 'error',
            path: '$p.formulaId',
            message: 'Mixing job references missing formula: ${d['formulaId']}',
          ));
        } else {
          if (target.desiredStatus != 'published') {
            issues.add(ValidationIssue(
              severity: 'error',
              path: '$p.formulaId',
              message: 'Mixing job references non-published formula: ${d['formulaId']}',
            ));
          }
          if (d['isDemo'] != true) {
            issues.add(ValidationIssue(
              severity: 'error',
              path: '$p.isDemo',
              message: 'Synthetic mixing job must have isDemo == true.',
            ));
          }
        }
        final baseUnit = '${d['baseUnit'] ?? ''}';
        if (!kValidUnits.contains(baseUnit)) {
          issues.add(ValidationIssue(
            severity: 'error',
            path: '$p.baseUnit',
            message: 'Invalid baseUnit: $baseUnit',
          ));
        }
        if (d['baseAmount'] is! num || (d['baseAmount'] as num) <= 0) {
          issues.add(ValidationIssue(
            severity: 'error',
            path: '$p.baseAmount',
            message: 'baseAmount must be a positive number.',
          ));
        }
        final steps = d['steps'];
        if (steps is! List || steps.isEmpty) {
          issues.add(ValidationIssue(
            severity: 'error',
            path: '$p.steps',
            message: 'Mixing job must include non-empty steps.',
          ));
        } else {
          var running = 0.0;
          for (var i = 0; i < steps.length; i++) {
            final st = steps[i];
            if (st is! Map) {
              issues.add(ValidationIssue(
                severity: 'error',
                path: '$p.steps[$i]',
                message: 'Step must be a map.',
              ));
              continue;
            }
            final amount = st['amount'];
            final cumulative = st['cumulative'];
            if (amount is! num || amount <= 0 || cumulative is! num) {
              issues.add(ValidationIssue(
                severity: 'error',
                path: '$p.steps[$i]',
                message: 'Step amount/cumulative must be valid numbers.',
              ));
              continue;
            }
            running = ((running + amount.toDouble()) * 100).round() / 100;
            if ((running - cumulative.toDouble()).abs() > 0.02) {
              issues.add(ValidationIssue(
                severity: 'error',
                path: '$p.steps[$i].cumulative',
                message: 'Expected cumulative $running, got $cumulative.',
              ));
            }
          }
        }
      } else if (type == 'manual') {
        _requireNonEmptyString(d['vehicle'], '$p.vehicle', issues);
        checkNullableUrl(d['beforePhotoUrl'], '$p.beforePhotoUrl');
        checkNullableUrl(d['afterPhotoUrl'], '$p.afterPhotoUrl');
      }
    }

    return ManifestValidationResult(
      format: format,
      notice: notice,
      collections: parsedCols,
      userSubcollections: parsedUserCols,
      issues: issues,
      formulaDesiredStatusCounts: desiredCounts,
      requestStatusCounts: reqStatuses,
      feedbackStatusCounts: fbStatuses,
      reportStatusCounts: rpStatuses,
      reportIssueTypeCounts: rpTypes,
      paintJobTypeCounts: jobTypes,
      nonEmptyTdsCount: nonEmptyTds,
      nonDemoFormulaCount: nonDemoFormulas,
      exportRestrictedFormulaCount: exportRestricted,
      earliestTimestamp: minTs,
      latestTimestamp: maxTs,
    );
  }

  static ManifestValidationResult _emptyResult(
    String format,
    String notice,
    List<ValidationIssue> issues,
  ) =>
      ManifestValidationResult(
        format: format,
        notice: notice,
        collections: const {},
        userSubcollections: const {},
        issues: issues,
        formulaDesiredStatusCounts: const {},
        requestStatusCounts: const {},
        feedbackStatusCounts: const {},
        reportStatusCounts: const {},
        reportIssueTypeCounts: const {},
        paintJobTypeCounts: const {},
        nonEmptyTdsCount: 0,
        nonDemoFormulaCount: 0,
        exportRestrictedFormulaCount: 0,
        earliestTimestamp: null,
        latestTimestamp: null,
      );

  static List<SeedRecord> _parseRecordList(
    dynamic rawList,
    String collection,
    bool isUserSub,
    List<ValidationIssue> issues,
  ) {
    if (rawList is! List) {
      issues.add(ValidationIssue(
        severity: 'error',
        path: collection,
        message: 'Expected a JSON array.',
      ));
      return const [];
    }
    final out = <SeedRecord>[];
    for (var i = 0; i < rawList.length; i++) {
      final item = rawList[i];
      if (item is! Map<String, dynamic>) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$collection[$i]',
          message: 'Entry must be a JSON object.',
        ));
        continue;
      }
      final id = item['id'];
      final data = item['data'];
      if (id is! String || id.trim().isEmpty) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$collection[$i].id',
          message: 'Missing or invalid string id.',
        ));
        continue;
      }
      if (data is! Map<String, dynamic>) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$collection/$id.data',
          message: 'Missing or invalid data object.',
        ));
        continue;
      }
      out.add(SeedRecord(
        collection: collection,
        id: id,
        data: Map<String, dynamic>.from(data),
        desiredStatus: item['desiredStatus'] as String?,
        isUserSubcollection: isUserSub,
      ));
    }
    return out;
  }

  static Map<String, SeedRecord> _indexById(
    List<SeedRecord> records,
    String collection,
    List<ValidationIssue> issues,
  ) {
    final map = <String, SeedRecord>{};
    for (final r in records) {
      if (map.containsKey(r.id)) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$collection/${r.id}',
          message: 'Duplicate document ID.',
        ));
      } else {
        map[r.id] = r;
      }
    }
    return map;
  }

  static void _requireNonEmptyString(
    dynamic v,
    String path,
    List<ValidationIssue> issues,
  ) {
    if (v is! String || v.trim().isEmpty) {
      issues.add(ValidationIssue(
        severity: 'error',
        path: path,
        message: 'Must be a non-empty String.',
      ));
    }
  }

  static void _validateComponents(
    dynamic raw,
    String path,
    List<ValidationIssue> issues, {
    String? expectedUnit,
  }) {
    if (raw is! List || raw.isEmpty) {
      issues.add(ValidationIssue(
        severity: 'error',
        path: path,
        message: 'components must be a non-empty list.',
      ));
      return;
    }
    final seenUnits = <String>{};
    for (var i = 0; i < raw.length; i++) {
      final c = raw[i];
      if (c is! Map) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$path[$i]',
          message: 'Component must be a map.',
        ));
        continue;
      }
      _requireNonEmptyString(c['name'], '$path[$i].name', issues);
      if (c['amount'] is! num || (c['amount'] as num) <= 0) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$path[$i].amount',
          message: 'Component amount must be a positive number.',
        ));
      }
      final unit = '${c['unit'] ?? ''}';
      if (!kValidUnits.contains(unit)) {
        issues.add(ValidationIssue(
          severity: 'error',
          path: '$path[$i].unit',
          message: 'Invalid component unit: $unit',
        ));
      } else {
        seenUnits.add(unit);
        if (expectedUnit != null && unit != expectedUnit) {
          issues.add(ValidationIssue(
            severity: 'error',
            path: '$path[$i].unit',
            message: 'Component unit "$unit" != expected "$expectedUnit".',
          ));
        }
      }
    }
    if (seenUnits.length > 1) {
      issues.add(ValidationIssue(
        severity: 'error',
        path: path,
        message: 'Mixed component units are prohibited: ${seenUnits.join(", ")}',
      ));
    }
  }
}

/// Firestore REST v1 Value encoder/decoder.
class FirestoreCodec {
  static Map<String, dynamic> encodeFields(Map<String, dynamic> data) {
    final fields = <String, dynamic>{};
    for (final entry in data.entries) {
      fields[entry.key] = encodeValue(
        entry.value,
        isTimestampField: kTimestampFields.contains(entry.key),
      );
    }
    return fields;
  }

  static Map<String, dynamic> encodeValue(
    dynamic value, {
    bool isTimestampField = false,
  }) {
    if (value == null) return {'nullValue': null};
    if (value is DateTime) {
      return {'timestampValue': value.toUtc().toIso8601String()};
    }
    if (isTimestampField && value is String) {
      final dt = DateTime.parse(value).toUtc();
      return {'timestampValue': dt.toIso8601String()};
    }
    if (value is bool) return {'booleanValue': value};
    if (value is int) return {'integerValue': value.toString()};
    if (value is double) return {'doubleValue': value};
    if (value is String) return {'stringValue': value};
    if (value is List) {
      return {
        'arrayValue': {
          'values': [for (final item in value) encodeValue(item)],
        },
      };
    }
    if (value is Map) {
      return {
        'mapValue': {
          'fields': {
            for (final e in value.entries)
              e.key.toString(): encodeValue(
                e.value,
                isTimestampField: kTimestampFields.contains(e.key.toString()),
              ),
          },
        },
      };
    }
    throw ArgumentError('Unsupported Firestore value type: ${value.runtimeType}');
  }

  static Map<String, dynamic> decodeFields(Map<String, dynamic> fields) {
    return {
      for (final e in fields.entries) e.key: decodeValue(e.value),
    };
  }

  static dynamic decodeValue(dynamic raw) {
    if (raw is! Map) return null;
    if (raw.containsKey('nullValue')) return null;
    if (raw.containsKey('booleanValue')) return raw['booleanValue'] as bool;
    if (raw.containsKey('integerValue')) {
      return int.parse(raw['integerValue'].toString());
    }
    if (raw.containsKey('doubleValue')) {
      return (raw['doubleValue'] as num).toDouble();
    }
    if (raw.containsKey('stringValue')) return raw['stringValue'] as String;
    if (raw.containsKey('timestampValue')) {
      return DateTime.parse(raw['timestampValue'] as String).toUtc();
    }
    if (raw.containsKey('arrayValue')) {
      final arr = raw['arrayValue'] as Map;
      final vals = arr['values'] as List? ?? const [];
      return [for (final v in vals) decodeValue(v)];
    }
    if (raw.containsKey('mapValue')) {
      final m = raw['mapValue'] as Map;
      final f = m['fields'] as Map? ?? const {};
      return decodeFields(Map<String, dynamic>.from(f));
    }
    return null;
  }
}

/// Normalizes manifest data so timestamp strings become UTC DateTime objects
/// and `${TEST_USER_UID}` placeholders are resolved.
Map<String, dynamic> prepareDocumentData(
  Map<String, dynamic> raw, {
  String? testUserUid,
}) {
  final out = <String, dynamic>{};
  for (final entry in raw.entries) {
    final k = entry.key;
    final v = entry.value;
    if (kTimestampFields.contains(k) && v is String) {
      out[k] = DateTime.parse(v).toUtc();
    } else if (v is String &&
        v == kTestUserUidPlaceholder &&
        testUserUid != null &&
        testUserUid.isNotEmpty) {
      out[k] = testUserUid;
    } else if (v is List) {
      out[k] = [
        for (final item in v)
          item is Map<String, dynamic>
              ? prepareDocumentData(item, testUserUid: testUserUid)
              : item,
      ];
    } else if (v is Map<String, dynamic>) {
      out[k] = prepareDocumentData(v, testUserUid: testUserUid);
    } else {
      out[k] = v;
    }
  }
  return out;
}

/// Deep equality check for Firestore documents (tolerant of int/double parity
/// and DateTime UTC millisecond equivalence).
bool firestoreDataMatches(
  Map<String, dynamic> existing,
  Map<String, dynamic> expected, {
  Set<String> ignoreKeys = const {},
}) {
  final existingKeys = existing.keys.where((k) => !ignoreKeys.contains(k)).toSet();
  final expectedKeys = expected.keys.where((k) => !ignoreKeys.contains(k)).toSet();
  if (existingKeys.length != expectedKeys.length ||
      !existingKeys.containsAll(expectedKeys)) {
    return false;
  }
  for (final k in expectedKeys) {
    if (!_valuesEqual(existing[k], expected[k])) return false;
  }
  return true;
}

bool _valuesEqual(dynamic a, dynamic b) {
  if (a == null && b == null) return true;
  if (a == null || b == null) return false;
  if (a is DateTime && b is DateTime) {
    return a.toUtc().millisecondsSinceEpoch == b.toUtc().millisecondsSinceEpoch;
  }
  if (a is num && b is num) {
    return (a.toDouble() - b.toDouble()).abs() < 1e-9;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_valuesEqual(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final k in a.keys) {
      if (!b.containsKey(k)) return false;
      if (!_valuesEqual(a[k], b[k])) return false;
    }
    return true;
  }
  return a == b;
}

class FirestoreDocumentSnapshot {
  const FirestoreDocumentSnapshot({
    required this.data,
    this.updateTime,
  });

  final Map<String, dynamic> data;
  final String? updateTime;
}

class FormulaPublishResult {
  const FormulaPublishResult({
    required this.formulaId,
    required this.verifiedBy,
    required this.verifiedAt,
    required this.publishedAt,
    required this.previousUpdateTime,
    required this.newUpdateTime,
  });

  final String formulaId;
  final String verifiedBy;
  final DateTime verifiedAt;
  final DateTime publishedAt;
  final String previousUpdateTime;
  final String? newUpdateTime;
}

/// Abstract Firestore backend so seeder runs identically against both
/// in-memory test fakes and the live Firestore REST API.
abstract class FirestoreStore {
  Future<Map<String, dynamic>?> getDoc(String path, {bool useUserAuth = false});

  /// Reads a document along with its Firestore server `updateTime` metadata.
  Future<FirestoreDocumentSnapshot?> getDocWithMetadata(
    String path, {
    bool useUserAuth = false,
  });

  /// Lists all documents in a collection (authorized query fallback if individual
  /// GET on nonexistent docs is restricted by security rules).
  /// Never swallows PERMISSION_DENIED.
  Future<Map<String, Map<String, dynamic>>> listCollectionDocs(
    String collectionPath, {
    bool useUserAuth = false,
  });

  /// Atomic create-only write (`currentDocument.exists = false`).
  Future<void> createDoc(
    String path,
    Map<String, dynamic> data, {
    bool useUserAuth = false,
  });

  /// Authorized formula verification step (matches AdministrationService.verifyFormula).
  Future<void> verifyFormula(String formulaId, String adminUid);

  /// Authorized single-document atomic formula publication using conditional
  /// `currentDocument.updateTime` compare-and-swap (matches AdministrationService.publishFormula).
  Future<FormulaPublishResult> publishFormula(
    String formulaId, {
    Map<String, dynamic>? expectedManifestData,
  });

  /// Authorized moderation transition (used if direct create of moderated
  /// submissions is restricted by security rules).
  Future<void> respondToRequest(
    String requestId, {
    required String status,
    required String response,
    String publishedFormulaId = '',
  });

  Future<void> respondToSubmission(
    String collection,
    String id, {
    required String status,
    required String response,
  });
}

class AlreadyExistsException implements Exception {
  AlreadyExistsException(this.path);
  final String path;
  @override
  String toString() => 'Document already exists: $path';
}

class PermissionDeniedException implements Exception {
  PermissionDeniedException(this.message);
  final String message;
  @override
  String toString() => 'PermissionDeniedException: $message';
}

class ConcurrentModificationException implements Exception {
  ConcurrentModificationException(this.message);
  final String message;
  @override
  String toString() => 'ConcurrentModificationException: $message';
}

/// Live Firestore REST API v1 client (supports both live Firestore and local emulator).
class HttpFirestoreStore implements FirestoreStore {
  HttpFirestoreStore({
    required this.projectId,
    this.adminBearerToken,
    this.userBearerToken,
    this.emulatorHost,
  }) : _client = HttpClient();

  final String projectId;
  final String? adminBearerToken;
  final String? userBearerToken;
  final String? emulatorHost;
  final HttpClient _client;

  String get _baseRoot {
    if (emulatorHost != null && emulatorHost!.isNotEmpty) {
      final clean = emulatorHost!.replaceFirst(RegExp(r'^https?://'), '');
      return 'http://$clean/v1/projects/$projectId/databases/(default)/documents';
    }
    return 'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents';
  }

  String _docResourceName(String path) =>
      'projects/$projectId/databases/(default)/documents/$path';

  String? _tokenFor(bool useUserAuth) {
    if (useUserAuth && userBearerToken != null && userBearerToken!.isNotEmpty) {
      return userBearerToken;
    }
    return adminBearerToken;
  }

  void close() => _client.close();

  Future<({int statusCode, Map<String, dynamic> body})> _request(
    String method,
    Uri uri, {
    Map<String, dynamic>? jsonBody,
    bool useUserAuth = false,
  }) async {
    final req = await _client.openUrl(method, uri);
    req.headers.set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8');
    final token = _tokenFor(useUserAuth);
    if (token != null && token.isNotEmpty) {
      req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    } else if (emulatorHost != null && emulatorHost!.isNotEmpty) {
      req.headers.set(HttpHeaders.authorizationHeader, 'Bearer owner');
    }
    if (jsonBody != null) {
      req.add(utf8.encode(jsonEncode(jsonBody)));
    }
    final res = await req.close();
    final text = await utf8.decoder.bind(res).join();
    Map<String, dynamic> decoded = const {};
    if (text.trim().isNotEmpty) {
      final parsed = jsonDecode(text);
      if (parsed is Map<String, dynamic>) {
        decoded = parsed;
      }
    }
    return (statusCode: res.statusCode, body: decoded);
  }

  void _throwIfError(
    int statusCode,
    Map<String, dynamic> body,
    String context,
  ) {
    if (statusCode >= 200 && statusCode < 300) return;
    final err = body['error'];
    final statusStr = err is Map ? '${err['status'] ?? ''}' : '';
    final msg = err is Map ? '$statusStr: ${err['message']}' : '$body';
    if (statusCode == 409 || statusStr == 'ALREADY_EXISTS') {
      throw AlreadyExistsException(context);
    }
    if (statusCode == 403 || statusStr == 'PERMISSION_DENIED') {
      throw PermissionDeniedException('$context -> $msg');
    }
    if (statusCode == 412 ||
        statusStr == 'FAILED_PRECONDITION' ||
        statusStr == 'ABORTED') {
      throw ConcurrentModificationException('$context -> $msg');
    }
    throw HttpException('Firestore HTTP $statusCode ($context): $msg');
  }

  @override
  Future<FirestoreDocumentSnapshot?> getDocWithMetadata(
    String path, {
    bool useUserAuth = false,
  }) async {
    final uri = Uri.parse('$_baseRoot/$path');
    final res = await _request('GET', uri, useUserAuth: useUserAuth);
    if (res.statusCode == 404) return null;
    _throwIfError(res.statusCode, res.body, 'GET $path');
    final fields = res.body['fields'];
    final decoded = fields is Map
        ? FirestoreCodec.decodeFields(Map<String, dynamic>.from(fields))
        : <String, dynamic>{};
    return FirestoreDocumentSnapshot(
      data: decoded,
      updateTime: res.body['updateTime'] as String?,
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
    final out = <String, Map<String, dynamic>>{};
    String? pageToken;
    do {
      final params = <String, String>{
        'pageSize': '1000',
        if (pageToken != null && pageToken.isNotEmpty) 'pageToken': pageToken,
      };
      final uri = Uri.parse('$_baseRoot/$collectionPath').replace(
        queryParameters: params,
      );
      final res = await _request('GET', uri, useUserAuth: useUserAuth);
      _throwIfError(res.statusCode, res.body, 'LIST $collectionPath');
      final docs = res.body['documents'];
      if (docs is List) {
        for (final item in docs) {
          if (item is! Map) continue;
          final name = item['name'] as String? ?? '';
          if (name.isEmpty) continue;
          final id = name.split('/').last;
          final fields = item['fields'];
          out[id] = fields is Map
              ? FirestoreCodec.decodeFields(Map<String, dynamic>.from(fields))
              : <String, dynamic>{};
        }
      }
      pageToken = res.body['nextPageToken'] as String?;
    } while (pageToken != null && pageToken.isNotEmpty);
    return out;
  }

  @override
  Future<void> createDoc(
    String path,
    Map<String, dynamic> data, {
    bool useUserAuth = false,
  }) async {
    final uri = Uri.parse('$_baseRoot:commit');
    final payload = {
      'writes': [
        {
          'update': {
            'name': _docResourceName(path),
            'fields': FirestoreCodec.encodeFields(data),
          },
          'currentDocument': {'exists': false},
        },
      ],
    };
    final res = await _request(
      'POST',
      uri,
      jsonBody: payload,
      useUserAuth: useUserAuth,
    );
    _throwIfError(res.statusCode, res.body, 'CREATE $path');
  }

  @override
  Future<void> verifyFormula(String formulaId, String adminUid) async {
    final path = 'formulas/$formulaId';
    final uri = Uri.parse('$_baseRoot:commit');
    final payload = {
      'writes': [
        {
          'update': {
            'name': _docResourceName(path),
            'fields': FirestoreCodec.encodeFields({
              'status': 'verified',
              'verifiedBy': adminUid,
            }),
          },
          'updateMask': {
            'fieldPaths': ['status', 'verifiedBy'],
          },
          'updateTransforms': [
            {'fieldPath': 'verifiedAt', 'setToServerValue': 'REQUEST_TIME'},
            {'fieldPath': 'updatedAt', 'setToServerValue': 'REQUEST_TIME'},
          ],
          'currentDocument': {'exists': true},
        },
      ],
    };
    final res = await _request('POST', uri, jsonBody: payload);
    _throwIfError(res.statusCode, res.body, 'VERIFY $path');
  }

  @override
  Future<FormulaPublishResult> publishFormula(
    String formulaId, {
    Map<String, dynamic>? expectedManifestData,
  }) async {
    final path = 'formulas/$formulaId';

    // 1. Read the existing formula using the administrator token and capture
    //    its exact Firestore server `updateTime` for atomic CAS precondition.
    final before = await getDocWithMetadata(path, useUserAuth: false);
    if (before == null) {
      throw StateError('Formula $formulaId does not exist.');
    }
    final updateTime = before.updateTime;
    if (updateTime == null || updateTime.isEmpty) {
      throw StateError(
        'Cannot perform conditional publish for $path: missing Firestore updateTime.',
      );
    }

    // 2. Confirm immutable formula fields match the seed manifest (when supplied).
    if (expectedManifestData != null &&
        !firestoreDataMatches(
          before.data,
          expectedManifestData,
          ignoreKeys: kFormulaWorkflowFields,
        )) {
      throw StateError(
        'Formula $formulaId content differs from manifest; refusing to publish.',
      );
    }

    // 3. Confirm formula status is strictly 'verified' and verification
    //    metadata is intact (matches AdministrationService.publishFormula).
    if (before.data['status'] != 'verified') {
      throw StateError(
        'Only a verified formula can be published (found "${before.data['status']}").',
      );
    }
    final verifiedBy = '${before.data['verifiedBy'] ?? ''}'.trim();
    final verifiedAt = before.data['verifiedAt'];
    if (verifiedBy.isEmpty || verifiedAt is! DateTime) {
      throw StateError(
        'Formula $formulaId is missing required verification metadata (verifiedBy/verifiedAt).',
      );
    }
    if (before.data['isDemo'] != true) {
      throw StateError(
        'Refusing to publish non-demo formula $formulaId via demo seeder.',
      );
    }

    // 4. Perform a conditional single-document atomic update via :commit
    //    guarded by `currentDocument.updateTime`. Any concurrent modification
    //    between step 1 and step 4 fails atomically with FAILED_PRECONDITION.
    //    Only `status`, `publishedAt`, and `updatedAt` are modified, preserving
    //    existing `verifiedBy`, `verifiedAt`, and all formula fields.
    final commitRes = await _request(
      'POST',
      Uri.parse('$_baseRoot:commit'),
      jsonBody: {
        'writes': [
          {
            'update': {
              'name': _docResourceName(path),
              'fields': FirestoreCodec.encodeFields({'status': 'published'}),
            },
            'updateMask': {
              'fieldPaths': ['status'],
            },
            'updateTransforms': [
              {'fieldPath': 'publishedAt', 'setToServerValue': 'REQUEST_TIME'},
              {'fieldPath': 'updatedAt', 'setToServerValue': 'REQUEST_TIME'},
            ],
            'currentDocument': {
              'updateTime': updateTime,
            },
          },
        ],
      },
    );
    _throwIfError(commitRes.statusCode, commitRes.body, 'PUBLISH $path');

    // 5. Read the formula again and confirm its published status & preserved metadata.
    final after = await getDocWithMetadata(path, useUserAuth: false);
    if (after == null || after.data['status'] != 'published') {
      throw StateError(
        'Post-publish verification failed for $path: status="${after?.data['status']}".',
      );
    }
    final publishedAt = after.data['publishedAt'];
    if (publishedAt is! DateTime) {
      throw StateError(
        'Post-publish verification failed for $path: missing publishedAt timestamp.',
      );
    }
    final afterVerifiedBy = '${after.data['verifiedBy'] ?? ''}'.trim();
    final afterVerifiedAt = after.data['verifiedAt'];
    if (afterVerifiedBy != verifiedBy ||
        afterVerifiedAt is! DateTime ||
        afterVerifiedAt.toUtc().millisecondsSinceEpoch !=
            verifiedAt.toUtc().millisecondsSinceEpoch) {
      throw StateError(
        'Post-publish verification failed for $path: verifiedBy/verifiedAt metadata was altered.',
      );
    }

    return FormulaPublishResult(
      formulaId: formulaId,
      verifiedBy: afterVerifiedBy,
      verifiedAt: afterVerifiedAt,
      publishedAt: publishedAt,
      previousUpdateTime: updateTime,
      newUpdateTime: after.updateTime,
    );
  }

  @override
  Future<void> respondToRequest(
    String requestId, {
    required String status,
    required String response,
    String publishedFormulaId = '',
  }) async {
    if (status == 'Completed') {
      if (publishedFormulaId.isEmpty) {
        throw StateError('Completing a request requires a published formula ID.');
      }
      final f = await getDoc('formulas/$publishedFormulaId');
      if (f == null || f['status'] != 'published') {
        throw StateError('Formula $publishedFormulaId does not exist or is not published.');
      }
    }
    final path = 'formula_requests/$requestId';
    final updateFields = <String, dynamic>{
      'status': status,
      'adminResponse': response,
      if (status == 'Completed') 'publishedFormulaId': publishedFormulaId,
    };
    final res = await _request(
      'POST',
      Uri.parse('$_baseRoot:commit'),
      jsonBody: {
        'writes': [
          {
            'update': {
              'name': _docResourceName(path),
              'fields': FirestoreCodec.encodeFields(updateFields),
            },
            'updateMask': {'fieldPaths': updateFields.keys.toList()},
            'updateTransforms': [
              {'fieldPath': 'respondedAt', 'setToServerValue': 'REQUEST_TIME'},
            ],
            'currentDocument': {'exists': true},
          },
        ],
      },
    );
    _throwIfError(res.statusCode, res.body, 'RESPOND $path');
  }

  @override
  Future<void> respondToSubmission(
    String collection,
    String id, {
    required String status,
    required String response,
  }) async {
    if (collection != 'formula_feedback' && collection != 'formula_reports') {
      throw ArgumentError('Unknown submission collection: $collection');
    }
    final path = '$collection/$id';
    final updateFields = <String, dynamic>{
      'status': status,
      'adminResponse': response,
    };
    final res = await _request(
      'POST',
      Uri.parse('$_baseRoot:commit'),
      jsonBody: {
        'writes': [
          {
            'update': {
              'name': _docResourceName(path),
              'fields': FirestoreCodec.encodeFields(updateFields),
            },
            'updateMask': {'fieldPaths': updateFields.keys.toList()},
            'updateTransforms': [
              {'fieldPath': 'respondedAt', 'setToServerValue': 'REQUEST_TIME'},
            ],
            'currentDocument': {'exists': true},
          },
        ],
      },
    );
    _throwIfError(res.statusCode, res.body, 'RESPOND $path');
  }
}

/// Signs in via Firebase Auth REST API (Email/Password) to obtain a real ID token & UID.
Future<({String uid, String idToken, String email})> signInWithFirebasePassword({
  required String apiKey,
  required String email,
  required String password,
}) async {
  final client = HttpClient();
  try {
    final uri = Uri.parse(
      'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$apiKey',
    );
    final req = await client.postUrl(uri);
    req.headers.set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8');
    req.add(utf8.encode(jsonEncode({
      'email': email,
      'password': password,
      'returnSecureToken': true,
    })));
    final res = await req.close();
    final body = jsonDecode(await utf8.decoder.bind(res).join()) as Map<String, dynamic>;
    if (res.statusCode != 200) {
      throw HttpException('Firebase Auth sign-in failed for $email: ${body['error']}');
    }
    return (
      uid: body['localId'] as String,
      idToken: body['idToken'] as String,
      email: body['email'] as String,
    );
  } finally {
    client.close();
  }
}

enum SeedOutcomeKind {
  created,
  transitioned,
  partial,
  skipped,
  conflict,
  blocked,
  failed,
}

class SeedRecordOutcome {
  const SeedRecordOutcome({
    required this.collection,
    required this.id,
    required this.kind,
    this.detail = '',
    this.isPermissionError = false,
    this.isConcurrentModification = false,
  });

  final String collection;
  final String id;
  final SeedOutcomeKind kind;
  final String detail;
  final bool isPermissionError;
  final bool isConcurrentModification;
}

class SeedRunReport {
  SeedRunReport({required this.dryRun});

  final bool dryRun;
  final List<SeedRecordOutcome> outcomes = [];

  int documentsCreated = 0;
  int documentsAlreadyExisting = 0;
  int formulasVerified = 0;
  int formulasPublished = 0;
  int submissionsModerated = 0;

  int countKind(SeedOutcomeKind k) => outcomes.where((o) => o.kind == k).length;

  Map<String, Map<String, int>> breakdownByCollection() {
    final map = <String, Map<String, int>>{};
    for (final o in outcomes) {
      final bucket = map.putIfAbsent(o.collection, () => {});
      bucket[o.kind.name] = (bucket[o.kind.name] ?? 0) + 1;
    }
    return map;
  }

  List<SeedRecordOutcome> get partials =>
      outcomes.where((o) => o.kind == SeedOutcomeKind.partial).toList();
  List<SeedRecordOutcome> get conflicts =>
      outcomes.where((o) => o.kind == SeedOutcomeKind.conflict).toList();
  List<SeedRecordOutcome> get failures =>
      outcomes.where((o) => o.kind == SeedOutcomeKind.failed).toList();
  List<SeedRecordOutcome> get blocked =>
      outcomes.where((o) => o.kind == SeedOutcomeKind.blocked).toList();
  List<SeedRecordOutcome> get permissionErrors =>
      outcomes.where((o) => o.isPermissionError).toList();
  List<SeedRecordOutcome> get concurrentModificationErrors =>
      outcomes.where((o) => o.isConcurrentModification).toList();
}

/// Executes non-destructive, create-only seeding in strict dependency order,
/// preserving the authorized draft -> verified -> published formula workflow
/// and authorized user submission -> admin moderation workflows.
class DemoDataSeeder {
  DemoDataSeeder({
    required this.store,
    required this.adminUid,
    this.testUserUid,
    this.dryRun = true,
    this.workflowModeration = true,
  });

  final FirestoreStore store;
  final String adminUid;
  final String? testUserUid;
  final bool dryRun;
  final bool workflowModeration;

  Future<SeedRunReport> run(ManifestValidationResult manifest) async {
    if (!manifest.isValid) {
      throw StateError(
        'Cannot run seeder on an invalid manifest (${manifest.errors.length} validation errors).',
      );
    }

    final report = SeedRunReport(dryRun: dryRun);
    final availableDocs = <String, Set<String>>{};
    final formulaStatuses = <String, String>{};
    // Cache populated ONLY when Admin GET hits PERMISSION_DENIED on a
    // top-level submission collection and authorized Admin LIST succeeds.
    final adminCollectionCache = <String, Map<String, Map<String, dynamic>>>{};

    bool hasAvailable(String collection, String id) =>
        availableDocs[collection]?.contains(id) ?? false;

    void markAvailable(String collection, String id) {
      availableDocs.putIfAbsent(collection, () => <String>{}).add(id);
    }

    Future<Map<String, dynamic>?> getSubmissionDocAsAdmin(
      String collection,
      String id,
    ) async {
      final cached = adminCollectionCache[collection];
      if (cached != null) return cached[id];
      try {
        return await store.getDoc('$collection/$id', useUserAuth: false);
      } on PermissionDeniedException {
        // Never treat PERMISSION_DENIED as "not found". Attempt an authorized
        // Admin collection query (mirroring AdministrationService streams).
        // If Admin LIST is also denied, propagate the PermissionDeniedException.
        final listed = await store.listCollectionDocs(
          collection,
          useUserAuth: false,
        );
        adminCollectionCache[collection] = listed;
        return listed[id];
      }
    }

    Future<void> seedPlainRecord(
      SeedRecord r, {
      required String docPath,
      required List<String> Function(Map<String, dynamic> data) missingDeps,
      bool readUseUserAuth = false,
      bool writeUseUserAuth = false,
    }) async {
      final prepared = prepareDocumentData(r.data, testUserUid: testUserUid);
      final missing = missingDeps(prepared);
      if (missing.isNotEmpty) {
        report.outcomes.add(SeedRecordOutcome(
          collection: r.collection,
          id: r.id,
          kind: SeedOutcomeKind.blocked,
          detail: 'Missing dependencies: ${missing.join(", ")}',
        ));
        return;
      }

      try {
        final existing = await store.getDoc(
          docPath,
          useUserAuth: readUseUserAuth,
        );
        if (existing != null) {
          report.documentsAlreadyExisting++;
          if (firestoreDataMatches(existing, prepared)) {
            markAvailable(r.collection, r.id);
            report.outcomes.add(SeedRecordOutcome(
              collection: r.collection,
              id: r.id,
              kind: SeedOutcomeKind.skipped,
              detail: 'Exact match already exists.',
            ));
          } else {
            report.outcomes.add(SeedRecordOutcome(
              collection: r.collection,
              id: r.id,
              kind: SeedOutcomeKind.conflict,
              detail: 'Existing document at $docPath differs from manifest; left untouched.',
            ));
          }
          return;
        }

        if (dryRun) {
          markAvailable(r.collection, r.id);
          report.outcomes.add(SeedRecordOutcome(
            collection: r.collection,
            id: r.id,
            kind: SeedOutcomeKind.created,
            detail: '[DRY-RUN] Would create $docPath (${writeUseUserAuth ? "user" : "admin"} auth)',
          ));
          return;
        }

        await store.createDoc(docPath, prepared, useUserAuth: writeUseUserAuth);
        report.documentsCreated++;
        markAvailable(r.collection, r.id);
        report.outcomes.add(SeedRecordOutcome(
          collection: r.collection,
          id: r.id,
          kind: SeedOutcomeKind.created,
          detail: 'Created $docPath',
        ));
      } catch (e) {
        report.outcomes.add(SeedRecordOutcome(
          collection: r.collection,
          id: r.id,
          kind: SeedOutcomeKind.failed,
          detail: '$e',
          isPermissionError: e is PermissionDeniedException,
          isConcurrentModification: e is ConcurrentModificationException,
        ));
      }
    }

    Future<void> seedSubmissionRecord(
      SeedRecord r, {
      required List<String> Function(Map<String, dynamic> data) missingDeps,
    }) async {
      final prepared = prepareDocumentData(r.data, testUserUid: testUserUid);
      final missing = missingDeps(prepared);
      if (missing.isNotEmpty) {
        report.outcomes.add(SeedRecordOutcome(
          collection: r.collection,
          id: r.id,
          kind: SeedOutcomeKind.blocked,
          detail: 'Missing dependencies: ${missing.join(", ")}',
        ));
        return;
      }

      final isRequest = r.collection == 'formula_requests';
      final initialStatus = isRequest ? 'Pending' : 'Open';
      final targetStatus = '${prepared['status']}';
      final targetResponse = '${prepared['adminResponse'] ?? ''}';
      final targetPubId = isRequest ? '${prepared['publishedFormulaId'] ?? ''}' : '';
      final docPath = '${r.collection}/${r.id}';

      var createdInitial = false;
      try {
        // Authorized existence check uses Admin auth (with Admin LIST fallback),
        // never regular-user GET on nonexistent docs and never ignoring errors.
        final existing = await getSubmissionDocAsAdmin(r.collection, r.id);
        if (existing != null) {
          report.documentsAlreadyExisting++;
          final coreMatches = _submissionCoreMatches(
            r.collection,
            existing,
            prepared,
          );
          if (!coreMatches) {
            report.outcomes.add(SeedRecordOutcome(
              collection: r.collection,
              id: r.id,
              kind: SeedOutcomeKind.conflict,
              detail: 'Existing document at $docPath differs in core submission fields; left untouched.',
            ));
            return;
          }

          final existingStatus = '${existing['status'] ?? ''}';
          final existingResponse = '${existing['adminResponse'] ?? ''}';
          final existingPubId =
              isRequest ? '${existing['publishedFormulaId'] ?? ''}' : '';

          if (existingStatus == targetStatus &&
              existingResponse == targetResponse &&
              existingPubId == targetPubId) {
            markAvailable(r.collection, r.id);
            report.outcomes.add(SeedRecordOutcome(
              collection: r.collection,
              id: r.id,
              kind: SeedOutcomeKind.skipped,
              detail: 'Exact match already exists with status "$existingStatus".',
            ));
            return;
          }

          // Resume unfinished admin moderation ONLY if the existing record is
          // still in its clean initial state (Pending/Open with no admin response).
          final canResumeModeration = existingStatus == initialStatus &&
              existingResponse.isEmpty &&
              existingPubId.isEmpty &&
              targetStatus != initialStatus;

          if (!canResumeModeration) {
            report.outcomes.add(SeedRecordOutcome(
              collection: r.collection,
              id: r.id,
              kind: SeedOutcomeKind.conflict,
              detail:
                  'Existing moderation state (status="$existingStatus") conflicts with target "$targetStatus"; left untouched.',
            ));
            return;
          }

          if (dryRun) {
            markAvailable(r.collection, r.id);
            report.outcomes.add(SeedRecordOutcome(
              collection: r.collection,
              id: r.id,
              kind: SeedOutcomeKind.transitioned,
              detail:
                  '[DRY-RUN] Would moderate $docPath ($initialStatus -> $targetStatus) via admin auth',
            ));
            return;
          }

          await _applyAdminModeration(
            r.collection,
            r.id,
            status: targetStatus,
            response: targetResponse,
            publishedFormulaId: targetPubId,
          );
          report.submissionsModerated++;
          markAvailable(r.collection, r.id);
          report.outcomes.add(SeedRecordOutcome(
            collection: r.collection,
            id: r.id,
            kind: SeedOutcomeKind.transitioned,
            detail: 'Resumed admin moderation $initialStatus -> $targetStatus',
          ));
          return;
        }

        if (dryRun) {
          markAvailable(r.collection, r.id);
          final detail = workflowModeration && targetStatus != initialStatus
              ? '[DRY-RUN] Would create initial ($initialStatus) via user auth and moderate to "$targetStatus" via admin auth'
              : '[DRY-RUN] Would create $docPath via user auth';
          report.outcomes.add(SeedRecordOutcome(
            collection: r.collection,
            id: r.id,
            kind: SeedOutcomeKind.created,
            detail: detail,
          ));
          return;
        }

        if (workflowModeration) {
          final initial = _initialSubmissionPayload(r.collection, prepared);
          await store.createDoc(docPath, initial, useUserAuth: true);
          createdInitial = true;
          report.documentsCreated++;
          if (targetStatus != initialStatus) {
            await _applyAdminModeration(
              r.collection,
              r.id,
              status: targetStatus,
              response: targetResponse,
              publishedFormulaId: targetPubId,
            );
            report.submissionsModerated++;
          }
        } else {
          try {
            await store.createDoc(docPath, prepared, useUserAuth: true);
            createdInitial = true;
            report.documentsCreated++;
          } on PermissionDeniedException {
            final initial = _initialSubmissionPayload(r.collection, prepared);
            await store.createDoc(docPath, initial, useUserAuth: true);
            createdInitial = true;
            report.documentsCreated++;
            if (targetStatus != initialStatus) {
              await _applyAdminModeration(
                r.collection,
                r.id,
                status: targetStatus,
                response: targetResponse,
                publishedFormulaId: targetPubId,
              );
              report.submissionsModerated++;
            }
          }
        }
        markAvailable(r.collection, r.id);
        report.outcomes.add(SeedRecordOutcome(
          collection: r.collection,
          id: r.id,
          kind: SeedOutcomeKind.created,
          detail: targetStatus != initialStatus
              ? 'Created initial ($initialStatus) as test user -> moderated to "$targetStatus" as admin'
              : 'Created $docPath as test user',
        ));
      } catch (e) {
        report.outcomes.add(SeedRecordOutcome(
          collection: r.collection,
          id: r.id,
          kind: createdInitial ? SeedOutcomeKind.partial : SeedOutcomeKind.failed,
          detail: createdInitial
              ? 'Partially completed: created initial ($initialStatus) submission as test user, but admin moderation to "$targetStatus" failed: $e'
              : '$e',
          isPermissionError: e is PermissionDeniedException,
          isConcurrentModification: e is ConcurrentModificationException,
        ));
      }
    }

    // 1. vehicles
    for (final r in manifest.collections['vehicles']!) {
      await seedPlainRecord(
        r,
        docPath: 'vehicles/${r.id}',
        missingDeps: (_) => const [],
      );
    }

    // 2. factory_colors
    for (final r in manifest.collections['factory_colors']!) {
      await seedPlainRecord(
        r,
        docPath: 'factory_colors/${r.id}',
        missingDeps: (d) => [
          for (final vid in (d['vehicleIds'] as List).cast<String>())
            if (!hasAvailable('vehicles', vid)) 'vehicles/$vid',
        ],
      );
    }

    // 3. color_variants
    for (final r in manifest.collections['color_variants']!) {
      await seedPlainRecord(
        r,
        docPath: 'color_variants/${r.id}',
        missingDeps: (d) => [
          if (!hasAvailable('factory_colors', d['colorId'] as String))
            'factory_colors/${d['colorId']}',
        ],
      );
    }

    // 4. paint_brands
    for (final r in manifest.collections['paint_brands']!) {
      await seedPlainRecord(
        r,
        docPath: 'paint_brands/${r.id}',
        missingDeps: (_) => const [],
      );
    }

    // 5. product_lines
    for (final r in manifest.collections['product_lines']!) {
      await seedPlainRecord(
        r,
        docPath: 'product_lines/${r.id}',
        missingDeps: (d) => [
          if (!hasAvailable('paint_brands', d['brandId'] as String))
            'paint_brands/${d['brandId']}',
        ],
      );
    }

    // 6 & 7. formulas (create as draft -> authorized verify -> authorized publish)
    for (final r in manifest.collections['formulas']!) {
      final prepared = prepareDocumentData(r.data);
      final desired = r.desiredStatus ?? 'draft';
      final missing = <String>[
        if (!hasAvailable('factory_colors', prepared['colorId'] as String))
          'factory_colors/${prepared['colorId']}',
        if ((prepared['variantId'] as String).isNotEmpty &&
            !hasAvailable('color_variants', prepared['variantId'] as String))
          'color_variants/${prepared['variantId']}',
        if (!hasAvailable('paint_brands', prepared['brandId'] as String))
          'paint_brands/${prepared['brandId']}',
        if (!hasAvailable('product_lines', prepared['productLineId'] as String))
          'product_lines/${prepared['productLineId']}',
      ];

      if (missing.isNotEmpty) {
        report.outcomes.add(SeedRecordOutcome(
          collection: 'formulas',
          id: r.id,
          kind: SeedOutcomeKind.blocked,
          detail: 'Missing dependencies: ${missing.join(", ")}',
        ));
        continue;
      }

      var createdDraft = false;
      var verifiedNow = false;
      var currentStatus = '';
      try {
        final docPath = 'formulas/${r.id}';
        final existing = await store.getDoc(docPath);

        if (existing != null) {
          report.documentsAlreadyExisting++;
          final existingStatus = '${existing['status'] ?? ''}';
          currentStatus = existingStatus;
          final baseMatches = firestoreDataMatches(
            existing,
            prepared,
            ignoreKeys: kFormulaWorkflowFields,
          );
          if (!baseMatches) {
            report.outcomes.add(SeedRecordOutcome(
              collection: 'formulas',
              id: r.id,
              kind: SeedOutcomeKind.conflict,
              detail: 'Existing formula content differs; left untouched.',
            ));
            continue;
          }

          if (existingStatus == desired) {
            markAvailable('formulas', r.id);
            formulaStatuses[r.id] = existingStatus;
            report.outcomes.add(SeedRecordOutcome(
              collection: 'formulas',
              id: r.id,
              kind: SeedOutcomeKind.skipped,
              detail: 'Already exists with status "$existingStatus".',
            ));
            continue;
          }

          // Only resume strictly forward transitions (draft->verified->published).
          final canResume = (existingStatus == 'draft' &&
                  (desired == 'verified' || desired == 'published')) ||
              (existingStatus == 'verified' && desired == 'published');

          if (!canResume) {
            report.outcomes.add(SeedRecordOutcome(
              collection: 'formulas',
              id: r.id,
              kind: SeedOutcomeKind.conflict,
              detail:
                  'Existing status "$existingStatus" conflicts with desired "$desired"; never resetting.',
            ));
            continue;
          }

          if (dryRun) {
            markAvailable('formulas', r.id);
            formulaStatuses[r.id] = desired;
            report.outcomes.add(SeedRecordOutcome(
              collection: 'formulas',
              id: r.id,
              kind: SeedOutcomeKind.transitioned,
              detail: '[DRY-RUN] Would transition existing formula $existingStatus -> $desired (preserving verified metadata)',
            ));
            continue;
          }

          if (existingStatus == 'draft') {
            await store.verifyFormula(r.id, adminUid);
            verifiedNow = true;
            currentStatus = 'verified';
            report.formulasVerified++;
          }
          if (desired == 'published') {
            await store.publishFormula(r.id, expectedManifestData: prepared);
            currentStatus = 'published';
            report.formulasPublished++;
          }
          markAvailable('formulas', r.id);
          formulaStatuses[r.id] = desired;
          report.outcomes.add(SeedRecordOutcome(
            collection: 'formulas',
            id: r.id,
            kind: SeedOutcomeKind.transitioned,
            detail: 'Resumed workflow transition $existingStatus -> $desired',
          ));
          continue;
        }

        // Document does not exist yet: create as draft first, then transition.
        if (dryRun) {
          markAvailable('formulas', r.id);
          formulaStatuses[r.id] = desired;
          report.outcomes.add(SeedRecordOutcome(
            collection: 'formulas',
            id: r.id,
            kind: SeedOutcomeKind.created,
            detail: '[DRY-RUN] Would create draft and transition to "$desired"',
          ));
          continue;
        }

        await store.createDoc(docPath, prepared);
        createdDraft = true;
        currentStatus = 'draft';
        report.documentsCreated++;
        if (desired == 'verified' || desired == 'published') {
          await store.verifyFormula(r.id, adminUid);
          verifiedNow = true;
          currentStatus = 'verified';
          report.formulasVerified++;
        }
        if (desired == 'published') {
          await store.publishFormula(r.id, expectedManifestData: prepared);
          currentStatus = 'published';
          report.formulasPublished++;
        }
        markAvailable('formulas', r.id);
        formulaStatuses[r.id] = desired;
        report.outcomes.add(SeedRecordOutcome(
          collection: 'formulas',
          id: r.id,
          kind: SeedOutcomeKind.created,
          detail: 'Created as draft -> final status "$desired"',
        ));
      } catch (e) {
        // Track actual reached state so dependent operations STOP cleanly
        // whenever a required publication did not succeed.
        if (currentStatus.isNotEmpty) {
          formulaStatuses[r.id] = currentStatus;
        }
        final isPartial = createdDraft || verifiedNow;
        final stage = createdDraft && verifiedNow
            ? 'created draft and verified'
            : (createdDraft ? 'created draft' : 'verified existing draft');
        report.outcomes.add(SeedRecordOutcome(
          collection: 'formulas',
          id: r.id,
          kind: isPartial ? SeedOutcomeKind.partial : SeedOutcomeKind.failed,
          detail: isPartial
              ? 'Partially completed ($stage; current status "$currentStatus"), subsequent step to "$desired" failed: $e'
              : 'Transition to "$desired" failed (current status "${currentStatus.isEmpty ? "unknown" : currentStatus}"): $e',
          isPermissionError: e is PermissionDeniedException,
          isConcurrentModification: e is ConcurrentModificationException,
        ));
      }
    }

    // 8. code_guides
    for (final r in manifest.collections['code_guides']!) {
      await seedPlainRecord(
        r,
        docPath: 'code_guides/${r.id}',
        missingDeps: (_) => const [],
      );
    }

    final hasTestUser = testUserUid != null && testUserUid!.trim().isNotEmpty;

    // 9. User subcollections (path-owned by testUserUid: read & write as user)
    for (final subCol in kUserSubcollectionsOrder) {
      for (final r in manifest.userSubcollections[subCol]!) {
        if (!hasTestUser) {
          report.outcomes.add(SeedRecordOutcome(
            collection: subCol,
            id: r.id,
            kind: SeedOutcomeKind.blocked,
            detail: 'TEST_USER_UID not provided; skipped user subcollection record.',
          ));
          continue;
        }
        await seedPlainRecord(
          r,
          docPath: 'users/$testUserUid/$subCol/${r.id}',
          readUseUserAuth: true,
          writeUseUserAuth: true,
          missingDeps: (d) {
            if (subCol == 'saved_formulas' || subCol == 'recent_formulas') {
              if (formulaStatuses[r.id] != 'published') {
                return ['formulas/${r.id} (must be published)'];
              }
            } else if (subCol == 'paint_jobs' && d['type'] == 'mixing') {
              final fid = '${d['formulaId'] ?? ''}';
              if (formulaStatuses[fid] != 'published') {
                return ['formulas/$fid (must be published)'];
              }
            }
            return const [];
          },
        );
      }
    }

    // 10. User submissions (formula_requests, formula_feedback, formula_reports)
    // Existence check uses Admin auth; initial create uses Test User auth;
    // moderation transitions use Admin auth.
    for (final col in kSubmissionCollectionsOrder) {
      for (final r in manifest.collections[col]!) {
        if (!hasTestUser) {
          report.outcomes.add(SeedRecordOutcome(
            collection: col,
            id: r.id,
            kind: SeedOutcomeKind.blocked,
            detail: 'TEST_USER_UID not provided; skipped user submission record.',
          ));
          continue;
        }
        await seedSubmissionRecord(
          r,
          missingDeps: (d) {
            if (col == 'formula_requests') {
              if (d['status'] == 'Completed') {
                final fid = '${d['publishedFormulaId'] ?? ''}';
                if (formulaStatuses[fid] != 'published') {
                  return ['formulas/$fid (must be published)'];
                }
              }
            } else {
              final fid = '${d['formulaId'] ?? ''}';
              if (formulaStatuses[fid] != 'published') {
                return ['formulas/$fid (must be published)'];
              }
            }
            return const [];
          },
        );
      }
    }

    return report;
  }

  /// Compares the immutable user-submitted fields of a submission document,
  /// ignoring moderation fields (`status`, `adminResponse`, `publishedFormulaId`,
  /// `respondedAt`) which are verified separately.
  static bool _submissionCoreMatches(
    String collection,
    Map<String, dynamic> existing,
    Map<String, dynamic> expected,
  ) {
    final ignore = <String>{
      'status',
      'adminResponse',
      'respondedAt',
      if (collection == 'formula_requests') 'publishedFormulaId',
    };
    return firestoreDataMatches(existing, expected, ignoreKeys: ignore);
  }

  /// Builds the exact initial submission payload sent by FormulaRequestFeedbackService
  /// (excluding admin-only moderation fields).
  static Map<String, dynamic> _initialSubmissionPayload(
    String collection,
    Map<String, dynamic> prepared,
  ) {
    if (collection == 'formula_requests') {
      return {
        'userId': prepared['userId'],
        'make': prepared['make'],
        'model': prepared['model'],
        'year': prepared['year'],
        'colorCode': prepared['colorCode'],
        'preferredBrand': prepared['preferredBrand'],
        'photoUrl': prepared['photoUrl'],
        'status': 'Pending',
        'createdAt': prepared['createdAt'],
      };
    }
    if (collection == 'formula_feedback') {
      return {
        'userId': prepared['userId'],
        'formulaId': prepared['formulaId'],
        'formulaLabel': prepared['formulaLabel'],
        'formulaVersion': prepared['formulaVersion'],
        'message': prepared['message'],
        'status': 'Open',
        'createdAt': prepared['createdAt'],
      };
    }
    return {
      'userId': prepared['userId'],
      'formulaId': prepared['formulaId'],
      'formulaLabel': prepared['formulaLabel'],
      'formulaVersion': prepared['formulaVersion'],
      'issueType': prepared['issueType'],
      'message': prepared['message'],
      'photoUrl': prepared['photoUrl'],
      'status': 'Open',
      'createdAt': prepared['createdAt'],
    };
  }

  Future<void> _applyAdminModeration(
    String collection,
    String id, {
    required String status,
    required String response,
    String publishedFormulaId = '',
  }) async {
    if (collection == 'formula_requests') {
      await store.respondToRequest(
        id,
        status: status,
        response: response,
        publishedFormulaId: publishedFormulaId,
      );
    } else {
      await store.respondToSubmission(
        collection,
        id,
        status: status,
        response: response,
      );
    }
  }
}

class VerificationSummary {
  VerificationSummary({
    required this.expectedCounts,
    required this.presentCounts,
    required this.formulaActualStatuses,
    required this.requestActualStatuses,
    required this.feedbackActualStatuses,
    required this.reportActualStatuses,
    required this.paintJobActualTypes,
    required this.allDemoFlagsPreserved,
    required this.allTdsSourcesEmpty,
    required this.verifiedByAdminCount,
    required this.missingIds,
  });

  final Map<String, int> expectedCounts;
  final Map<String, int> presentCounts;
  final Map<String, int> formulaActualStatuses;
  final Map<String, int> requestActualStatuses;
  final Map<String, int> feedbackActualStatuses;
  final Map<String, int> reportActualStatuses;
  final Map<String, int> paintJobActualTypes;
  final bool allDemoFlagsPreserved;
  final bool allTdsSourcesEmpty;
  final int verifiedByAdminCount;
  final List<String> missingIds;

  int get totalExpected => expectedCounts.values.fold(0, (a, b) => a + b);
  int get totalPresent => presentCounts.values.fold(0, (a, b) => a + b);
}

/// Reads back all manifest IDs from Firestore to verify actual imported counts,
/// formula statuses, demo flags, and TDS safety guardrails.
Future<VerificationSummary> verifySeededData({
  required FirestoreStore store,
  required ManifestValidationResult manifest,
  String? testUserUid,
}) async {
  final expectedCounts = <String, int>{};
  final presentCounts = <String, int>{};
  final formulaStatuses = <String, int>{};
  final reqStatuses = <String, int>{};
  final fbStatuses = <String, int>{};
  final rpStatuses = <String, int>{};
  final jobTypes = <String, int>{};
  final missingIds = <String>[];
  var allDemo = true;
  var allTdsEmpty = true;
  var verifiedByCount = 0;

  final adminCollectionCache = <String, Map<String, Map<String, dynamic>>>{};

  for (final col in [...kCatalogCollectionsOrder, ...kSubmissionCollectionsOrder]) {
    final records = manifest.collections[col]!;
    expectedCounts[col] = records.length;
    var present = 0;
    final isSubmission = kSubmissionCollectionsOrder.contains(col);
    for (final r in records) {
      Map<String, dynamic>? doc;
      if (isSubmission && adminCollectionCache.containsKey(col)) {
        doc = adminCollectionCache[col]![r.id];
      } else {
        try {
          doc = await store.getDoc('$col/${r.id}', useUserAuth: false);
        } on PermissionDeniedException {
          if (!isSubmission) rethrow;
          final listed = await store.listCollectionDocs(col, useUserAuth: false);
          adminCollectionCache[col] = listed;
          doc = listed[r.id];
        }
      }
      if (doc == null) {
        missingIds.add('$col/${r.id}');
        continue;
      }
      present++;
      if (col == 'product_lines') {
        if ('${doc['tdsSource'] ?? ''}'.trim().isNotEmpty) {
          allTdsEmpty = false;
        }
      } else if (col == 'formulas') {
        final st = '${doc['status'] ?? ''}';
        formulaStatuses[st] = (formulaStatuses[st] ?? 0) + 1;
        if (doc['isDemo'] != true) allDemo = false;
        if ((st == 'verified' || st == 'published') &&
            '${doc['verifiedBy'] ?? ''}'.trim().isNotEmpty) {
          verifiedByCount++;
        }
      } else if (col == 'formula_requests') {
        final st = '${doc['status'] ?? ''}';
        reqStatuses[st] = (reqStatuses[st] ?? 0) + 1;
      } else if (col == 'formula_feedback') {
        final st = '${doc['status'] ?? ''}';
        fbStatuses[st] = (fbStatuses[st] ?? 0) + 1;
      } else if (col == 'formula_reports') {
        final st = '${doc['status'] ?? ''}';
        rpStatuses[st] = (rpStatuses[st] ?? 0) + 1;
      }
    }
    presentCounts[col] = present;
  }

  for (final subCol in kUserSubcollectionsOrder) {
    final records = manifest.userSubcollections[subCol]!;
    expectedCounts[subCol] = records.length;
    var present = 0;
    if (testUserUid != null && testUserUid.trim().isNotEmpty) {
      for (final r in records) {
        final doc = await store.getDoc(
          'users/$testUserUid/$subCol/${r.id}',
          useUserAuth: true,
        );
        if (doc == null) {
          missingIds.add('users/$testUserUid/$subCol/${r.id}');
          continue;
        }
        present++;
        if (subCol == 'paint_jobs') {
          final t = '${doc['type'] ?? ''}';
          jobTypes[t] = (jobTypes[t] ?? 0) + 1;
        }
      }
    } else {
      for (final r in records) {
        missingIds.add('users/<missing-uid>/$subCol/${r.id}');
      }
    }
    presentCounts[subCol] = present;
  }

  return VerificationSummary(
    expectedCounts: expectedCounts,
    presentCounts: presentCounts,
    formulaActualStatuses: formulaStatuses,
    requestActualStatuses: reqStatuses,
    feedbackActualStatuses: fbStatuses,
    reportActualStatuses: rpStatuses,
    paintJobActualTypes: jobTypes,
    allDemoFlagsPreserved: allDemo,
    allTdsSourcesEmpty: allTdsEmpty,
    verifiedByAdminCount: verifiedByCount,
    missingIds: missingIds,
  );
}
