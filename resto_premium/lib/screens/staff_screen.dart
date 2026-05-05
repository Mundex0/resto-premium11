import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/employee.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/premium_card.dart';

class StaffScreen extends StatelessWidget {
  const StaffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, app, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Personnel'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle, color: AppColors.gold),
                onPressed: () => _edit(context, app),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: app.employees.isEmpty
                ? const EmptyHint(
                    message: 'Aucun employé. Ajoutez-en avec +.',
                    icon: Icons.people_outline,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: app.employees.length,
                    itemBuilder: (_, i) {
                      final e = app.employees[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: PremiumCard(
                          onTap: () => _edit(context, app, emp: e),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  gradient: AppColors.goldGradient,
                                  borderRadius:
                                      BorderRadius.circular(14),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  e.name
                                      .split(' ')
                                      .map((p) => p.isNotEmpty
                                          ? p[0].toUpperCase()
                                          : '')
                                      .take(2)
                                      .join(),
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      e.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      e.role.label,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                    if (e.lastClockIn != null)
                                      Text(
                                        'Dernier pointage : ${Fmt.dateTime(e.lastClockIn!)}',
                                        style: const TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 11,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: e.clockedIn,
                                activeColor: AppColors.gold,
                                onChanged: (_) => app.toggleClock(e.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }

  void _edit(BuildContext context, AppState app, {Employee? emp}) {
    final n = TextEditingController(text: emp?.name);
    final p = TextEditingController(text: emp?.phone);
    EmployeeRole role = emp?.role ?? EmployeeRole.serveur;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(emp == null ? 'Nouvel employé' : 'Modifier'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: n,
                decoration: const InputDecoration(labelText: 'Nom complet'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: p,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Téléphone'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<EmployeeRole>(
                value: role,
                dropdownColor: AppColors.surface,
                items: EmployeeRole.values
                    .map((r) =>
                        DropdownMenuItem(value: r, child: Text(r.label)))
                    .toList(),
                onChanged: (v) => setS(() => role = v ?? role),
                decoration: const InputDecoration(labelText: 'Rôle'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            if (emp != null)
              TextButton(
                onPressed: () {
                  app.deleteEmployee(emp.id);
                  Navigator.pop(ctx);
                },
                child: const Text('Supprimer',
                    style: TextStyle(color: AppColors.danger)),
              ),
            ElevatedButton(
              onPressed: () {
                if (n.text.trim().isEmpty) return;
                if (emp == null) {
                  app.addEmployee(Employee(
                    name: n.text.trim(),
                    role: role,
                    phone: p.text.trim(),
                  ));
                } else {
                  emp
                    ..name = n.text.trim()
                    ..role = role
                    ..phone = p.text.trim();
                  app.updateEmployee(emp);
                }
                Navigator.pop(ctx);
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
