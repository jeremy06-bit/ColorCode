import 'package:flutter/foundation.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../../formula_code_guide/models/product_line_model.dart';
import '../../formula_code_guide/services/formula_pdf_service.dart';
import '../models/mixing_session_model.dart';
import '../models/mixing_step_model.dart';
import '../services/paint_calculation_mixing_service.dart';

/// Holds ONE active mixing workflow shared by the calculator, guide and review screens.
class PaintCalculationMixingController extends ChangeNotifier {
  PaintCalculationMixingController(this._service);
  final PaintCalculationMixingService _service;

  PaintFormulaModel? formula;
  ProductLineModel? productLine;
  bool loading = false;
  bool busy = false;
  String? error;
  String? blockReason; // guided mixing is blocked while this is not null

  double baseAmount = 0;
  String baseUnit = 'g';
  List<MixingStepModel> steps = [];
  int confirmed = 0;
  String notes = '';
  bool saved = false;
  bool savedOffline = false;

  // ---------- helpers for the views ----------
  String? get defaultUnit => (formula == null || formula!.components.isEmpty)
      ? null
      : formula!.components.first.unit.toLowerCase();
  bool get hasPlan => steps.isNotEmpty;
  bool get canStartGuide => hasPlan && blockReason == null;
  bool get allConfirmed => hasPlan && confirmed == steps.length;
  MixingStepModel? get currentStep => (!hasPlan || allConfirmed) ? null : steps[confirmed];

  double _round(double v) => double.parse(v.toStringAsFixed(2));

  void _reset() {
    formula = null;
    productLine = null;
    error = null;
    blockReason = null;
    steps = [];
    confirmed = 0;
    notes = '';
    saved = false;
    savedOffline = false;
    baseAmount = 0;
  }

  // ---------- load ----------
  Future<void> prepare(String formulaId) async {
    loading = true;
    _reset();
    notifyListeners();
    try {
      formula = await _service.getFormula(formulaId);
      if (formula == null) {
        error = 'Formula not found.';
      } else {
        productLine = await _service.getProductLine(formula!.productLineId);
      }
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  /// Use a formula that is already in memory (an offline download).
  void useLoaded(PaintFormulaModel f, ProductLineModel? line) {
    _reset();
    formula = f;
    productLine = line;
    notifyListeners();
  }

  // ---------- Quantity / Reducer / Hardener / Cumulative calculators ----------
  void calculate(String raw, String unit) {
    error = null;
    blockReason = null;
    steps = [];
    confirmed = 0;
    saved = false;
    savedOffline = false;

    final f = formula;
    final base = double.tryParse(raw.trim());
    if (f == null) {
      error = 'Formula not loaded.';
    } else if (base == null || base <= 0) {
      error = 'Enter a base amount greater than 0.';
    } else if (f.components.isEmpty) {
      error = 'This formula has no components.';
    } else {
      final units = {for (final c in f.components) c.unit.toLowerCase()};
      if (units.length != 1) {
        error = 'This formula uses different units for its components, so it cannot be scaled.';
      } else {
        try {
          _buildPlan(f, base, unit, units.first);
        } on ArgumentError {
          error = 'The unit "$unit" is not compatible with this formula (${units.first}).';
        }
      }
    }
    notifyListeners();
  }

  void _buildPlan(PaintFormulaModel f, double base, String unit, String formulaUnit) {
    final baseInFormulaUnit = PaintCalculationMixingService.convert(base, unit, formulaUnit);
    final amounts = PaintCalculationMixingService.scale(
        [for (final c in f.components) c.amount], baseInFormulaUnit);
    final names = [for (final c in f.components) c.name];
    final isAdd = [for (final _ in f.components) false];

    final line = productLine;
    if (line == null) {
      blockReason = 'The product line record could not be found, so guided mixing is blocked.';
    } else {
      if (line.tdsSource.trim().isEmpty) {
        blockReason = 'No documented mixing instruction (TDS source) is recorded for this '
            'product line, so guided mixing is blocked. Ask the Admin to update it.';
      }
      if (line.reducerRatio > 0) {
        names.add('Reducer');
        amounts.add(PaintCalculationMixingService.additive(baseInFormulaUnit, line.reducerRatio));
        isAdd.add(true);
      }
      if (line.hardenerRatio > 0) {
        names.add('Hardener');
        amounts.add(PaintCalculationMixingService.additive(baseInFormulaUnit, line.hardenerRatio));
        isAdd.add(true);
      }
    }

    final rounded = [for (final a in amounts) _round(a)];
    final cumul = PaintCalculationMixingService.cumulative(rounded).map(_round).toList();

    steps = [
      for (var i = 0; i < names.length; i++)
        MixingStepModel(
          name: names[i],
          amount: rounded[i],
          unit: formulaUnit,
          cumulative: cumul[i],
          isAdditive: isAdd[i],
        ),
    ];
    baseAmount = base;
    baseUnit = unit;
  }

  // ---------- Step-by-Step Mixing Guide + Track Mixing Progress ----------
  void confirmStep() {
    if (confirmed < steps.length) {
      confirmed++;
      notifyListeners();
    }
  }

  void undoStep() {
    if (confirmed > 0) {
      confirmed--;
      notifyListeners();
    }
  }

  void setNotes(String v) => notes = v;

  // ---------- Complete Mixing Session + Save Mixing Session ----------
  Future<bool> saveSession(String uid) async {
    final f = formula;
    if (f == null || !allConfirmed) {
      error = 'Confirm every step before saving.';
      notifyListeners();
      return false;
    }
    if (saved) return true;

    busy = true;
    error = null;
    notifyListeners();
    try {
      final online = await _service.saveMixingSession(
        uid,
        MixingSessionModel(
          formulaId: f.id,
          colorCode: f.colorCode,
          variantName: f.variantName,
          brandName: f.brandName,
          productLineName: f.productLineName,
          source: f.source,
          formulaVersion: f.version,
          isDemo: f.isDemo,
          baseAmount: baseAmount,
          baseUnit: baseUnit,
          steps: steps,
          notes: notes.trim(),
        ),
      );
      saved = true;
      savedOffline = !online;
      return true;
    } catch (e) {
      error = 'Could not save: $e';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  // ---------- Export / Print the calculated batch (return an error message, or null) ----------
  Future<String?> exportBatch() => _output(toPrinter: false);
  Future<String?> printBatch() => _output(toPrinter: true);

  Future<String?> _output({required bool toPrinter}) async {
    final f = formula;
    if (f == null || !hasPlan) return 'Calculate a batch first.';
    if (!f.exportAllowed) return 'The source of this formula does not allow export or print.';
    try {
      if (toPrinter) {
        await FormulaPdfService.printPdf(f, steps: steps, baseAmount: baseAmount, baseUnit: baseUnit);
      } else {
        await FormulaPdfService.exportPdf(f, steps: steps, baseAmount: baseAmount, baseUnit: baseUnit);
      }
      return null;
    } catch (e) {
      return 'Could not create the PDF: $e';
    }
  }
}