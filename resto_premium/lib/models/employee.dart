import 'package:uuid/uuid.dart';

enum EmployeeRole { manager, serveur, cuisinier, caissier }

extension EmployeeRoleX on EmployeeRole {
  String get label {
    switch (this) {
      case EmployeeRole.manager:
        return 'Manager';
      case EmployeeRole.serveur:
        return 'Serveur(se)';
      case EmployeeRole.cuisinier:
        return 'Cuisinier(ère)';
      case EmployeeRole.caissier:
        return 'Caissier(ère)';
    }
  }
}

class Employee {
  final String id;
  String name;
  EmployeeRole role;
  String phone;
  bool active;
  bool clockedIn;
  DateTime? lastClockIn;

  Employee({
    String? id,
    required this.name,
    required this.role,
    this.phone = '',
    this.active = true,
    this.clockedIn = false,
    this.lastClockIn,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role.index,
        'phone': phone,
        'active': active,
        'clockedIn': clockedIn,
        'lastClockIn': lastClockIn?.toIso8601String(),
      };

  factory Employee.fromJson(Map<String, dynamic> j) => Employee(
        id: j['id'] as String,
        name: j['name'] as String,
        role: EmployeeRole.values[j['role'] as int? ?? 1],
        phone: j['phone'] as String? ?? '',
        active: j['active'] as bool? ?? true,
        clockedIn: j['clockedIn'] as bool? ?? false,
        lastClockIn: j['lastClockIn'] != null
            ? DateTime.parse(j['lastClockIn'] as String)
            : null,
      );
}
