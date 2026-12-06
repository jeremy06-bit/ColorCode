import '../../formula_code_guide/models/paint_formula_model.dart';

class SavedFormulaModel {
  final String id; // equals the formula's id
  final String colorCode, variantName, brandName, productLineName;
  final int version;
  final bool isDemo;

  const SavedFormulaModel({
    required this.id,
    required this.colorCode,
    required this.variantName,
    required this.brandName,
    required this.productLineName,
    required this.version,
    required this.isDemo,
  });

  factory SavedFormulaModel.fromFormula(PaintFormulaModel f) => SavedFormulaModel(
        id: f.id,
        colorCode: f.colorCode,
        variantName: f.variantName,
        brandName: f.brandName,
        productLineName: f.productLineName,
        version: f.version,
        isDemo: f.isDemo,
      );

  factory SavedFormulaModel.fromMap(String id, Map<String, dynamic> m) => SavedFormulaModel(
        id: id,
        colorCode: m['colorCode'] ?? '',
        variantName: m['variantName'] ?? '',
        brandName: m['brandName'] ?? '',
        productLineName: m['productLineName'] ?? '',
        version: (m['version'] ?? 1).toInt(),
        isDemo: m['isDemo'] ?? false,
      );

  Map<String, dynamic> toMap() => {
        'colorCode': colorCode,
        'variantName': variantName,
        'brandName': brandName,
        'productLineName': productLineName,
        'version': version,
        'isDemo': isDemo,
      };

  String get title => '$colorCode · $brandName $productLineName';
  String get subtitle =>
      '${variantName.isEmpty ? "No variant" : variantName} · v$version${isDemo ? " (DEMO)" : ""}';
}