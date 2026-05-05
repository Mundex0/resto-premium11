import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dish.dart';
import '../models/employee.dart';
import '../models/order.dart';
import '../models/restaurant_table.dart';
import '../models/stock_item.dart';

/// Etat global de l'application — persistance via SharedPreferences (JSON).
class AppState extends ChangeNotifier {
  // Données
  List<Dish> dishes = [];
  List<RestaurantTable> tables = [];
  List<Order> orders = [];
  List<StockItem> stock = [];
  List<Employee> employees = [];
  String restaurantName = 'Le Gourmet Doré';
  String currency = 'FCFA';
  int _orderCounter = 1;

  bool _loaded = false;
  bool get loaded => _loaded;

  // Catégories par défaut du menu
  static const List<String> defaultCategories = [
    'Entrées',
    'Plats',
    'Grillades',
    'Desserts',
    'Boissons',
    'Cocktails',
  ];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('app_state_v1');
    if (raw == null) {
      _seedDemo();
      await save();
    } else {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        restaurantName = data['restaurantName'] as String? ?? restaurantName;
        currency = data['currency'] as String? ?? currency;
        _orderCounter = data['orderCounter'] as int? ?? 1;
        dishes = (data['dishes'] as List? ?? [])
            .map((e) => Dish.fromJson(e as Map<String, dynamic>))
            .toList();
        tables = (data['tables'] as List? ?? [])
            .map((e) => RestaurantTable.fromJson(e as Map<String, dynamic>))
            .toList();
        orders = (data['orders'] as List? ?? [])
            .map((e) => Order.fromJson(e as Map<String, dynamic>))
            .toList();
        stock = (data['stock'] as List? ?? [])
            .map((e) => StockItem.fromJson(e as Map<String, dynamic>))
            .toList();
        employees = (data['employees'] as List? ?? [])
            .map((e) => Employee.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        debugPrint('Erreur de chargement: $e');
        _seedDemo();
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'restaurantName': restaurantName,
      'currency': currency,
      'orderCounter': _orderCounter,
      'dishes': dishes.map((d) => d.toJson()).toList(),
      'tables': tables.map((t) => t.toJson()).toList(),
      'orders': orders.map((o) => o.toJson()).toList(),
      'stock': stock.map((s) => s.toJson()).toList(),
      'employees': employees.map((e) => e.toJson()).toList(),
    };
    await prefs.setString('app_state_v1', jsonEncode(data));
  }

  // === MENU ===
  List<String> get categories {
    final s = <String>{...defaultCategories, ...dishes.map((d) => d.category)};
    return s.toList();
  }

  void addDish(Dish d) {
    dishes.add(d);
    save();
    notifyListeners();
  }

  void updateDish(Dish d) {
    final i = dishes.indexWhere((x) => x.id == d.id);
    if (i != -1) dishes[i] = d;
    save();
    notifyListeners();
  }

  void deleteDish(String id) {
    dishes.removeWhere((d) => d.id == id);
    save();
    notifyListeners();
  }

  // === TABLES ===
  void addTable(RestaurantTable t) {
    tables.add(t);
    save();
    notifyListeners();
  }

  void updateTable(RestaurantTable t) {
    final i = tables.indexWhere((x) => x.id == t.id);
    if (i != -1) tables[i] = t;
    save();
    notifyListeners();
  }

  void deleteTable(String id) {
    tables.removeWhere((t) => t.id == id);
    save();
    notifyListeners();
  }

  void setTableStatus(String tableId, TableStatus s) {
    final t = tables.firstWhere((x) => x.id == tableId);
    t.status = s;
    if (s == TableStatus.libre) t.currentOrderId = null;
    save();
    notifyListeners();
  }

  // === COMMANDES ===
  Order createOrder({String? tableId, String? employeeId}) {
    RestaurantTable? table;
    if (tableId != null) {
      table = tables.firstWhere((t) => t.id == tableId);
    }
    Employee? emp;
    if (employeeId != null) {
      emp = employees.firstWhere((e) => e.id == employeeId);
    }
    final order = Order(
      number: _orderCounter++,
      tableId: tableId,
      tableNumber: table?.number,
      employeeId: emp?.id,
      employeeName: emp?.name,
    );
    orders.add(order);
    if (table != null) {
      table.status = TableStatus.occupee;
      table.currentOrderId = order.id;
    }
    save();
    notifyListeners();
    return order;
  }

