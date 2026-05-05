import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../models/restaurant_table.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_card.dart';
import 'order_screen.dart';

class TablesScreen extends StatelessWidget {
  const TablesScreen({super.key});

  Color _statusColor(TableStatus s) {
    switch (s) {
      case TableStatus.libre:
        return AppColors.success;
      case TableStatus.occupee:
        return AppColors.gold;
      case TableStatus.reservee:
        return AppColors.info;
      case TableStatus.sale:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, app, _) {
        final tables = [...app.tables]..sort((a, b) => a.number.compareTo(b.number));
        return Scaffold(
          appBar: AppBar(
            title: const Text('Tables'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle, color: AppColors.gold),
                onPressed: () => _addTable(context, app),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: tables.isEmpty
                ? const EmptyHint(
                    message: 'Aucune table. Ajoutez-en avec le bouton +.',
                    icon: Icons.table_restaurant_outlined,
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: tables.length,
                    itemBuilder: (_, i) {
                      final t = tables[i];
                      final c = _statusColor(t.status);
                      return PremiumCard(
                        borderColor: c.withOpacity(0.5),
                        onTap: () => _onTableTap(context, app, t),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: c.withOpacity(0.15),
                                    borderRadius:
                                        BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.table_restaurant,
                                    color: c,
                                    size: 22,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              'Table ${t.number}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${t.seats} couverts',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              t.status.label,
                              style: TextStyle(
                                color: c,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }

  void _onTableTap(BuildContext context, AppState app, RestaurantTable t) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text('Table ${t.number}',
                  style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                '${t.seats} couverts · ${t.status.label}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 22),
              if (t.status == TableStatus.occupee && t.currentOrderId != null)
                GoldButton(
                  fullWidth: true,
                  icon: Icons.receipt_long,
                  label: 'Voir la commande',
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          OrderScreen(orderId: t.currentOrderId!),
                    ));
                  },
                )
              else if (t.status == TableStatus.libre)
                GoldButton(
                  fullWidth: true,
                  icon: Icons.add_shopping_cart,
                  label: 'Démarrer une commande',
                  onPressed: () {
                    final order = app.createOrder(tableId: t.id);
                    Navigator.pop(ctx);
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => OrderScreen(orderId: order.id),
                    ));
                  },
                ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: TableStatus.values.map((s) {
                  final sel = t.status == s;
                  return ChoiceChip(
                    label: Text(s.label),
                    selected: sel,
                    onSelected: (_) {
                      app.setTableStatus(t.id, s);
                      Navigator.pop(ctx);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _editTable(context, app, t);
                },
                icon: const Icon(Icons.edit, size: 18),
                label: const Text('Modifier la table'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addTable(BuildContext context, AppState app) {
    final number = (app.tables.isEmpty
        ? 1
        : app.tables.map((t) => t.number).reduce((a, b) => a > b ? a : b) +
            1);
    _editTable(context, app, RestaurantTable(number: number, seats: 4),
        isNew: true);
  }

  void _editTable(BuildContext context, AppState app, RestaurantTable t,
      {bool isNew = false}) {
    final numCtl = TextEditingController(text: '${t.number}');
    final seatsCtl = TextEditingController(text: '${t.seats}');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isNew ? 'Nouvelle table' : 'Modifier la table'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: numCtl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Numéro de table'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: seatsCtl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Nombre de couverts'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          if (!isNew)
            TextButton(
              onPressed: () {
                app.deleteTable(t.id);
                Navigator.pop(ctx);
              },
              child: const Text('Supprimer',
                  style: TextStyle(color: AppColors.danger)),
            ),
          ElevatedButton(
            onPressed: () {
              final n = int.tryParse(numCtl.text) ?? t.number;
              final s = int.tryParse(seatsCtl.text) ?? t.seats;
              if (isNew) {
                app.addTable(RestaurantTable(number: n, seats: s));
              } else {
                t.number = n;
                t.seats = s;
                app.updateTable(t);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}
