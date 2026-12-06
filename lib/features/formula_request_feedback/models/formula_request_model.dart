import '../../../core/utils/time_utils.dart';

class FormulaRequestModel {
  final String id, userId, make, model, year, colorCode, preferredBrand, status;
  final String adminResponse, publishedFormulaId;
  final String? photoUrl;
  final DateTime? createdAt;

  const FormulaRequestModel({
    this.id = '',
    required this.userId,
    required this.make,
    required this.model,
    required this.year,
    this.colorCode = '',
    this.preferredBrand = '',
    this.photoUrl,
    this.status = 'Pending', // Pending, Under Review, Approved, Rejected, Completed
    this.adminResponse = '',
    this.publishedFormulaId = '',
    this.createdAt,
  });

  factory FormulaRequestModel.fromMap(String id, Map<String, dynamic> m) => FormulaRequestModel(
        id: id,
        userId: m['userId'] ?? '',
        make: m['make'] ?? '',
        model: m['model'] ?? '',
        year: m['year'] ?? '',
        colorCode: m['colorCode'] ?? '',
        preferredBrand: m['preferredBrand'] ?? '',
        photoUrl: m['photoUrl'],
        status: m['status'] ?? 'Pending',
        adminResponse: m['adminResponse'] ?? '',
        publishedFormulaId: m['publishedFormulaId'] ?? '',
        createdAt: dateFromMillis(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'make': make,
        'model': model,
        'year': year,
        'colorCode': colorCode,
        'preferredBrand': preferredBrand,
        'photoUrl': photoUrl,
        'status': status,
      };

  String get vehicle => '$make $model $year'.trim();
  String get dateText => dateLabel(createdAt);
}