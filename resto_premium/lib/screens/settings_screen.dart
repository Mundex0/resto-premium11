import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, app, _) {
        final nameCtl = TextEditingController(text: app.restaurantName);
        final curCtl = TextEditingController(text: app.currency);
        return Scaffold(
          appBar: AppBar(title: const Text('Paramètres')),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SectionTitle(title: 'Restaurant'),
                PremiumCard(
                  child: Column(
                    children: [
                      TextField(
                        controller: nameCtl,
                        decoration: const InputDecoration(
                          labelText: 'Nom du restaurant',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: curCtl,
                        decoration: const InputDecoration(
                          labelText: 'Devise (ex: FCFA, €, $)',
                        ),
                      ),
                      const SizedBox(height: 14),
                      GoldButton(
                        fullWidth: true,
                        icon: Icons.save,
                        label: 'Enregistrer',
                        onPressed: () {
                          app.restaurantName = nameCtl.text.trim().isEmpty
                              ? app.restaurantName
                              : nameCtl.text.trim();
                          app.currency = curCtl.text.trim().isEmpty
                              ? app.currency
                              : curCtl.text.trim();
                          app.save();
                          app.notifyListeners();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Paramètres enregistrés ✓'),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const SectionTitle(title: 'À propos'),
                PremiumCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.info_outline,
                            color: AppColors.gold),
                        title: Text('Resto Premium'),
                        subtitle: Text('Version 1.0.0'),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.shield_outlined,
                            color: AppColors.gold),
                        title: Text('Données stockées localement'),
                        subtitle:
                            Text('Aucune donnée n\'est envoyée à l\'extérieur'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
