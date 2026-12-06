import 'formula_component_model.dart';

class PaintFormulaModel {
  final String id, colorId, colorCode, variantId, variantName;
  final String brandId, brandName, productLineId, productLineName, status, source;
  final int version;
  final bool isDemo;
  final bool exportAllowed; // source permission for export, print and offline download
  final List<FormulaComponentModel> components;

  const PaintFormulaModel({
    required this.id,
    required this.colorId,
    required this.colorCode,
    this.variantId = '',
    this.variantName = '',
    required this.brandId,
    required this.brandName,
    required this.productLineId,
    required this.productLineName,
    required this.status,
    required this.source,
    required this.version,
    this.isDemo = false,
    this.exportAllowed = true,
    this.components = const [],
  });

  factory PaintFormulaModel.fromMap(String id, Map<String, dynamic> m) => PaintFormulaModel(
        id: id,
        colorId: m['colorId'] ?? '',
        colorCode: m['colorCode'] ?? '',
        variantId: m['variantId'] ?? '',
        variantName: m['variantName'] ?? '',
        brandId: m['brandId'] ?? '',
        brandName: m['brandName'] ?? '',
        productLineId: m['productLineId'] ?? '',
        productLineName: m['productLineName'] ?? '',
        status: m['status'] ?? 'draft',
        source: m['source'] ?? '',
        version: (m['version'] ?? 1).toInt(),
        isDemo: m['isDemo'] ?? false,
        exportAllowed: m['exportAllowed'] ?? true, // older formulas default to allowed
        components: ((m['components'] ?? []) as List)
            .map((e) => FormulaComponentModel.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  /// JSON-safe (used for offline storage). The id is stored separately.
  Map<String, dynamic> toMap() => {
        'colorId': colorId,
        'colorCode': colorCode,
        'variantId': variantId,
        'variantName': variantName,
        'brandId': brandId,
        'brandName': brandName,
        'productLineId': productLineId,
        'productLineName': productLineName,
        'status': status,
        'source': source,
        'version': version,
        'isDemo': isDemo,
        'exportAllowed': exportAllowed,
        'components': components.map((c) => c.toMap()).toList(),
      };
}