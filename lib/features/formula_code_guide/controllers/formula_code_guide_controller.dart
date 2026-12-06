import 'package:flutter/foundation.dart';
import '../models/code_guide_model.dart';
import '../models/paint_formula_model.dart';
import '../services/formula_code_guide_service.dart';
import '../services/formula_pdf_service.dart';

class FormulaCodeGuideController extends ChangeNotifier {
  FormulaCodeGuideController(this._service);
  final FormulaCodeGuideService _service;

  Stream<List<PaintFormulaModel>> publishedFormulas(String colorId) =>
      _service.watchPublishedFormulas(colorId);

  Future<PaintFormulaModel?> getFormula(String id) => _service.getFormula(id);

  Future<List<CodeGuideModel>> fetchGuides() => _service.fetchGuides();

  // ---- Export Formula / Print Formula (return an error message, or null on success) ----
  static const _notAllowed = 'The source of this formula does not allow export or print.';

  Future<String?> exportFormula(PaintFormulaModel f) => _output(f, toPrinter: false);
  Future<String?> printFormula(PaintFormulaModel f) => _output(f, toPrinter: true);

  Future<String?> _output(PaintFormulaModel f, {required bool toPrinter}) async {
    if (!f.exportAllowed) return _notAllowed;
    try {
      if (toPrinter) {
        await FormulaPdfService.printPdf(f);
      } else {
        await FormulaPdfService.exportPdf(f);
      }
      return null;
    } catch (e) {
      return 'Could not create the PDF: $e';
    }
  }
}