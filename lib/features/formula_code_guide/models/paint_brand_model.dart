class PaintBrandModel {
  final String id, name;
  const PaintBrandModel({required this.id, required this.name});

  factory PaintBrandModel.fromMap(String id, Map<String, dynamic> m) =>
      PaintBrandModel(id: id, name: m['name'] ?? '');
}