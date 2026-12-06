import '../../formula_code_guide/models/paint_formula_model.dart';
import '../../formula_code_guide/models/product_line_model.dart';

class OfflineFormulaModel {
  final PaintFormulaModel formula;
  final ProductLineModel? productLine;
  final DateTime savedAt;

  const OfflineFormulaModel({
    required this.formula,
    required this.productLine,
    required this.savedAt,
  });

  factory OfflineFormulaModel.fromStored(String id, Map<String, dynamic> m) {
    final formula = PaintFormulaModel.fromMap(id, Map<String, dynamic>.from(m['formula'] as Map));
    final line = m['productLine'];
    return OfflineFormulaModel(
      formula: formula,
      productLine: line == null
          ? null
          : ProductLineModel.fromMap(formula.productLineId, Map<String, dynamic>.from(line as Map)),
      savedAt: DateTime.fromMillisecondsSinceEpoch((m['savedAt'] ?? 0) as int),
    );
  }

  DateTime get expiresAt => savedAt.add(const Duration(hours: 24));
  Duration get remaining => expiresAt.difference(DateTime.now());

  String get remainingLabel {
    final r = remaining;
    if (r.isNegative) return 'Expired';
    return '${r.inHours}h ${r.inMinutes % 60}m left';
  }
}