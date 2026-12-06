import '../../formula_code_guide/models/formula_component_model.dart';

class CustomFormulaModel {
  final String id, colorName, unit;
  final String? photoUrl;
  final List<FormulaComponentModel> components;

  const CustomFormulaModel({
    required this.id,
    required this.colorName,
    required this.unit,
    this.photoUrl,
    this.components = const [],
  });

  factory CustomFormulaModel.fromMap(String id, Map<String, dynamic> m) => CustomFormulaModel(
        id: id,
        colorName: m['colorName'] ?? '',
        unit: m['unit'] ?? 'g',
        photoUrl: m['photoUrl'],
        components: ((m['components'] ?? []) as List)
            .map((e) => FormulaComponentModel.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}