class FactoryColorModel {
  final String id, code, name;
  final List<String> vehicleIds;
  const FactoryColorModel({
    required this.id, required this.code, required this.name, this.vehicleIds = const [],
  });

  factory FactoryColorModel.fromMap(String id, Map<String, dynamic> m) => FactoryColorModel(
        id: id,
        code: m['code'] ?? '',
        name: m['name'] ?? '',
        vehicleIds: List<String>.from(m['vehicleIds'] ?? const []),
      );

  String get label => '$code · $name';
}