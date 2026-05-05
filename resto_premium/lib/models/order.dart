import 'package:uuid/uuid.dart';

enum OrderStatus { enCours, prete, servie, payee, annulee }

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.enCours:
        return 'En cours';
      case OrderStatus.prete:
        return 'Prête';
      case OrderStatus.servie:
        return 'Servie';
      case OrderStatus.payee:
        return 'Payée';
      case OrderStatus.annulee:
        return 'Annulée';
    }
  }
}

enum PaymentMethod { especes, carte, mobileMoney, virement }

extension PaymentMethodX on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.especes:
        return 'Espèces';
      case PaymentMethod.carte:
        return 'Carte bancaire';
      case PaymentMethod.mobileMoney:
        return 'Mobile Money';
      case PaymentMethod.virement:
        return 'Virement';
    }
  }
}

class OrderItem {
  final String dishId;
  final String dishName;
  final double unitPrice;
  int quantity;
  String? note;

  OrderItem({
    required this.dishId,
    required this.dishName,
    required this.unitPrice,
    this.quantity = 1,
    this.note,
  });

  double get total => unitPrice * quantity;

  Map<String, dynamic> toJson() => {
        'dishId': dishId,
        'dishName': dishName,
        'unitPrice': unitPrice,
        'quantity': quantity,
        'note': note,
      };

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        dishId: j['dishId'] as String,
        dishName: j['dishName'] as String,
        unitPrice: (j['unitPrice'] as num).toDouble(),
        quantity: j['quantity'] as int? ?? 1,
        note: j['note'] as String?,
      );
}

class Order {
  final String id;
  final int number;
  String? tableId;
  int? tableNumber;
  List<OrderItem> items;
  OrderStatus status;
  PaymentMethod? paymentMethod;
  DateTime createdAt;
  DateTime? paidAt;
  String? employeeId;
  String? employeeName;
  String? customerName;

  Order({
    String? id,
    required this.number,
    this.tableId,
    this.tableNumber,
    List<OrderItem>? items,
    this.status = OrderStatus.enCours,
    this.paymentMethod,
    DateTime? createdAt,
    this.paidAt,
    this.employeeId,
    this.employeeName,
    this.customerName,
  })  : id = id ?? const Uuid().v4(),
        items = items ?? [],
        createdAt = createdAt ?? DateTime.now();

  double get subtotal => items.fold(0.0, (s, i) => s + i.total);
  double get tax => subtotal * 0.18; // TVA 18%
  double get total => subtotal + tax;

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'tableId': tableId,
        'tableNumber': tableNumber,
        'items': items.map((i) => i.toJson()).toList(),
        'status': status.index,
        'paymentMethod': paymentMethod?.index,
        'createdAt': createdAt.toIso8601String(),
        'paidAt': paidAt?.toIso8601String(),
        'employeeId': employeeId,
        'employeeName': employeeName,
        'customerName': customerName,
      };

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: j['id'] as String,
        number: j['number'] as int,
        tableId: j['tableId'] as String?,
        tableNumber: j['tableNumber'] as int?,
        items: (j['items'] as List? ?? [])
            .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        status: OrderStatus.values[j['status'] as int? ?? 0],
        paymentMethod: j['paymentMethod'] != null
            ? PaymentMethod.values[j['paymentMethod'] as int]
            : null,
        createdAt: DateTime.parse(j['createdAt'] as String),
        paidAt: j['paidAt'] != null
            ? DateTime.parse(j['paidAt'] as String)
            : null,
        employeeId: j['employeeId'] as String?,
        employeeName: j['employeeName'] as String?,
        customerName: j['customerName'] as String?,
      );
}
