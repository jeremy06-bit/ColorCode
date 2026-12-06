class VehicleModel {
  final String id, make, model, year, market;
  const VehicleModel({
    required this.id, required this.make, required this.model,
    required this.year, this.market = '',
  });

  factory VehicleModel.fromMap(String id, Map<String, dynamic> m) => VehicleModel(
        id: id,
        make: m['make'] ?? '',
        model: m['model'] ?? '',
        year: m['year'] ?? '',
        market: m['market'] ?? '',
      );

  String get label => '$make $model $year';
}