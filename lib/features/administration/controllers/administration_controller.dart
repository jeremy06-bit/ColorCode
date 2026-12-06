import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../../color_search/models/color_variant_model.dart';
import '../../color_search/models/factory_color_model.dart';
import '../../color_search/models/vehicle_model.dart';
import '../../formula_code_guide/models/paint_brand_model.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../../formula_code_guide/models/product_line_model.dart';
import '../services/administration_service.dart';
import '../../formula_request_feedback/models/formula_feedback_model.dart';
import '../../formula_request_feedback/models/formula_report_model.dart';
import '../../formula_request_feedback/models/formula_request_model.dart';
import '../../account_access/models/app_user_model.dart';

class AdministrationController extends ChangeNotifier {
  AdministrationController(this._service);
  final AdministrationService _service;
  final _picker = ImagePicker();

  String? error;
  bool busy = false;
  XFile? pickedSwatch;

  // ---- streams for the views ----
  Stream<List<VehicleModel>> get vehicles => _service.watchVehicles();
  Stream<List<FactoryColorModel>> get factoryColors => _service.watchFactoryColors();
  Stream<List<ColorVariantModel>> variants(String colorId) => _service.watchVariants(colorId);
  Stream<List<PaintBrandModel>> get brands => _service.watchBrands();
  Stream<List<ProductLineModel>> productLines(String brandId) =>
      _service.watchProductLines(brandId);
  Stream<List<PaintFormulaModel>> get formulas => _service.watchFormulas();

  Future<bool> _guard(Future<void> Function() action) async {
    busy = true; error = null; notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      busy = false; notifyListeners();
    }
  }

  // ---- Vehicles ----
  Future<bool> addVehicle(String make, String model, String year, String market) =>
      _guard(() => _service.addVehicle(make, model, year, market));
  Future<bool> deleteVehicle(String id) => _guard(() => _service.deleteVehicle(id));

  // ---- Factory colors and variants ----
  Future<bool> addFactoryColor(String code, String name, {String? vehicleId}) =>
      _guard(() => _service.addFactoryColor(code, name, vehicleId: vehicleId));
  Future<bool> deleteFactoryColor(String id) => _guard(() => _service.deleteFactoryColor(id));

  Future<void> pickSwatch() async {
    pickedSwatch = await _picker.pickImage(
        source: ImageSource.gallery, maxWidth: 800, imageQuality: 80);
    notifyListeners();
  }

  Future<bool> addVariant(String colorId, String description) async {
    final ok = await _guard(
        () => _service.addVariant(colorId, description, swatch: pickedSwatch));
    if (ok) {
      pickedSwatch = null;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> deleteVariant(String id) => _guard(() => _service.deleteVariant(id));

  // ---- Brands and product lines ----
  Future<bool> addBrand(String name) => _guard(() => _service.addBrand(name));
  Future<bool> deleteBrand(String id) => _guard(() => _service.deleteBrand(id));
  Future<bool> addProductLine(String brandId, String name,
          {required double reducerRatio, required double hardenerRatio, String tdsSource = ''}) =>
      _guard(() => _service.addProductLine(brandId, name,
          reducerRatio: reducerRatio, hardenerRatio: hardenerRatio, tdsSource: tdsSource));
  Future<bool> deleteProductLine(String id) => _guard(() => _service.deleteProductLine(id));

  // ---- Formulas ----
  Future<bool> saveFormulaDraft(Map<String, dynamic> data) =>
      _guard(() => _service.saveFormulaDraft(data));
  Future<bool> deleteFormula(String id) => _guard(() => _service.deleteFormula(id));
  Future<bool> verifyFormula(String id, String adminUid) =>
      _guard(() => _service.verifyFormula(id, adminUid));
  Future<bool> publishFormula(String id) => _guard(() => _service.publishFormula(id));
  
  // ---- Formula requests, feedback and reports ----
  Stream<List<FormulaRequestModel>> get formulaRequests => _service.watchFormulaRequests();
  Stream<List<FormulaFeedbackModel>> get feedbackItems => _service.watchFeedback();
  Stream<List<FormulaReportModel>> get reportItems => _service.watchReports();

  Future<bool> respondToRequest(String id,
          {required String status, required String response, String publishedFormulaId = ''}) =>
      _guard(() => _service.respondToRequest(id,
          status: status, response: response, publishedFormulaId: publishedFormulaId));

  Future<bool> respondToSubmission(String collection, String id,
          {required String status, required String response}) =>
      _guard(() => _service.respondToSubmission(collection, id,
          status: status, response: response));
          
  // ---- User accounts ----
  Stream<List<AppUserModel>> get users => _service.watchUsers();

  Future<bool> updateUserAccount(String uid,
          {String? name, String? status, required String reason, required String adminUid}) =>
      _guard(() => _service.updateUserAccount(uid,
          name: name, status: status, reason: reason, adminUid: adminUid));
}