import 'package:cloud_firestore/cloud_firestore.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../models/color_variant_model.dart';
import '../models/factory_color_model.dart';
import '../models/vehicle_model.dart';

class ColorSearchService {
  final _db = FirebaseFirestore.instance;

  /// Search by Factory Color Code. Prefix match, so typing "04" finds "040".
  Future<List<FactoryColorModel>> searchByCode(String code) async {
    final c = code.trim().toUpperCase();
    final snap = await _db
        .collection('factory_colors')
        .where('code', isGreaterThanOrEqualTo: c)
        .where('code', isLessThan: '$c\uf8ff')
        .get();
    return snap.docs.map((d) => FactoryColorModel.fromMap(d.id, d.data())).toList();
  }

  Future<FactoryColorModel?> getColor(String id) async {
    final d = await _db.collection('factory_colors').doc(id).get();
    return d.exists ? FactoryColorModel.fromMap(d.id, d.data()!) : null;
  }

  // ---- Browse Colors by Vehicle ----
  Future<List<VehicleModel>> fetchVehicles() async {
    final snap = await _db.collection('vehicles').get();
    return snap.docs.map((d) => VehicleModel.fromMap(d.id, d.data())).toList();
  }

  Future<List<FactoryColorModel>> colorsForVehicle(String vehicleId) async {
    final snap = await _db
        .collection('factory_colors')
        .where('vehicleIds', arrayContains: vehicleId)
        .get();
    return snap.docs.map((d) => FactoryColorModel.fromMap(d.id, d.data())).toList();
  }

  // ---- Color Variant Finder ----
  Stream<List<ColorVariantModel>> watchVariants(String colorId) => _db
      .collection('color_variants')
      .where('colorId', isEqualTo: colorId)
      .snapshots()
      .map((s) => s.docs.map((d) => ColorVariantModel.fromMap(d.id, d.data())).toList());

  Stream<List<PaintFormulaModel>> watchPublishedFormulas(String colorId) => _db
      .collection('formulas')
      .where('colorId', isEqualTo: colorId)
      .where('status', isEqualTo: 'published')
      .snapshots()
      .map((s) => s.docs.map((d) => PaintFormulaModel.fromMap(d.id, d.data())).toList());
      
  /// Scan Factory Color Code: turns raw OCR text into likely color codes
  /// (2 to 8 characters, with at least one digit).
  static List<String> extractCodeCandidates(String text) {
    final seen = <String>{};
    final out = <String>[];
    for (final raw in text.toUpperCase().split(RegExp(r'[\s/\\:;,|()\[\]]+'))) {
      final t = raw.replaceAll(RegExp(r'[^A-Z0-9\-]'), '');
      if (t.length < 2 || t.length > 8) continue;
      if (!RegExp(r'\d').hasMatch(t)) continue;
      if (seen.add(t)) out.add(t);
    }
    return out.take(10).toList();
  }
}