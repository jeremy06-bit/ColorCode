import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/offline_store_service.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../../formula_code_guide/models/product_line_model.dart';
import '../models/mixing_session_model.dart';

class PaintCalculationMixingService {
  // ===================== Pure calculator logic (no Firebase) =====================

  /// Quantity Calculator: scale formula parts to the requested base amount.
  static List<double> scale(List<double> parts, double baseAmount) {
    if (baseAmount <= 0) throw ArgumentError('Base amount must be positive');
    final total = parts.fold<double>(0, (a, b) => a + b);
    return parts.map((p) => baseAmount * p / total).toList();
  }

  /// Reducer / Hardener Calculator: ratio comes from the selected product line.
  static double additive(double baseAmount, double ratio) => baseAmount * ratio;

  /// Cumulative Weight Calculator: the scale reading after each step.
  static List<double> cumulative(List<double> amounts) {
    var run = 0.0;
    return amounts.map((a) => run += a).toList();
  }

  static const _mass = {'g': 1.0, 'kg': 1000.0};
  static const _volume = {'ml': 1.0, 'l': 1000.0};

  /// Converts within the same family only (mass with mass, volume with volume).
  static double convert(double amount, String from, String to) {
    final f = from.toLowerCase().trim();
    final t = to.toLowerCase().trim();
    for (final family in [_mass, _volume]) {
      if (family.containsKey(f) && family.containsKey(t)) {
        return amount * family[f]! / family[t]!;
      }
    }
    throw ArgumentError('Incompatible units: $from and $to');
  }

  /// 62.50 -> "62.5", 50.00 -> "50"
  static String format(double v) {
    var s = v.toStringAsFixed(2);
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    }
    return s;
  }

  // ===================== Firestore =====================
  final _db = FirebaseFirestore.instance;

  Future<PaintFormulaModel?> getFormula(String id) async {
    final d = await _db.collection('formulas').doc(id).get();
    return d.exists ? PaintFormulaModel.fromMap(d.id, d.data()!) : null;
  }

  Future<ProductLineModel?> getProductLine(String id) async {
    if (id.isEmpty) return null;
    final d = await _db.collection('product_lines').doc(id).get();
    return d.exists ? ProductLineModel.fromMap(d.id, d.data()!) : null;
  }

  /// Save Mixing Session. Returns true when saved online, false when queued on this device.
  Future<bool> saveMixingSession(String uid, MixingSessionModel s) async {
    final ref = _db.collection('users').doc(uid).collection('paint_jobs').doc();
    // The id is created on the device, so a later retry can never create a duplicate job.
    final data = s.toMap();
    try {
      await ref
          .set({...data, 'createdAt': FieldValue.serverTimestamp()})
          .timeout(const Duration(seconds: 8));
      return true;
    } on TimeoutException {
      await OfflineStoreService.instance.queueRecord(uid, ref.id, 'paint_jobs', data);
      return false;
    }
  }
}