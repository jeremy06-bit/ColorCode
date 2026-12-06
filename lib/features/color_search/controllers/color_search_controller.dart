import 'package:flutter/foundation.dart';
import '../../formula_code_guide/models/paint_formula_model.dart';
import '../models/color_variant_model.dart';
import '../models/factory_color_model.dart';
import '../models/vehicle_model.dart';
import '../services/color_search_service.dart';
import 'package:image_picker/image_picker.dart';
import '../services/label_ocr_service.dart';

class ColorSearchController extends ChangeNotifier {
  ColorSearchController(this._service);
  final ColorSearchService _service;

  bool busy = false;
  String? error;

  // ---- Search by Factory Color Code ----
  List<FactoryColorModel> codeResults = [];
  bool codeSearched = false;

  Future<void> searchByCode(String code) async {
    if (code.trim().isEmpty) return;
    await _run(() async {
      codeResults = await _service.searchByCode(code);
      codeSearched = true;
    });
  }

  // ---- Browse Colors by Vehicle ----
  List<VehicleModel> _vehicles = [];
  String? make, model, year;
  List<FactoryColorModel> vehicleResults = [];
  bool vehicleSearched = false;

  List<String> get makes => ({for (final v in _vehicles) v.make}.toList()..sort());
  List<String> get models =>
      ({for (final v in _vehicles) if (v.make == make) v.model}.toList()..sort());
  List<String> get years => ({
        for (final v in _vehicles)
          if (v.make == make && v.model == model) v.year
      }.toList()
        ..sort());

  Future<void> loadVehicles() async {
    await _run(() async => _vehicles = await _service.fetchVehicles());
  }

  void selectMake(String? m) {
    make = m; model = null; year = null;
    vehicleResults = []; vehicleSearched = false;
    notifyListeners();
  }

  void selectModel(String? m) {
    model = m; year = null;
    vehicleResults = []; vehicleSearched = false;
    notifyListeners();
  }

  void selectYear(String? y) {
    year = y;
    vehicleResults = []; vehicleSearched = false;
    notifyListeners();
  }

  Future<void> browseColors() async {
    if (make == null || model == null || year == null) return;
    await _run(() async {
      final ids = _vehicles
          .where((v) => v.make == make && v.model == model && v.year == year)
          .map((v) => v.id);
      final merged = <String, FactoryColorModel>{};
      for (final id in ids) {
        for (final c in await _service.colorsForVehicle(id)) {
          merged[c.id] = c;
        }
      }
      vehicleResults = merged.values.toList();
      vehicleSearched = true;
    });
  }

  // ---- Color Variant Finder ----
  Future<FactoryColorModel?> getColor(String id) => _service.getColor(id);
  Stream<List<ColorVariantModel>> variants(String colorId) => _service.watchVariants(colorId);
  Stream<List<PaintFormulaModel>> publishedFormulas(String colorId) =>
      _service.watchPublishedFormulas(colorId);

  Future<void> _run(Future<void> Function() action) async {
    busy = true; error = null; notifyListeners();
    try {
      await action();
    } catch (e) {
      error = e.toString();
    } finally {
      busy = false; notifyListeners();
    }
  }
  
  // ---- Scan Factory Color Code ----
  final _picker = ImagePicker();
  XFile? labelPhoto;
  bool scanning = false;
  String? scanError;
  String scannedText = '';
  List<String> candidates = [];

  void clearScan() {
    labelPhoto = null;
    scanning = false;
    scanError = null;
    scannedText = '';
    candidates = [];
    notifyListeners();
  }

  Future<void> pickLabel({bool camera = false}) async {
    final f = await _picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1800,
      imageQuality: 90,
    );
    if (f == null) return;
    labelPhoto = f;
    scannedText = '';
    candidates = [];
    scanError = null;
    notifyListeners();
  }

  Future<void> readLabel() async {
    final f = labelPhoto;
    if (f == null) return;
    scanning = true;
    scanError = null;
    notifyListeners();
    try {
      scannedText = await recognizeLabelText(f);
      candidates = ColorSearchService.extractCodeCandidates(scannedText);
      if (scannedText.trim().isEmpty) {
        scanError = 'No text was found. Try a closer, sharper photo, or type the code.';
      }
    } catch (e) {
      scanError = 'Could not read the label: $e';
    }
    scanning = false;
    notifyListeners();
  }
}