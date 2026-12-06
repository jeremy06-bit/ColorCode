class PaintJobModel {
  final String id, type; // type: 'mixing' | 'manual'
  final String vehicle, colorCode, variantName, brandName, productLineName;
  final String notes, quantityText, source, baseUnit;
  final String? beforePhotoUrl, afterPhotoUrl;
  final double baseAmount;
  final int formulaVersion;
  final bool isDemo;
  final List<Map<String, dynamic>> steps;
  final DateTime? createdAt;

  const PaintJobModel({
    required this.id,
    required this.type,
    this.vehicle = '',
    this.colorCode = '',
    this.variantName = '',
    this.brandName = '',
    this.productLineName = '',
    this.notes = '',
    this.quantityText = '',
    this.source = '',
    this.baseUnit = '',
    this.beforePhotoUrl,
    this.afterPhotoUrl,
    this.baseAmount = 0,
    this.formulaVersion = 0,
    this.isDemo = false,
    this.steps = const [],
    this.createdAt,
  });

  /// createdAt arrives as milliseconds (the service converts the Firestore Timestamp).
  factory PaintJobModel.fromMap(String id, Map<String, dynamic> m) => PaintJobModel(
        id: id,
        type: m['type'] ?? 'mixing',
        vehicle: m['vehicle'] ?? '',
        colorCode: m['colorCode'] ?? '',
        variantName: m['variantName'] ?? '',
        brandName: m['brandName'] ?? '',
        productLineName: m['productLineName'] ?? '',
        notes: m['notes'] ?? '',
        quantityText: m['quantityText'] ?? '',
        source: m['source'] ?? '',
        baseUnit: m['baseUnit'] ?? '',
        beforePhotoUrl: m['beforePhotoUrl'],
        afterPhotoUrl: m['afterPhotoUrl'],
        baseAmount: (m['baseAmount'] ?? 0).toDouble(),
        formulaVersion: (m['formulaVersion'] ?? 0).toInt(),
        isDemo: m['isDemo'] ?? false,
        steps: ((m['steps'] ?? []) as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
        createdAt: m['createdAt'] is int
            ? DateTime.fromMillisecondsSinceEpoch(m['createdAt'] as int)
            : null,
      );

  bool get isMixing => type == 'mixing';

  String get title => [colorCode, '$brandName $productLineName'.trim()]
      .where((s) => s.isNotEmpty)
      .join(' · ');

  String get dateLabel {
    final d = createdAt;
    if (d == null) return 'Saving...';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }
}