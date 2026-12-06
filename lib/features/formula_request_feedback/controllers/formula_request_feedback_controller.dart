import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../models/formula_feedback_model.dart';
import '../models/formula_report_model.dart';
import '../models/formula_request_model.dart';
import '../services/formula_request_feedback_service.dart';

class FormulaRequestFeedbackController extends ChangeNotifier {
  FormulaRequestFeedbackController(this._service);
  final FormulaRequestFeedbackService _service;

  final _picker = ImagePicker();
  XFile? pickedPhoto;
  bool busy = false;
  String? error;

  // ---- streams for Track Request Status ----
  Stream<List<FormulaRequestModel>> myRequests() => _service.watchMyRequests();
  Stream<List<FormulaFeedbackModel>> myFeedback() => _service.watchMyFeedback();
  Stream<List<FormulaReportModel>> myReports() => _service.watchMyReports();

  // ---- photo handling (shared by the request and report forms) ----
  Future<void> pickPhoto({bool camera = false}) async {
    final f = await _picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (f != null) pickedPhoto = f;
    notifyListeners();
  }

  /// Call when a form opens so an old photo never carries over.
  void clearPhoto() {
    pickedPhoto = null;
    error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      error = 'Could not submit: $e';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> submit(FormulaRequestModel req) async {
    final ok = await _run(() => _service.submitRequest(req, photo: pickedPhoto));
    if (ok) {
      pickedPhoto = null;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> submitFeedback(FormulaFeedbackModel f) =>
      _run(() => _service.submitFeedback(f));

  Future<bool> submitReport(FormulaReportModel r) async {
    final ok = await _run(() => _service.submitReport(r, photo: pickedPhoto));
    if (ok) {
      pickedPhoto = null;
      notifyListeners();
    }
    return ok;
  }
}