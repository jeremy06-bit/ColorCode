import 'mixing_step_model.dart';

class MixingSessionModel {
  final String formulaId, colorCode, variantName, brandName, productLineName, source, notes;
  final int formulaVersion;
  final bool isDemo;
  final double baseAmount;
  final String baseUnit;
  final List<MixingStepModel> steps;

  const MixingSessionModel({
    required this.formulaId,
    required this.colorCode,
    required this.variantName,
    required this.brandName,
    required this.productLineName,
    required this.source,
    required this.formulaVersion,
    required this.isDemo,
    required this.baseAmount,
    required this.baseUnit,
    required this.steps,
    this.notes = '',
  });

  /// A snapshot: later edits to the official formula never change a saved job.
  Map<String, dynamic> toMap() => {
        'type': 'mixing',
        'status': 'completed',
        'formulaId': formulaId,
        'colorCode': colorCode,
        'variantName': variantName,
        'brandName': brandName,
        'productLineName': productLineName,
        'source': source,
        'formulaVersion': formulaVersion,
        'isDemo': isDemo,
        'baseAmount': baseAmount,
        'baseUnit': baseUnit,
        'steps': steps.map((s) => s.toMap()).toList(),
        'notes': notes,
      };
}