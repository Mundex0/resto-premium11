import 'package:uuid/uuid.dart';

class StockItem {
  final String id;
  String name;
  String unit; // kg, L, pièce
  double quantity;
  double minQuantity;
  double unitCost;
  String category;

  StockItem({
    String? id,
    required this.name,
    this.unit = 'kg',
    this.quantity = 0,
    this.minQuantity = 0,
    this.unitCost = 0,
    this.category = 'Général',
  }) : id = id ?? const Uuid().v4();

  bool get isLow => quantity <= minQuantity;
  bool get isOut => quantity <= 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'unit': unit,
        'quantity': quantity,
        'minQuantity': minQuantity,
        'unitCost': unitCost,
        'category': category,
      };

  factory StockItem.fromJson(Map<String, dynamic> j) => StockItem(
        id: j['id'] as String,
        name: j['name'] as String,
        unit: j['unit'] as String? ?? 'kg',
        quantity: (j['quantity'] as num?)?.toDouble() ?? 0,
        minQuantity: (j['minQuantity'] as num?)?.toDouble() ?? 0,
        unitCost: (j['unitCost'] as num?)?.toDouble() ?? 0,
        category: j['category'] as String? ?? 'Général',
      );
}
