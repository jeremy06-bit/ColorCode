import 'package:colorcode_v2/features/color_search/services/color_search_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('extracts likely codes from label text', () {
    final c = ColorSearchService.extractCodeCandidates('PAINT CODE 040/FA20 TR EXT');
    expect(c, ['040', 'FA20']);
  });

  test('ignores plain words and duplicates', () {
    final c = ColorSearchService.extractCodeCandidates('COLOR EXT 1G3 1G3');
    expect(c, ['1G3']);
  });
}