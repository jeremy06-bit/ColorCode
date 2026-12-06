import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../../formula_code_guide/models/formula_component_model.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../models/custom_formula_model.dart';
import '../models/paint_job_model.dart';
import '../models/saved_formula_model.dart';
import '../services/personal_library_service.dart';
import '../models/offline_formula_model.dart';

class PersonalLibraryController extends ChangeNotifier {
  PersonalLibraryController(this._service);
  final PersonalLibraryService _service;
  final _picker = ImagePicker();

  bool busy = false;
  String? error;
  XFile? customPhoto, beforePhoto, afterPhoto;

  // ---- streams for the views ----
  Stream<List<SavedFormulaModel>> recent({int limit = 20}) => _service.watchRecent(limit: limit);
  Stream<List<SavedFormulaModel>> get saved => _service.watchSaved();
  Stream<bool> isSaved(String formulaId) => _service.watchIsSaved(formulaId);
  Stream<List<CustomFormulaModel>> get customFormulas => _service.watchCustom();
  Stream<List<PaintJobModel>> jobs({int? limit}) => _service.watchJobs(limit: limit);
  Future<PaintJobModel?> getJob(String id) => _service.getJob(id);

  Future<bool> _guard(Future<void> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<XFile?> _pick() =>
      _picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);

  // ---- Saved / Recent ----
  Future<bool> toggleSaved(PaintFormulaModel f, bool currentlySaved) =>
      _guard(() => _service.toggleSaved(f, currentlySaved));

  Future<bool> removeSaved(String formulaId) => _guard(() => _service.removeSaved(formulaId));

  /// Never blocks or shows errors; "recent" is a convenience only.
  Future<void> recordRecent(PaintFormulaModel f) async {
    try {
      await _service.recordRecent(f);
    } catch (_) {}
  }

  // ---- Custom formulas ----
  Future<void> pickCustomPhoto() async {
    customPhoto = await _pick() ?? customPhoto;
    notifyListeners();
  }

  Future<bool> addCustom(String colorName, String unit, List<FormulaComponentModel> components) async {
    final ok = await _guard(() => _service.addCustom(
        colorName: colorName, unit: unit, components: components, photo: customPhoto));
    if (ok) {
      customPhoto = null;
      notifyListeners();
    }
    return ok;
  }

  Future<bool> deleteCustom(String id) => _guard(() => _service.deleteCustom(id));

  // ---- Manual paint jobs ----
  void clearJobPhotos() {
    beforePhoto = null;
    afterPhoto = null;
    error = null;
  }

  Future<void> pickBefore() async {
    beforePhoto = await _pick() ?? beforePhoto;
    notifyListeners();
  }

  Future<void> pickAfter() async {
    afterPhoto = await _pick() ?? afterPhoto;
    notifyListeners();
  }

  Future<bool> addManualJob({
    required String vehicle,
    required String colorCode,
    required String brandName,
    required String productLineName,
    required String quantityText,
    required String notes,
  }) async {
    final ok = await _guard(() => _service.addManualJob(
          vehicle: vehicle,
          colorCode: colorCode,
          brandName: brandName,
          productLineName: productLineName,
          quantityText: quantityText,
          notes: notes,
          before: beforePhoto,
          after: afterPhoto,
        ));
    if (ok) {
      clearJobPhotos();
      notifyListeners();
    }
    return ok;
  }
  
  // ---- Offline Saved Formulas + Synchronize Offline Records ----
  Future<bool> offlineEnabled() => _service.offlineEnabled();
  Future<void> setOfflineEnabled(bool v) => _service.setOfflineEnabled(v);
  Future<List<OfflineFormulaModel>> offlineFormulas() => _service.offlineFormulas();
  Future<void> removeOfflineFormula(String id) => _service.removeOfflineFormula(id);
  Future<int> pendingCount() => _service.pendingCount();

  /// Returns a message to show the user.
  Future<String> downloadForOffline(PaintFormulaModel f) async {
    try {
      if (!await _service.offlineEnabled()) {
        return 'Turn on "Allow offline access" first (Library > Offline formulas).';
      }
      if (!f.exportAllowed) return 'The source of this formula does not allow offline download.';
      await _service.downloadFormula(f);
      return 'Downloaded. Available offline for 24 hours.';
    } catch (e) {
      return 'Could not download: $e';
    }
  }

  Future<String> syncOfflineRecords() async {
    try {
      final r = await _service.syncOfflineRecords();
      if (r.failed > 0) {
        return 'Synchronized ${r.sent}. ${r.failed} still waiting. Check your connection and try again.';
      }
      return r.sent == 0 ? 'Nothing to synchronize.' : 'Synchronized ${r.sent} record(s).';
    } catch (e) {
      return 'Sync failed: $e';
    }
  }
}