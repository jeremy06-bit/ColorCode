import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../paint_calculation_mixing/models/mixing_step_model.dart';
import '../models/paint_formula_model.dart';

/// Builds, exports (download/share) and prints formula sheets and batch sheets.
class FormulaPdfService {
  static String _fmt(double v) {
    var s = v.toStringAsFixed(2);
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    }
    return s;
  }

  static String fileName(PaintFormulaModel f, {bool batch = false}) {
    final base = '${f.colorCode}-${f.brandName}-${f.productLineName}'
        .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-');
    return 'ColorCode-$base-${batch ? "batch" : "formula"}.pdf';
  }

  static pw.Widget _cell(String text, {bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.all(5),
        child: pw.Text(
          text,
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      );

  static pw.Widget _table(List<String> header, List<List<String>> rows) => pw.Table(
        border: pw.TableBorder.all(color: PdfColors.grey600, width: 0.5),
        children: [
          pw.TableRow(
            decoration: const pw.BoxDecoration(color: PdfColors.grey300),
            children: [for (final h in header) _cell(h, bold: true)],
          ),
          for (final r in rows) pw.TableRow(children: [for (final c in r) _cell(c)]),
        ],
      );

  /// Without [steps]: a formula sheet. With [steps]: a batch sheet with calculated quantities.
  static Future<Uint8List> build(
    PaintFormulaModel f, {
    List<MixingStepModel>? steps,
    double? baseAmount,
    String? baseUnit,
  }) {
    final isBatch = steps != null && steps.isNotEmpty;
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (_) => [
          pw.Text('ColorCode',
              style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
          pw.Text(isBatch ? 'Batch mixing sheet' : 'Paint formula',
              style: pw.TextStyle(fontSize: 14)),
          pw.SizedBox(height: 8),
          if (f.isDemo)
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(6),
              color: PdfColors.amber100,
              child: pw.Text('DEMO DATA ONLY. Not for real paint mixing.',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
          pw.SizedBox(height: 10),
          pw.Text('Color code: ${f.colorCode}'),
          if (f.variantName.isNotEmpty) pw.Text('Variant: ${f.variantName}'),
          pw.Text('Paint brand: ${f.brandName}'),
          pw.Text('Product line: ${f.productLineName}'),
          pw.Text('Formula version: ${f.version}'),
          pw.Text('Source: ${f.source}'),
          if (isBatch) pw.Text('Batch size: ${_fmt(baseAmount ?? 0)} ${baseUnit ?? ""}'),
          pw.SizedBox(height: 12),
          if (isBatch)
            _table(
              ['#', 'Component', 'Add', 'Scale should read'],
              [
                for (var i = 0; i < steps.length; i++)
                  [
                    '${i + 1}',
                    steps[i].name,
                    '${_fmt(steps[i].amount)} ${steps[i].unit}',
                    '${_fmt(steps[i].cumulative)} ${steps[i].unit}',
                  ],
              ],
            )
          else
            _table(
              ['#', 'Component', 'Amount'],
              [
                for (var i = 0; i < f.components.length; i++)
                  [
                    '${i + 1}',
                    f.components[i].name,
                    '${_fmt(f.components[i].amount)} ${f.components[i].unit}',
                  ],
              ],
            ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Digital formulas are references. Reducer and hardener ratios must follow the '
            'manufacturer technical data sheet. A spray-out test or professional color check '
            'may still be needed.',
            style: pw.TextStyle(fontSize: 9),
          ),
        ],
      ),
    );
    return doc.save();
  }

  /// Export Formula: downloads in the browser, opens the share sheet on Android.
  static Future<void> exportPdf(
    PaintFormulaModel f, {
    List<MixingStepModel>? steps,
    double? baseAmount,
    String? baseUnit,
  }) async {
    final bytes = await build(f, steps: steps, baseAmount: baseAmount, baseUnit: baseUnit);
    await Printing.sharePdf(
      bytes: bytes,
      filename: fileName(f, batch: steps != null && steps.isNotEmpty),
    );
  }

  /// Print Formula: opens the browser print dialog or the Android print service.
  static Future<void> printPdf(
    PaintFormulaModel f, {
    List<MixingStepModel>? steps,
    double? baseAmount,
    String? baseUnit,
  }) async {
    final bytes = await build(f, steps: steps, baseAmount: baseAmount, baseUnit: baseUnit);
    await Printing.layoutPdf(
      name: fileName(f, batch: steps != null && steps.isNotEmpty),
      onLayout: (_) async => bytes,
    );
  }
}