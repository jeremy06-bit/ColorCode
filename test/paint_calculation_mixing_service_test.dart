import 'package:colorcode_v2/features/paint_calculation_mixing/services/paint_calculation_mixing_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('20/30/50 at 250 g', () {
    final a = PaintCalculationMixingService.scale([20, 30, 50], 250);
    expect(a, [50, 75, 125]);
    expect(PaintCalculationMixingService.cumulative(a), [50, 125, 250]);
  });

  test('rejects invalid batch', () {
    expect(() => PaintCalculationMixingService.scale([1, 2], 0), throwsArgumentError);
    expect(() => PaintCalculationMixingService.scale([1, 2], -5), throwsArgumentError);
  });

  test('additives', () {
    expect(PaintCalculationMixingService.additive(250, 0.5), 125);
    expect(PaintCalculationMixingService.additive(250, 0.25), 62.5);
  });

  test('unit conversion', () {
    expect(PaintCalculationMixingService.convert(1, 'kg', 'g'), 1000);
    expect(PaintCalculationMixingService.convert(500, 'ml', 'l'), 0.5);
  });

  test('rejects incompatible units', () {
    expect(() => PaintCalculationMixingService.convert(1, 'ml', 'g'), throwsArgumentError);
  });

  test('format trims zeros', () {
    expect(PaintCalculationMixingService.format(62.5), '62.5');
    expect(PaintCalculationMixingService.format(50), '50');
  });
}