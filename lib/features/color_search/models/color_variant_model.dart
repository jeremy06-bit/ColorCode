class ColorVariantModel {
  final String id, colorId, description;
  final String? swatchUrl;
  const ColorVariantModel({
    required this.id, required this.colorId, required this.description, this.swatchUrl,
  });

  factory ColorVariantModel.fromMap(String id, Map<String, dynamic> m) => ColorVariantModel(
        id: id,
        colorId: m['colorId'] ?? '',
        description: m['description'] ?? '',
        swatchUrl: m['swatchUrl'],
      );
}