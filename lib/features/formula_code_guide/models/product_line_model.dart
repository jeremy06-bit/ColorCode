class ProductLineModel {
  final String id, brandId, name, tdsSource;
  final double reducerRatio, hardenerRatio; // parts per 1 part paint, from the brand's TDS

  const ProductLineModel({
    required this.id,
    required this.brandId,
    required this.name,
    this.tdsSource = '',
    this.reducerRatio = 0,
    this.hardenerRatio = 0,
  });

  factory ProductLineModel.fromMap(String id, Map<String, dynamic> m) => ProductLineModel(
        id: id,
        brandId: m['brandId'] ?? '',
        name: m['name'] ?? '',
        tdsSource: m['tdsSource'] ?? '',
        reducerRatio: (m['reducerRatio'] ?? 0).toDouble(),
        hardenerRatio: (m['hardenerRatio'] ?? 0).toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'brandId': brandId,
        'name': name,
        'tdsSource': tdsSource,
        'reducerRatio': reducerRatio,
        'hardenerRatio': hardenerRatio,
      };
}