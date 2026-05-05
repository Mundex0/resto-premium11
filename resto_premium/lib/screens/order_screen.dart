import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/dish.dart';
import '../models/order.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/premium_card.dart';

class OrderScreen extends StatefulWidget {
  final String orderId;
  const OrderScreen({super.key, required this.orderId});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  String _category = 'Tous';

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, app, _) {
        final order = app.orders.firstWhere((o) => o.id == widget.orderId);
        final cats = ['Tous', ...app.categories];
        var dishes = app.dishes.where((d) => d.available).toList();
        if (_category != 'Tous') {
          dishes = dishes.where((d) => d.category == _category).toList();
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(order.tableNumber != null
                ? 'Table ${order.tableNumber} · #${order.number}'
                : 'Commande #${order.number}'),
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: cats.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final c = cats[i];
                      final sel = _category == c;
                      return ChoiceChip(
                        label: Text(c),
                        selected: sel,
                        onSelected: (_) => setState(() => _category = c),
                        labelStyle: TextStyle(
                          color: sel ? Colors.black : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: dishes.length,
                    itemBuilder: (_, i) {
                      final d = dishes[i];
                      return PremiumCard(
                        padding: const EdgeInsets.all(8),
                        onTap: () {
                          app.addItemToOrder(
                            order.id,
                            OrderItem(
                              dishId: d.id,
                              dishName: d.name,
                              unitPrice: d.price,
                            ),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              duration: const Duration(milliseconds: 800),
                              content: Text('${d.name} ajouté'),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 50,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: AppColors.gold.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Text(d.emoji,
                                  style: const TextStyle(fontSize: 26)),
                            ),
                            const SizedBox(height: 6),
                            Text(d.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                )),
                            const Spacer(),
                            Text(
                              Fmt.money(d.price, currency: app.currency),
                              style: const TextStyle(
                                color: AppColors.gold,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                _CartPanel(order: order, app: app),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CartPanel extends StatelessWidget {
  final Order order;
  final AppState app;
  const _CartPanel({required this.order, required this.app});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.shopping_cart_outlined,
                      color: AppColors.gold, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Panier (${order.items.fold<int>(0, (s, i) => s + i.quantity)} articles)',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (order.items.isNotEmpty)
                    TextButton.icon(
                      icon: const Icon(Icons.visibility_outlined,
                          size: 16),
                      label: const Text('Détails'),
                      onPressed: () => _showCart(context),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total TTC',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Fmt.money(order.total,
                              currency: app.currency),
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontWeight: FontWeight.w700,
                            fontSize: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GoldButton(
                    icon: Icons.point_of_sale,
                    label: 'Encaisser',
                    onPressed: order.items.isEmpty
                        ? null
                        : () => _checkout(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCart(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        expand: false,
        builder: (ctx, scroll) => Consumer<AppState>(
          builder: (ctx, app, _) {
            final o = app.orders.firstWhere((x) => x.id == order.id);
            return Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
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
                  const SizedBox(height: 14),
                  Text('Détail commande #${o.number}',
                      style: Theme.of(ctx).textTheme.headlineSmall),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ListView.separated(
                      controller: scroll,
                      itemCount: o.items.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final it = o.items[i];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(it.dishName),
                          subtitle: Text(Fmt.money(it.unitPrice,
                              currency: app.currency)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () =>
                                    app.updateItemQuantity(
                                  o.id,
                                  i,
                                  it.quantity - 1,
                                ),
                                icon: const Icon(
                                    Icons.remove_circle_outline,
                                    color: AppColors.gold),
                              ),
                              Text('${it.quantity}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  )),
                              IconButton(
                                onPressed: () =>
                                    app.updateItemQuantity(
                                  o.id,
                                  i,
                                  it.quantity + 1,
                                ),
                                icon: const Icon(
                                    Icons.add_circle_outline,
                                    color: AppColors.gold),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(),
                  _amountRow('Sous-total',
                      Fmt.money(o.subtotal, currency: app.currency)),
                  _amountRow('TVA (18%)',
                      Fmt.money(o.tax, currency: app.currency)),
                  const SizedBox(height: 4),
                  _amountRow(
                    'Total TTC',
                    Fmt.money(o.total, currency: app.currency),
                    bold: true,
                    big: true,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  static Widget _amountRow(String label, String value,
      {bool bold = false, bool big = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: bold
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                fontSize: big ? 16 : 14,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: bold ? AppColors.gold : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: big ? 18 : 14,
            ),
          ),
        ],
      ),
    );
  }

  void _checkout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Encaissement'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Total à encaisser : ${Fmt.money(order.total, currency: app.currency)}',
                style: const TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 14),
              ...PaymentMethod.values.map(
                (m) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.payments_outlined,
                      color: AppColors.gold),
                  title: Text(m.label),
                  onTap: () {
                    Navigator.pop(ctx);
                    app.payOrder(order.id, m);
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              'Commande #${order.number} payée — ${m.label}')),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              app.cancelOrder(order.id);
              Navigator.pop(ctx);
              Navigator.of(context).pop();
            },
            child: const Text('Annuler la commande',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}
