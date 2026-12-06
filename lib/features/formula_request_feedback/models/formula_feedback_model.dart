import '../../../core/utils/time_utils.dart';

class FormulaFeedbackModel {
  final String id, userId, formulaId, formulaLabel, message, status, adminResponse;
  final int formulaVersion;
  final DateTime? createdAt;

  const FormulaFeedbackModel({
    this.id = '',
    required this.userId,
    required this.formulaId,
    required this.formulaLabel,
    required this.message,
    this.formulaVersion = 1,
    this.status = 'Open', // Open, Under Review, Resolved, Dismissed
    this.adminResponse = '',
    this.createdAt,
  });

  factory FormulaFeedbackModel.fromMap(String id, Map<String, dynamic> m) => FormulaFeedbackModel(
        id: id,
        userId: m['userId'] ?? '',
        formulaId: m['formulaId'] ?? '',
        formulaLabel: m['formulaLabel'] ?? '',
        message: m['message'] ?? '',
        formulaVersion: (m['formulaVersion'] ?? 1).toInt(),
        status: m['status'] ?? 'Open',
        adminResponse: m['adminResponse'] ?? '',
        createdAt: dateFromMillis(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'formulaId': formulaId,
        'formulaLabel': formulaLabel,
        'formulaVersion': formulaVersion,
        'message': message,
        'status': status,
      };

  String get dateText => dateLabel(createdAt);
}