  void addItemToOrder(String orderId, OrderItem item) {
    final o = orders.firstWhere((x) => x.id == orderId);
    final existing = o.items.indexWhere(
      (i) => i.dishId == item.dishId && i.note == item.note,
    );
    if (existing != -1) {
      o.items[existing].quantity += item.quantity;
    } else {
      o.items.add(item);
    }
    save();
    notifyListeners();
  }

  void removeItemFromOrder(String orderId, int idx) {
    final o = orders.firstWhere((x) => x.id == orderId);
    if (idx >= 0 && idx < o.items.length) {
      o.items.removeAt(idx);
    }
    save();
    notifyListeners();
  }

  void updateItemQuantity(String orderId, int idx, int qty) {
    final o = orders.firstWhere((x) => x.id == orderId);
    if (idx >= 0 && idx < o.items.length) {
      if (qty <= 0) {
        o.items.removeAt(idx);
      } else {
        o.items[idx].quantity = qty;
      }
    }
    save();
    notifyListeners();
  }

  void setOrderStatus(String orderId, OrderStatus s) {
    final o = orders.firstWhere((x) => x.id == orderId);
    o.status = s;
    save();
    notifyListeners();
  }

  void payOrder(String orderId, PaymentMethod method) {
    final o = orders.firstWhere((x) => x.id == orderId);
    o.status = OrderStatus.payee;
    o.paymentMethod = method;
    o.paidAt = DateTime.now();
    if (o.tableId != null) {
      final t = tables.firstWhere((x) => x.id == o.tableId);
      t.status = TableStatus.sale;
      t.currentOrderId = null;
    }
    save();
    notifyListeners();
  }

  void cancelOrder(String orderId) {
    final o = orders.firstWhere((x) => x.id == orderId);
    o.status = OrderStatus.annulee;
    if (o.tableId != null) {
      final t = tables.firstWhere((x) => x.id == o.tableId);
      t.status = TableStatus.libre;
      t.currentOrderId = null;
    }
    save();
    notifyListeners();
  }

  // === STOCK ===
  void addStock(StockItem s) {
    stock.add(s);
    save();
    notifyListeners();
  }

  void updateStock(StockItem s) {
    final i = stock.indexWhere((x) => x.id == s.id);
    if (i != -1) stock[i] = s;
    save();
    notifyListeners();
  }

  void deleteStock(String id) {
    stock.removeWhere((x) => x.id == id);
    save();
    notifyListeners();
  }

  void adjustStock(String id, double delta) {
    final s = stock.firstWhere((x) => x.id == id);
    s.quantity = (s.quantity + delta).clamp(0, double.infinity);
    save();
    notifyListeners();
  }

  // === PERSONNEL ===
  void addEmployee(Employee e) {
    employees.add(e);
    save();
    notifyListeners();
  }

  void updateEmployee(Employee e) {
    final i = employees.indexWhere((x) => x.id == e.id);
    if (i != -1) employees[i] = e;
    save();
    notifyListeners();
  }

  void deleteEmployee(String id) {
    employees.removeWhere((e) => e.id == id);
    save();
    notifyListeners();
  }

  void toggleClock(String id) {
    final e = employees.firstWhere((x) => x.id == id);
    e.clockedIn = !e.clockedIn;
    if (e.clockedIn) e.lastClockIn = DateTime.now();
    save();
    notifyListeners();
  }

  // === STATISTIQUES ===
  List<Order> ordersOnDay(DateTime day) {
    return orders.where((o) {
      if (o.status != OrderStatus.payee || o.paidAt == null) return false;
      final d = o.paidAt!;
      return d.year == day.year &&
          d.month == day.month &&
          d.day == day.day;
    }).toList();
  }

  double salesOnDay(DateTime day) =>
      ordersOnDay(day).fold(0.0, (s, o) => s + o.total);

  double get todaySales => salesOnDay(DateTime.now());
  int get todayOrdersCount => ordersOnDay(DateTime.now()).length;

  double get weekSales {
    final now = DateTime.now();
    double total = 0;
    for (int i = 0; i < 7; i++) {
      total += salesOnDay(now.subtract(Duration(days: i)));
    }
    return total;
  }

