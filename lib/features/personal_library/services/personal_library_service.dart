import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/services/cloudinary_service.dart';
import '../../formula_code_guide/models/formula_component_model.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../models/custom_formula_model.dart';
import '../models/paint_job_model.dart';
import '../models/saved_formula_model.dart';
import '../../../core/services/offline_store_service.dart';
import '../../formula_code_guide/models/product_line_model.dart';
import '../models/offline_formula_model.dart';

class PersonalLibraryService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  DocumentReference<Map<String, dynamic>> get _user {
    final u = _auth.currentUser;
    if (u == null) throw StateError('Not signed in');
    return _db.collection('users').doc(u.uid);
  }

  // ---------- View Saved Formulas ----------
  Stream<List<SavedFormulaModel>> watchSaved() => _user
      .collection('saved_formulas')
      .orderBy('savedAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => SavedFormulaModel.fromMap(d.id, d.data())).toList());

  Stream<bool> watchIsSaved(String formulaId) =>
      _user.collection('saved_formulas').doc(formulaId).snapshots().map((d) => d.exists);

  Future<void> toggleSaved(PaintFormulaModel f, bool currentlySaved) async {
    final ref = _user.collection('saved_formulas').doc(f.id);
    if (currentlySaved) {
      await ref.delete();
    } else {
      await ref.set({
        ...SavedFormulaModel.fromFormula(f).toMap(),
        'savedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> removeSaved(String formulaId) =>
      _user.collection('saved_formulas').doc(formulaId).delete();

  // ---------- View Recent Formulas ----------
  Future<void> recordRecent(PaintFormulaModel f) =>
      _user.collection('recent_formulas').doc(f.id).set({
        ...SavedFormulaModel.fromFormula(f).toMap(),
        'viewedAt': FieldValue.serverTimestamp(),
      });

  Stream<List<SavedFormulaModel>> watchRecent({int limit = 20}) => _user
      .collection('recent_formulas')
      .orderBy('viewedAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((s) => s.docs.map((d) => SavedFormulaModel.fromMap(d.id, d.data())).toList());

  // ---------- Save Custom Formula ----------
  Stream<List<CustomFormulaModel>> watchCustom() => _user
      .collection('custom_formulas')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => CustomFormulaModel.fromMap(d.id, d.data())).toList());

  Future<void> addCustom({
    required String colorName,
    required String unit,
    required List<FormulaComponentModel> components,
    XFile? photo,
  }) async {
    String? url;
    if (photo != null) {
      url = await CloudinaryService.instance
          .uploadImage(photo, folder: 'colorcode/custom_formulas');
    }
    await _user.collection('custom_formulas').add({
      'colorName': colorName,
      'unit': unit,
      'components': components.map((c) => c.toMap()).toList(),
      'photoUrl': url,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteCustom(String id) => _user.collection('custom_formulas').doc(id).delete();

  // ---------- Paint Job History + View Paint Job Details ----------
  PaintJobModel _toJob(DocumentSnapshot<Map<String, dynamic>> d) {
    final data = d.data()!;
    final ts = data['createdAt'];
    return PaintJobModel.fromMap(d.id, {
      ...data,
      'createdAt': ts is Timestamp ? ts.millisecondsSinceEpoch : null,
    });
  }

  Stream<List<PaintJobModel>> watchJobs({int? limit}) {
    var q = _user.collection('paint_jobs').orderBy('createdAt', descending: true);
    if (limit != null) q = q.limit(limit);
    return q.snapshots().map((s) => s.docs.map(_toJob).toList());
  }

  Future<PaintJobModel?> getJob(String id) async {
    final d = await _user.collection('paint_jobs').doc(id).get();
    return d.exists ? _toJob(d) : null;
  }

  Future<void> addManualJob({
    required String vehicle,
    required String colorCode,
    required String brandName,
    required String productLineName,
    required String quantityText,
    required String notes,
    XFile? before,
    XFile? after,
  }) async {
    String? beforeUrl, afterUrl;
    if (before != null) {
      beforeUrl = await CloudinaryService.instance
          .uploadImage(before, folder: 'colorcode/paint_jobs');
    }
    if (after != null) {
      afterUrl = await CloudinaryService.instance
          .uploadImage(after, folder: 'colorcode/paint_jobs');
    }
    await _user.collection('paint_jobs').add({
      'type': 'manual',
      'status': 'completed',
      'vehicle': vehicle,
      'colorCode': colorCode,
      'brandName': brandName,
      'productLineName': productLineName,
      'quantityText': quantityText,
      'notes': notes,
      'beforePhotoUrl': beforeUrl,
      'afterPhotoUrl': afterUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
  
  // ---------- Offline Saved Formulas + Synchronize Offline Records ----------
  final _store = OfflineStoreService.instance;

  String get _uid {
    final u = _auth.currentUser;
    if (u == null) throw StateError('Not signed in');
    return u.uid;
  }

  Future<bool> offlineEnabled() => _store.isEnabled(_uid);
  Future<void> setOfflineEnabled(bool v) => _store.setEnabled(_uid, v);

  Future<void> downloadFormula(PaintFormulaModel f) async {
    ProductLineModel? line;
    if (f.productLineId.isNotEmpty) {
      final d = await _db.collection('product_lines').doc(f.productLineId).get();
      if (d.exists) line = ProductLineModel.fromMap(d.id, d.data()!);
    }
    await _store.saveDownload(_uid, f.id, f.toMap(), line?.toMap());
  }

  Future<List<OfflineFormulaModel>> offlineFormulas() async {
    final all = await _store.downloads(_uid);
    final list = [
      for (final e in all.entries) OfflineFormulaModel.fromStored(e.key, e.value),
    ]..sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return list;
  }

  Future<void> removeOfflineFormula(String id) => _store.removeDownload(_uid, id);

  Future<int> pendingCount() async => (await _store.outbox(_uid)).length;

  /// Uploads records that were saved while offline. The same id is reused, so nothing duplicates.
  Future<({int sent, int failed})> syncOfflineRecords() async {
    final uid = _uid;
    final pending = await _store.outbox(uid);
    var sent = 0, failed = 0;
    for (final e in pending.entries) {
      try {
        final collection = e.value['collection'] as String;
        final data = Map<String, dynamic>.from(e.value['data'] as Map);
        await _db
            .collection('users')
            .doc(uid)
            .collection(collection)
            .doc(e.key)
            .set({
              ...data,
              'createdAt': FieldValue.serverTimestamp(),
              'syncedFromOffline': true,
            })
            .timeout(const Duration(seconds: 8));
        await _store.removeRecord(uid, e.key);
        sent++;
      } catch (_) {
        failed++;
      }
    }
    return (sent: sent, failed: failed);
  }
}