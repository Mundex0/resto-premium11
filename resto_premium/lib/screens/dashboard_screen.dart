import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../models/restaurant_table.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/premium_card.dart';
import 'order_screen.dart';
import 'stats_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, app, _) {
        final activeOrders = app.orders
            .where((o) =>
                o.status == OrderStatus.enCours ||
                o.status == OrderStatus.prete)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        final tablesOcc =
            app.tables.where((t) => t.status == TableStatus.occupee).length;
        final tablesLibre =
            app.tables.where((t) => t.status == TableStatus.libre).length;

        return Scaffold(
          body: SafeArea(
            child: RefreshIndicator(
              color: AppColors.gold,
              onRefresh: () async => app.notifyListeners(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _Header(restaurantName: app.restaurantName),
                  const SizedBox(height: 18),
                  GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.25,
                    children: [
                      StatCard(
                        label: "Ventes du jour",
                        value: Fmt.money(app.todaySales,
                            currency: app.currency),
                        icon: Icons.payments_outlined,
                        color: AppColors.gold,
                      ),
                      StatCard(
                        label: "Commandes du jour",
                        value: '${app.todayOrdersCount}',
                        icon: Icons.receipt_long_outlined,
                        color: AppColors.info,
                      ),
                      StatCard(
                        label: "Tables occupées",
                        value: '$tablesOcc / ${app.tables.length}',
                        icon: Icons.table_restaurant_outlined,
                        color: AppColors.success,
                      ),
                      StatCard(
                        label: "Stock à surveiller",
                        value:
                            '${app.stock.where((s) => s.isLow).length}',
                        icon: Icons.warning_amber_rounded,
                        color: AppColors.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SectionTitle(
                    title: 'Commandes en cours',
                    action: 'Voir tout',
                    onAction: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const StatsScreen(),
                        ),
                      );
                    },
                  ),
                  if (activeOrders.isEmpty)
                    PremiumCard(
                      child: Row(
                        children: const [
                          Icon(Icons.check_circle_outline,
                              color: AppColors.success),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Aucune commande en cours pour le moment.',
                              style: TextStyle(
                                  color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...activeOrders
                        .take(6)
                        .map((o) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _OrderTile(order: o),
                            ))
                        .toList(),
                  const SizedBox(height: 8),
                  SectionTitle(
                    title: 'Aperçu des tables',
                  ),
                  PremiumCard(
                    child: Row(
                      children: [
                        _TablePill(
                          color: AppColors.success,
                          label: 'Libres',
                          count: tablesLibre,
                        ),
                        const SizedBox(width: 10),
                        _TablePill(
                          color: AppColors.gold,
                          label: 'Occupées',
                          count: tablesOcc,
                        ),
                        const SizedBox(width: 10),
                        _TablePill(
                          color: AppColors.info,
                          label: 'Réservées',
                          count: app.tables
                              .where((t) =>
                                  t.status == TableStatus.reservee)
                              .length,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final String restaurantName;
  const _Header({required this.restaurantName});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    String greet = 'Bonsoir';
    if (hour < 12) {
      greet = 'Bonjour';
    } else if (hour < 18) {
      greet = 'Bon après-midi';
    }

    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            gradient: AppColors.goldGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: Text('🍽️', style: TextStyle(fontSize: 24)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greet,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                restaurantName,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: IconButton(
            icon: const Icon(Icons.notifications_outlined,
                color: AppColors.gold),
            onPressed: () {},
          ),
        ),
      ],
    );
  }
}

class _OrderTile extends StatelessWidget {
  final Order order;
  const _OrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    return PremiumCard(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => OrderScreen(orderId: order.id),
        ));
      },
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                '#${order.number}',
                style: const TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.tableNumber != null
                      ? 'Table ${order.tableNumber}'
                      : 'Commande à emporter',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${order.items.fold<int>(0, (s, i) => s + i.quantity)} articles · ${Fmt.time(order.createdAt)}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Fmt.money(order.total, currency: app.currency),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: order.status == OrderStatus.prete
                      ? AppColors.success.withOpacity(0.18)
                      : AppColors.warning.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.status.label,
                  style: TextStyle(
                    color: order.status == OrderStatus.prete
                        ? AppColors.success
                        : AppColors.warning,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TablePill extends StatelessWidget {
  final Color color;
  final String label;
  final int count;
  const _TablePill({
    required this.color,
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Column(
          children: [
            Text('$count',
                style: TextStyle(
                  color: color,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                )),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                )),
          ],
        ),
      ),
    );
  }
}
