import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/services/cloudinary_service.dart';
import '../../../core/utils/time_utils.dart';
import '../models/formula_feedback_model.dart';
import '../models/formula_report_model.dart';
import '../models/formula_request_model.dart';

class FormulaRequestFeedbackService {
  final _db = FirebaseFirestore.instance;

  String get _uid {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) throw StateError('Not signed in');
    return u.uid;
  }

  Future<String?> _upload(XFile? file, String folder) async {
    if (file == null) return null;
    return CloudinaryService.instance.uploadImage(file, folder: folder);
  }

  // ---------- Missing Formula Request + Submit Formula Request ----------
  Future<void> submitRequest(FormulaRequestModel req, {XFile? photo}) async {
    final photoUrl = await _upload(photo, 'colorcode/requests');
    final data = req.toMap()
      ..['photoUrl'] = photoUrl
      ..['createdAt'] = FieldValue.serverTimestamp();
    await _db.collection('formula_requests').add(data);
  }

  // ---------- Formula Feedback ----------
  Future<void> submitFeedback(FormulaFeedbackModel f) =>
      _db.collection('formula_feedback').add({
        ...f.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });

  // ---------- Report Incorrect Formula ----------
  Future<void> submitReport(FormulaReportModel r, {XFile? photo}) async {
    final photoUrl = await _upload(photo, 'colorcode/reports');
    await _db.collection('formula_reports').add({
      ...r.toMap(),
      'photoUrl': photoUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------- Track Request Status + View Admin Response ----------
  // Sorted on the device, so no Firestore index is needed.
  Stream<List<T>> _mine<T>(String col, T Function(String, Map<String, dynamic>) build) =>
      _db.collection(col).where('userId', isEqualTo: _uid).snapshots().map((s) {
        final docs = s.docs.toList()
          ..sort((a, b) => newestFirstKey(b.data()).compareTo(newestFirstKey(a.data())));
        return [for (final d in docs) build(d.id, withMillis(d.data()))];
      });

  Stream<List<FormulaRequestModel>> watchMyRequests() =>
      _mine('formula_requests', FormulaRequestModel.fromMap);
  Stream<List<FormulaFeedbackModel>> watchMyFeedback() =>
      _mine('formula_feedback', FormulaFeedbackModel.fromMap);
  Stream<List<FormulaReportModel>> watchMyReports() =>
      _mine('formula_reports', FormulaReportModel.fromMap);
}