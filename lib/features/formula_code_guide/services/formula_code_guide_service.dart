import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/code_guide_model.dart';
import '../models/paint_formula_model.dart';

class FormulaCodeGuideService {
  final _db = FirebaseFirestore.instance;

  /// Published formulas for one factory color (feeds Paint Brand Selection).
  Stream<List<PaintFormulaModel>> watchPublishedFormulas(String colorId) => _db
      .collection('formulas')
      .where('colorId', isEqualTo: colorId)
      .where('status', isEqualTo: 'published')
      .snapshots()
      .map((s) => s.docs.map((d) => PaintFormulaModel.fromMap(d.id, d.data())).toList());

  /// View Paint Formula. Security rules only allow published formulas for users.
  Future<PaintFormulaModel?> getFormula(String id) async {
    final d = await _db.collection('formulas').doc(id).get();
    return d.exists ? PaintFormulaModel.fromMap(d.id, d.data()!) : null;
  }

  /// View Code Location Guide.
  Future<List<CodeGuideModel>> fetchGuides() async {
    final snap = await _db.collection('code_guides').orderBy('make').get();
    return snap.docs.map((d) => CodeGuideModel.fromMap(d.id, d.data())).toList();
  }
}