import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/premium_card.dart';
import 'order_screen.dart';

class CashScreen extends StatefulWidget {
  const CashScreen({super.key});
  @override
  State<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends State<CashScreen> {
  String _filter = 'jour'; // jour | semaine | tout

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, app, _) {
        final now = DateTime.now();
        var paid = app.orders.where((o) => o.status == OrderStatus.payee).toList();
        if (_filter == 'jour') {
          paid = paid.where((o) {
            if (o.paidAt == null) return false;
            return o.paidAt!.year == now.year &&
                o.paidAt!.month == now.month &&
                o.paidAt!.day == now.day;
          }).toList();
        } else if (_filter == 'semaine') {
          paid = paid.where((o) {
            if (o.paidAt == null) return false;
            return now.difference(o.paidAt!).inDays < 7;
          }).toList();
        }
        paid.sort((a, b) => (b.paidAt ?? b.createdAt)
            .compareTo(a.paidAt ?? a.createdAt));

        final total = paid.fold<double>(0, (s, o) => s + o.total);
        final cash = paid
            .where((o) => o.paymentMethod == PaymentMethod.especes)
            .fold<double>(0, (s, o) => s + o.total);
        final card = paid
            .where((o) => o.paymentMethod == PaymentMethod.carte)
            .fold<double>(0, (s, o) => s + o.total);
        final mm = paid
            .where((o) => o.paymentMethod == PaymentMethod.mobileMoney)
            .fold<double>(0, (s, o) => s + o.total);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Caisse'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle, color: AppColors.gold),
                onPressed: () {
                  final order = app.createOrder();
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => OrderScreen(orderId: order.id),
                  ));
                },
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
                    _FilterChip(
                      label: "Aujourd'hui",
                      active: _filter == 'jour',
                      onTap: () => setState(() => _filter = 'jour'),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: '7 jours',
                      active: _filter == 'semaine',
                      onTap: () => setState(() => _filter = 'semaine'),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Tout',
                      active: _filter == 'tout',
                      onTap: () => setState(() => _filter = 'tout'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                PremiumCard(
                  gradient: AppColors.goldGradient,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total encaissé',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        Fmt.money(total, currency: app.currency),
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w800,
                          fontSize: 30,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${paid.length} commande(s) payée(s)',
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Espèces',
                        value: Fmt.money(cash, currency: app.currency),
                        icon: Icons.payments_outlined,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        label: 'Carte',
                        value: Fmt.money(card, currency: app.currency),
                        icon: Icons.credit_card,
                        color: AppColors.info,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                StatCard(
                  label: 'Mobile Money',
                  value: Fmt.money(mm, currency: app.currency),
                  icon: Icons.phone_iphone,
                  color: AppColors.warning,
                ),
                const SizedBox(height: 10),
                const SectionTitle(title: 'Tickets'),
                if (paid.isEmpty)
                  const PremiumCard(
                    child: Text(
                      'Aucun ticket sur la période sélectionnée.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                else
                  ...paid.map((o) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: PremiumCard(
                          onTap: () => _showTicket(context, o),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.gold.withOpacity(0.12),
                                  borderRadius:
                                      BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.receipt,
                                    color: AppColors.gold),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Ticket #${o.number}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${o.tableNumber != null ? "Table ${o.tableNumber} · " : ""}${Fmt.dateTime(o.paidAt ?? o.createdAt)}',
                                      style: const TextStyle(
                                        color:
                                            AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                Fmt.money(o.total,
                                    currency: app.currency),
                                style: const TextStyle(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )),
                const SizedBox(height: 60),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showTicket(BuildContext context, Order o) {
    final app = context.read<AppState>();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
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
              const SizedBox(height: 14),
              Center(
                child: Text(app.restaurantName,
                    style: Theme.of(ctx).textTheme.headlineSmall),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  'Ticket de caisse #${o.number}',
                  style:
                      const TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 14),
              const Divider(),
              ...o.items.map(
                (i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('${i.quantity}× ${i.dishName}'),
                      ),
                      Text(
                        Fmt.money(i.total, currency: app.currency),
                        style: const TextStyle(
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(),
              _row('Sous-total',
                  Fmt.money(o.subtotal, currency: app.currency)),
              _row('TVA (18%)',
                  Fmt.money(o.tax, currency: app.currency)),
              const SizedBox(height: 6),
              _row(
                'TOTAL',
                Fmt.money(o.total, currency: app.currency),
                bold: true,
              ),
              const SizedBox(height: 6),
              _row(
                'Paiement',
                o.paymentMethod?.label ?? '-',
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  'Merci de votre visite !',
                  style: TextStyle(
                    color: AppColors.gold.withOpacity(0.85),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String l, String r, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l,
                style: TextStyle(
                  color: bold
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
            Text(
              r,
              style: TextStyle(
                color: bold ? AppColors.gold : AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: bold ? 16 : 14,
              ),
            ),
          ],
        ),
      );
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _FilterChip(
      {required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          gradient: active ? AppColors.goldGradient : null,
          color: active ? null : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: active ? Colors.transparent : AppColors.divider),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.black : AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
