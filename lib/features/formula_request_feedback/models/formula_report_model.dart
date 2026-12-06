import '../../../core/utils/time_utils.dart';

class FormulaReportModel {
  final String id, userId, formulaId, formulaLabel, issueType, message, status, adminResponse;
  final String? photoUrl;
  final int formulaVersion;
  final DateTime? createdAt;

  const FormulaReportModel({
    this.id = '',
    required this.userId,
    required this.formulaId,
    required this.formulaLabel,
    required this.issueType,
    required this.message,
    this.formulaVersion = 1,
    this.photoUrl,
    this.status = 'Open', // Open, Under Review, Resolved, Dismissed
    this.adminResponse = '',
    this.createdAt,
  });

  factory FormulaReportModel.fromMap(String id, Map<String, dynamic> m) => FormulaReportModel(
        id: id,
        userId: m['userId'] ?? '',
        formulaId: m['formulaId'] ?? '',
        formulaLabel: m['formulaLabel'] ?? '',
        issueType: m['issueType'] ?? '',
        message: m['message'] ?? '',
        formulaVersion: (m['formulaVersion'] ?? 1).toInt(),
        photoUrl: m['photoUrl'],
        status: m['status'] ?? 'Open',
        adminResponse: m['adminResponse'] ?? '',
        createdAt: dateFromMillis(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'formulaId': formulaId,
        'formulaLabel': formulaLabel,
        'formulaVersion': formulaVersion,
        'issueType': issueType,
        'message': message,
        'photoUrl': photoUrl,
        'status': status,
      };

  String get dateText => dateLabel(createdAt);
}