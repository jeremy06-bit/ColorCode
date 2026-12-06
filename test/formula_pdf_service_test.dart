import 'package:colorcode_v2/features/formula_code_guide/models/formula_component_model.dart';
import 'package:colorcode_v2/features/formula_code_guide/models/paint_formula_model.dart';
import 'package:colorcode_v2/features/formula_code_guide/services/formula_pdf_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('builds a PDF document', () async {
    const f = PaintFormulaModel(
      id: '1',
      colorId: 'c',
      colorCode: '040',
      brandId: 'b',
      brandName: 'Demo',
      productLineId: 'p',
      productLineName: 'Base',
      status: 'published',
      source: 'Demo',
      version: 1,
      components: [FormulaComponentModel(name: 'A', amount: 20)],
    );
    final bytes = await FormulaPdfService.build(f);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}