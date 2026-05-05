import 'package:uuid/uuid.dart';

class Dish {
  final String id;
  String name;
  String description;
  double price;
  String category;
  String emoji;
  bool available;

  Dish({
    String? id,
    required this.name,
    this.description = '',
    required this.price,
    required this.category,
    this.emoji = '🍽️',
    this.available = true,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'category': category,
        'emoji': emoji,
        'available': available,
      };

  factory Dish.fromJson(Map<String, dynamic> j) => Dish(
        id: j['id'] as String,
        name: j['name'] as String,
        description: j['description'] as String? ?? '',
        price: (j['price'] as num).toDouble(),
        category: j['category'] as String,
        emoji: j['emoji'] as String? ?? '🍽️',
        available: j['available'] as bool? ?? true,
      );
}
