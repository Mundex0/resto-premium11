import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/stock_item.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_card.dart';

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, app, _) {
        final low = app.stock.where((s) => s.isLow).toList();
        return Scaffold(
          appBar: AppBar(
            title: const Text('Stock'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle, color: AppColors.gold),
                onPressed: () => _editItem(context, app),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Articles',
                        value: '${app.stock.length}',
                        icon: Icons.inventory_2_outlined,
                        color: AppColors.info,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        label: 'Alertes',
                        value: '${low.length}',
                        icon: Icons.warning_amber_rounded,
                        color: AppColors.warning,
                      ),
                    ),
                  ],
                ),
                if (low.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const SectionTitle(title: 'À réapprovisionner'),
                  ...low.map((s) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _StockTile(
                            item: s,
                            app: app,
                            danger: true,
                            onTap: () => _editItem(context, app, item: s)),
                      )),
                ],
                const SizedBox(height: 14),
                const SectionTitle(title: 'Tous les articles'),
                ...app.stock.map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _StockTile(
                          item: s,
                          app: app,
                          onTap: () => _editItem(context, app, item: s)),
                    )),
                const SizedBox(height: 60),
              ],
            ),
          ),
        );
      },
    );
  }

  void _editItem(BuildContext context, AppState app, {StockItem? item}) {
    final n = TextEditingController(text: item?.name);
    final q = TextEditingController(
        text: item == null ? '' : '${item.quantity}');
    final mq = TextEditingController(
        text: item == null ? '' : '${item.minQuantity}');
    final c = TextEditingController(
        text: item == null ? '' : '${item.unitCost}');
    final cat = TextEditingController(text: item?.category ?? 'Général');
    String unit = item?.unit ?? 'kg';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(item == null ? 'Nouvel article' : 'Modifier'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: n,
                  decoration: const InputDecoration(labelText: 'Nom'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: q,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'Quantité'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: unit,
                        dropdownColor: AppColors.surface,
                        items: const ['kg', 'g', 'L', 'ml', 'pcs']
                            .map((u) =>
                                DropdownMenuItem(value: u, child: Text(u)))
                            .toList(),
                        onChanged: (v) => setS(() => unit = v ?? unit),
                        decoration:
                            const InputDecoration(labelText: 'Unité'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: mq,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Quantité min. (alerte)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: c,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Coût unitaire'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: cat,
                  decoration: const InputDecoration(
                      labelText: 'Catégorie (ex: Légumes)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            if (item != null)
              TextButton(
                onPressed: () {
                  app.deleteStock(item.id);
                  Navigator.pop(ctx);
                },
                child: const Text('Supprimer',
                    style: TextStyle(color: AppColors.danger)),
              ),
            ElevatedButton(
              onPressed: () {
                final qty = double.tryParse(q.text.replaceAll(',', '.')) ??
                    item?.quantity ??
                    0;
                final mqty =
                    double.tryParse(mq.text.replaceAll(',', '.')) ??
                        item?.minQuantity ??
                        0;
                final cost = double.tryParse(c.text.replaceAll(',', '.')) ??
                    item?.unitCost ??
                    0;
                if (item == null) {
                  app.addStock(StockItem(
                    name: n.text.trim(),
                    unit: unit,
                    quantity: qty,
                    minQuantity: mqty,
                    unitCost: cost,
                    category: cat.text.trim().isEmpty
                        ? 'Général'
                        : cat.text.trim(),
                  ));
                } else {
                  item
                    ..name = n.text.trim()
                    ..unit = unit
                    ..quantity = qty
                    ..minQuantity = mqty
                    ..unitCost = cost
                    ..category = cat.text.trim().isEmpty
                        ? 'Général'
                        : cat.text.trim();
                  app.updateStock(item);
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

class _StockTile extends StatelessWidget {
  final StockItem item;
  final AppState app;
  final bool danger;
  final VoidCallback onTap;
  const _StockTile({
    required this.item,
    required this.app,
    this.danger = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = item.isOut
        ? AppColors.danger
        : (item.isLow ? AppColors.warning : AppColors.success);
    return PremiumCard(
      onTap: onTap,
      borderColor: danger ? AppColors.warning.withOpacity(0.5) : null,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.inventory_2, color: c),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  '${item.category} · Min ${item.minQuantity.toStringAsFixed(0)} ${item.unit}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => app.adjustStock(item.id, -1),
            icon: const Icon(Icons.remove_circle_outline,
                color: AppColors.gold),
          ),
          Text('${item.quantity.toStringAsFixed(item.quantity == item.quantity.round() ? 0 : 1)} ${item.unit}',
              style: TextStyle(
                color: c,
                fontWeight: FontWeight.w700,
              )),
          IconButton(
            onPressed: () => app.adjustStock(item.id, 1),
            icon: const Icon(Icons.add_circle_outline, color: AppColors.gold),
          ),
        ],
      ),
    );
  }
}
