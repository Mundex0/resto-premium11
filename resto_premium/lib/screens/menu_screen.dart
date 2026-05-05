import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/dish.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/premium_card.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});
  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _selected = 'Tous';
  String _search = '';

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, app, _) {
        final cats = ['Tous', ...app.categories];
        var dishes = app.dishes;
        if (_selected != 'Tous') {
          dishes = dishes.where((d) => d.category == _selected).toList();
        }
        if (_search.isNotEmpty) {
          final s = _search.toLowerCase();
          dishes = dishes
              .where((d) =>
                  d.name.toLowerCase().contains(s) ||
                  d.category.toLowerCase().contains(s))
              .toList();
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Menu'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle, color: AppColors.gold),
                onPressed: () => _showDishDialog(context, app),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: const InputDecoration(
                      hintText: 'Rechercher un plat...',
                      prefixIcon: Icon(Icons.search,
                          color: AppColors.textMuted),
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: cats.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final c = cats[i];
                      final sel = _selected == c;
                      return ChoiceChip(
                        label: Text(c),
                        selected: sel,
                        onSelected: (_) => setState(() => _selected = c),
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
                  child: dishes.isEmpty
                      ? const EmptyHint(
                          message: 'Aucun plat trouvé.',
                          icon: Icons.restaurant_outlined,
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.82,
                          ),
                          itemCount: dishes.length,
                          itemBuilder: (_, i) =>
                              _DishCard(dish: dishes[i], app: app),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDishDialog(BuildContext context, AppState app, {Dish? dish}) {
    final nameCtl = TextEditingController(text: dish?.name);
    final descCtl = TextEditingController(text: dish?.description);
    final priceCtl =
        TextEditingController(text: dish == null ? '' : '${dish.price.toInt()}');
    final emojiCtl =
        TextEditingController(text: dish?.emoji ?? '🍽️');
    String cat = dish?.category ?? AppState.defaultCategories.first;
    bool available = dish?.available ?? true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(dish == null ? 'Nouveau plat' : 'Modifier le plat'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtl,
                  decoration: const InputDecoration(labelText: 'Nom'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtl,
                  decoration:
                      const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceCtl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Prix'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emojiCtl,
                  decoration: const InputDecoration(labelText: 'Emoji'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: cat,
                  decoration:
                      const InputDecoration(labelText: 'Catégorie'),
                  dropdownColor: AppColors.surface,
                  items: app.categories
                      .map((c) =>
                          DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setS(() => cat = v ?? cat),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Disponible'),
                  activeColor: AppColors.gold,
                  value: available,
                  onChanged: (v) => setS(() => available = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            if (dish != null)
              TextButton(
                onPressed: () {
                  app.deleteDish(dish.id);
                  Navigator.pop(ctx);
                },
                child: const Text('Supprimer',
                    style: TextStyle(color: AppColors.danger)),
              ),
            ElevatedButton(
              onPressed: () {
                final price =
                    double.tryParse(priceCtl.text.replaceAll(',', '.')) ?? 0;
                if (nameCtl.text.trim().isEmpty || price <= 0) return;
                if (dish == null) {
                  app.addDish(Dish(
                    name: nameCtl.text.trim(),
                    description: descCtl.text.trim(),
                    price: price,
                    category: cat,
                    emoji: emojiCtl.text.trim().isEmpty
                        ? '🍽️'
                        : emojiCtl.text.trim(),
                    available: available,
                  ));
                } else {
                  dish
                    ..name = nameCtl.text.trim()
                    ..description = descCtl.text.trim()
                    ..price = price
                    ..category = cat
                    ..emoji = emojiCtl.text.trim().isEmpty
                        ? '🍽️'
                        : emojiCtl.text.trim()
                    ..available = available;
                  app.updateDish(dish);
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

class _DishCard extends StatelessWidget {
  final Dish dish;
  final AppState app;
  const _DishCard({required this.dish, required this.app});

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      padding: const EdgeInsets.all(14),
      onTap: () {
        // ouvrir édition
        final state = context.findAncestorStateOfType<_MenuScreenState>();
        state?._showDishDialog(context, app, dish: dish);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 78,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.gold.withOpacity(0.15),
                  AppColors.gold.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(dish.emoji, style: const TextStyle(fontSize: 38)),
          ),
          const SizedBox(height: 10),
          Text(
            dish.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            dish.category,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Text(
                  Fmt.money(dish.price, currency: app.currency),
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              if (!dish.available)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Rupture',
                    style: TextStyle(
                      color: AppColors.danger,
                      fontSize: 10,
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
