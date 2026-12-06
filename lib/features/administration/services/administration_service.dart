import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/services/cloudinary_service.dart';
import '../../color_search/models/color_variant_model.dart';
import '../../color_search/models/factory_color_model.dart';
import '../../color_search/models/vehicle_model.dart';
import '../../formula_code_guide/models/paint_brand_model.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../../formula_code_guide/models/product_line_model.dart';
import '../../../core/utils/time_utils.dart';
import '../../formula_request_feedback/models/formula_feedback_model.dart';
import '../../formula_request_feedback/models/formula_report_model.dart';
import '../../formula_request_feedback/models/formula_request_model.dart';
import '../../account_access/models/app_user_model.dart';

class AdministrationService {
  final _db = FirebaseFirestore.instance;

  // ---------- Manage Vehicle Records ----------
  Stream<List<VehicleModel>> watchVehicles() => _db
      .collection('vehicles')
      .orderBy('make')
      .snapshots()
      .map((s) => s.docs.map((d) => VehicleModel.fromMap(d.id, d.data())).toList());

  Future<void> addVehicle(String make, String model, String year, String market) =>
      _db.collection('vehicles').add({
        'make': make, 'model': model, 'year': year, 'market': market,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> deleteVehicle(String id) => _db.collection('vehicles').doc(id).delete();

  // ---------- Manage Color Variants (factory colors + variants) ----------
  Stream<List<FactoryColorModel>> watchFactoryColors() => _db
      .collection('factory_colors')
      .orderBy('code')
      .snapshots()
      .map((s) => s.docs.map((d) => FactoryColorModel.fromMap(d.id, d.data())).toList());

  Future<void> addFactoryColor(String code, String name, {String? vehicleId}) =>
      _db.collection('factory_colors').add({
        'code': code.toUpperCase(),
        'name': name,
        'vehicleIds': vehicleId == null ? <String>[] : [vehicleId],
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> deleteFactoryColor(String id) =>
      _db.collection('factory_colors').doc(id).delete();

  Stream<List<ColorVariantModel>> watchVariants(String colorId) => _db
      .collection('color_variants')
      .where('colorId', isEqualTo: colorId)
      .snapshots()
      .map((s) => s.docs.map((d) => ColorVariantModel.fromMap(d.id, d.data())).toList());

  Future<void> addVariant(String colorId, String description, {XFile? swatch}) async {
    String? url;
    if (swatch != null) {
      url = await CloudinaryService.instance.uploadImage(swatch, folder: 'colorcode/swatches');
    }
    await _db.collection('color_variants').add({
      'colorId': colorId,
      'description': description,
      'swatchUrl': url,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteVariant(String id) => _db.collection('color_variants').doc(id).delete();

  // ---------- Manage Paint Brands (+ product lines) ----------
  Stream<List<PaintBrandModel>> watchBrands() => _db
      .collection('paint_brands')
      .orderBy('name')
      .snapshots()
      .map((s) => s.docs.map((d) => PaintBrandModel.fromMap(d.id, d.data())).toList());

  Future<void> addBrand(String name) => _db.collection('paint_brands').add({
        'name': name,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> deleteBrand(String id) => _db.collection('paint_brands').doc(id).delete();

  Stream<List<ProductLineModel>> watchProductLines(String brandId) => _db
      .collection('product_lines')
      .where('brandId', isEqualTo: brandId)
      .snapshots()
      .map((s) => s.docs.map((d) => ProductLineModel.fromMap(d.id, d.data())).toList());

  Future<void> addProductLine(String brandId, String name,
          {required double reducerRatio,
          required double hardenerRatio,
          String tdsSource = ''}) =>
      _db.collection('product_lines').add({
        'brandId': brandId,
        'name': name,
        'reducerRatio': reducerRatio,
        'hardenerRatio': hardenerRatio,
        'tdsSource': tdsSource,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> deleteProductLine(String id) =>
      _db.collection('product_lines').doc(id).delete();

  // ---------- Manage Formula Database + Verify Formula Information ----------
  Stream<List<PaintFormulaModel>> watchFormulas() => _db
      .collection('formulas')
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => PaintFormulaModel.fromMap(d.id, d.data())).toList());

  // status flow: draft -> verified -> published (separate actions)
  Future<String> saveFormulaDraft(Map<String, dynamic> data, {String? id}) async {
    final payload = {
      ...data,
      'status': 'draft',
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (id == null) {
      final ref = await _db.collection('formulas').add(payload);
      return ref.id;
    }
    await _db.collection('formulas').doc(id).update(payload);
    return id;
  }

  Future<void> deleteFormula(String id) => _db.collection('formulas').doc(id).delete();

  Future<void> verifyFormula(String id, String adminUid) =>
      _db.collection('formulas').doc(id).update({
        'status': 'verified',
        'verifiedBy': adminUid,
        'verifiedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Future<void> publishFormula(String id) => _db.runTransaction((tx) async {
        final ref = _db.collection('formulas').doc(id);
        final snap = await tx.get(ref);
        if (snap.data()?['status'] != 'verified') {
          throw StateError('Only a verified formula can be published.');
        }
        tx.update(ref, {
          'status': 'published',
          'publishedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });

      
    // ---------- Manage Formula Requests / Review Feedback and Reports ----------
  List<T> _newestFirst<T>(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
      T Function(String, Map<String, dynamic>) build,
    ) {
      final list = docs.toList()
        ..sort((a, b) => newestFirstKey(b.data()).compareTo(newestFirstKey(a.data())));
      return [for (final d in list) build(d.id, withMillis(d.data()))];
    }

  Stream<List<FormulaRequestModel>> watchFormulaRequests() => _db
        .collection('formula_requests')
        .snapshots()
        .map((s) => _newestFirst(s.docs, FormulaRequestModel.fromMap));

  Stream<List<FormulaFeedbackModel>> watchFeedback() => _db
        .collection('formula_feedback')
        .snapshots()
        .map((s) => _newestFirst(s.docs, FormulaFeedbackModel.fromMap));

  Stream<List<FormulaReportModel>> watchReports() => _db
        .collection('formula_reports')
        .snapshots()
        .map((s) => _newestFirst(s.docs, FormulaReportModel.fromMap));

    /// A request can only be Completed with the ID of a PUBLISHED formula.
  Future<void> respondToRequest(
      String id, {
      required String status,
      required String response,
      String publishedFormulaId = '',
    }) async {
      if (status == 'Completed') {
        if (publishedFormulaId.isEmpty) {
          throw StateError('Completing a request requires a published formula ID.');
        }
        final f = await _db.collection('formulas').doc(publishedFormulaId).get();
        if (!f.exists || f.data()?['status'] != 'published') {
          throw StateError('That formula ID does not exist or is not published yet.');
        }
      }
      await _db.collection('formula_requests').doc(id).update({
        'status': status,
        'adminResponse': response,
        if (status == 'Completed') 'publishedFormulaId': publishedFormulaId,
        'respondedAt': FieldValue.serverTimestamp(),
      });
    }

  Future<void> respondToSubmission(
      String collection,
      String id, {
      required String status,
      required String response,
    }) async {
      if (collection != 'formula_feedback' && collection != 'formula_reports') {
        throw ArgumentError('Unknown collection: $collection');
      }
      await _db.collection(collection).doc(id).update({
        'status': status,
        'adminResponse': response,
        'respondedAt': FieldValue.serverTimestamp(),
      });
    }
    
  // ---------- Manage User Accounts ----------
  Stream<List<AppUserModel>> watchUsers() => _db.collection('users').snapshots().map((s) {
        final list = [for (final d in s.docs) AppUserModel.fromMap(d.id, d.data())];
        list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        return list;
      });

  Future<void> updateUserAccount(
    String uid, {
    String? name,
    String? status, // active | suspended | deleted
    required String reason,
    required String adminUid,
  }) async {
    if (reason.trim().isEmpty) throw StateError('A reason is required.');
    if (uid == adminUid && status != null && status != 'active') {
      throw StateError('You cannot suspend or remove your own account.');
    }
    await _db.collection('users').doc(uid).update({
      if (name != null) 'name': name,
      if (status != null) ...{'status': status, 'statusReason': reason.trim()},
      'lastChangeReason': reason.trim(),
      'lastChangedBy': adminUid,
      'lastChangedAt': FieldValue.serverTimestamp(),
    });
  }
}