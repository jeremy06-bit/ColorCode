class MixingStepModel {
  final String name, unit;
  final double amount, cumulative;
  final bool isAdditive; // true for reducer / hardener

  const MixingStepModel({
    required this.name,
    required this.amount,
    required this.unit,
    required this.cumulative,
    this.isAdditive = false,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'amount': amount,
        'unit': unit,
        'cumulative': cumulative,
        'isAdditive': isAdditive,
      };
}