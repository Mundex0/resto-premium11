import 'package:uuid/uuid.dart';

enum TableStatus { libre, occupee, reservee, sale }

extension TableStatusX on TableStatus {
  String get label {
    switch (this) {
      case TableStatus.libre:
        return 'Libre';
      case TableStatus.occupee:
        return 'Occupée';
      case TableStatus.reservee:
        return 'Réservée';
      case TableStatus.sale:
        return 'À nettoyer';
    }
  }
}

class RestaurantTable {
  final String id;
  int number;
  int seats;
  TableStatus status;
  String? currentOrderId;

  RestaurantTable({
    String? id,
    required this.number,
    this.seats = 4,
    this.status = TableStatus.libre,
    this.currentOrderId,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'seats': seats,
        'status': status.index,
        'currentOrderId': currentOrderId,
      };

  factory RestaurantTable.fromJson(Map<String, dynamic> j) => RestaurantTable(
        id: j['id'] as String,
        number: j['number'] as int,
        seats: j['seats'] as int? ?? 4,
        status: TableStatus.values[j['status'] as int? ?? 0],
        currentOrderId: j['currentOrderId'] as String?,
      );
}