  Map<String, int> topDishesThisMonth() {
    final now = DateTime.now();
    final map = <String, int>{};
    for (final o in orders) {
      if (o.status != OrderStatus.payee || o.paidAt == null) continue;
      if (o.paidAt!.year != now.year || o.paidAt!.month != now.month) continue;
      for (final i in o.items) {
        map[i.dishName] = (map[i.dishName] ?? 0) + i.quantity;
      }
    }
    return map;
  }

  // === DEMO ===
  void _seedDemo() {
    dishes = [
      Dish(name: 'Salade César', description: 'Salade, parmesan, croûtons', price: 4500, category: 'Entrées', emoji: '🥗'),
      Dish(name: 'Soupe du jour', description: 'Soupe maison', price: 3000, category: 'Entrées', emoji: '🍲'),
      Dish(name: 'Bruschetta', description: 'Pain grillé tomate basilic', price: 3500, category: 'Entrées', emoji: '🍞'),
      Dish(name: 'Poulet Yassa', description: 'Poulet, oignons, citron', price: 6500, category: 'Plats', emoji: '🍗'),
      Dish(name: 'Thieboudienne', description: 'Riz au poisson', price: 7000, category: 'Plats', emoji: '🐟'),
      Dish(name: 'Mafé', description: 'Sauce arachide, viande', price: 6000, category: 'Plats', emoji: '🍛'),
      Dish(name: 'Brochettes de boeuf', description: 'Servies avec frites', price: 8000, category: 'Grillades', emoji: '🍖'),
      Dish(name: 'Tilapia grillé', description: 'Poisson frais grillé', price: 7500, category: 'Grillades', emoji: '🐠'),
      Dish(name: 'Tiramisu', description: 'Dessert italien', price: 3500, category: 'Desserts', emoji: '🍰'),
      Dish(name: 'Glace 3 boules', description: 'Vanille, choco, fraise', price: 2500, category: 'Desserts', emoji: '🍨'),
      Dish(name: 'Coca-Cola 33cl', description: '', price: 1000, category: 'Boissons', emoji: '🥤'),
      Dish(name: 'Eau minérale 50cl', description: '', price: 500, category: 'Boissons', emoji: '💧'),
      Dish(name: 'Jus de bissap', description: 'Frais maison', price: 1500, category: 'Boissons', emoji: '🍹'),
      Dish(name: 'Mojito', description: 'Rhum, menthe, citron vert', price: 4500, category: 'Cocktails', emoji: '🍸'),
    ];

    tables = List.generate(
      8,
      (i) => RestaurantTable(number: i + 1, seats: i < 4 ? 4 : 6),
    );

    stock = [
      StockItem(name: 'Riz', unit: 'kg', quantity: 25, minQuantity: 10, unitCost: 800, category: 'Sec'),
      StockItem(name: 'Poulet', unit: 'kg', quantity: 8, minQuantity: 5, unitCost: 3000, category: 'Viandes'),
      StockItem(name: 'Tilapia', unit: 'kg', quantity: 3, minQuantity: 4, unitCost: 4000, category: 'Poissons'),
      StockItem(name: 'Tomates', unit: 'kg', quantity: 12, minQuantity: 5, unitCost: 700, category: 'Légumes'),
      StockItem(name: 'Oignons', unit: 'kg', quantity: 15, minQuantity: 5, unitCost: 600, category: 'Légumes'),
      StockItem(name: 'Coca 33cl', unit: 'pcs', quantity: 48, minQuantity: 24, unitCost: 400, category: 'Boissons'),
      StockItem(name: 'Eau 50cl', unit: 'pcs', quantity: 30, minQuantity: 20, unitCost: 200, category: 'Boissons'),
    ];

    employees = [
      Employee(name: 'Aïssa Diop', role: EmployeeRole.manager, phone: '+221 77 123 45 67'),
      Employee(name: 'Moussa Ndiaye', role: EmployeeRole.serveur, phone: '+221 77 234 56 78'),
      Employee(name: 'Fatou Sow', role: EmployeeRole.serveur, phone: '+221 77 345 67 89'),
      Employee(name: 'Cheikh Ba', role: EmployeeRole.cuisinier, phone: '+221 77 456 78 90'),
      Employee(name: 'Awa Fall', role: EmployeeRole.caissier, phone: '+221 77 567 89 01'),
    ];
  }
}
