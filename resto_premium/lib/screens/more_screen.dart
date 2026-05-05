import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_card.dart';
import 'settings_screen.dart';
import 'staff_screen.dart';
import 'stats_screen.dart';
import 'stock_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _Tile(
        title: 'Statistiques',
        subtitle: 'Ventes, top plats, graphiques',
        icon: Icons.insights,
        page: const StatsScreen(),
      ),
      _Tile(
        title: 'Stock & Inventaire',
        subtitle: 'Articles, alertes, mouvements',
        icon: Icons.inventory_2,
        page: const StockScreen(),
      ),
      _Tile(
        title: 'Personnel',
        subtitle: 'Équipe, rôles, pointage',
        icon: Icons.people_alt,
        page: const StaffScreen(),
      ),
      _Tile(
        title: 'Paramètres',
        subtitle: 'Nom du restaurant, devise',
        icon: Icons.settings,
        page: const SettingsScreen(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plus'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Consumer<AppState>(
              builder: (context, app, _) => PremiumCard(
                gradient: AppColors.goldGradient,
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: const Text('🍽️',
                          style: TextStyle(fontSize: 28)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            app.restaurantName,
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Resto Premium',
                            style: TextStyle(color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            ...tiles.map((t) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: PremiumCard(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => t.page),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.gold.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child:
                              Icon(t.icon, color: AppColors.gold),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                t.subtitle,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right,
                            color: AppColors.textMuted),
                      ],
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _Tile {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget page;
  _Tile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.page,
  });
}
