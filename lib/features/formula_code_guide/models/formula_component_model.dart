class FormulaComponentModel {
  final String name, unit;
  final double amount;
  const FormulaComponentModel({required this.name, required this.amount, this.unit = 'g'});

  factory FormulaComponentModel.fromMap(Map<String, dynamic> m) => FormulaComponentModel(
        name: m['name'] ?? '',
        amount: (m['amount'] ?? 0).toDouble(),
        unit: m['unit'] ?? 'g',
      );

  Map<String, dynamic> toMap() => {'name': name, 'amount': amount, 'unit': unit};
}