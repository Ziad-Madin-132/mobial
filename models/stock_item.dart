class StockItem {
  const StockItem({
    required this.id,
    required this.name,
    required this.current,
    required this.max,
    required this.unit,
  });

  final String id;
  final String name;
  final int current;
  final int max;
  final String unit;

  bool get isLowStock => current <= max;

  factory StockItem.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {
    return StockItem(
      id: id,
      name: data['name'] ?? '',
      current: (data['quantity'] ?? 0) as int,
      max: (data['minimumQuantity'] ?? 0) as int,
      unit: data['unit'] ?? 'قطعة',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': current,
      'minimumQuantity': max,
      'unit': unit,
    };
  }
}