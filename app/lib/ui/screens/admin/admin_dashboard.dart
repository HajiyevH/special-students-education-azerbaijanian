import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/app_providers.dart';
import 'backup_restore_screen.dart';
import 'card_list_screen.dart';
import 'category_list_screen.dart';
import 'settings_screen.dart';
import 'storage_cabinet_screen.dart';

/// Admin dashboard screen
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('İdarəetmə')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _AdminTile(
            icon: Icons.grid_view,
            title: 'Kartlar',
            subtitle: 'Kartları əlavə et və redaktə et',
            onTap: () => _showCategoryPicker(context),
          ),
          const SizedBox(height: 12),
          _AdminTile(
            icon: Icons.inventory_2_outlined,
            title: 'Söz ehtiyatı',
            subtitle: 'Əsas, əlavə və gizli sözləri idarə et',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const StorageCabinetScreen(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _AdminTile(
            icon: Icons.category,
            title: 'Kateqoriyalar',
            subtitle: 'Kateqoriyaları idarə et',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CategoryListScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _AdminTile(
            icon: Icons.backup,
            title: 'Ehtiyat Nüsxəsi',
            subtitle: 'Məlumatları ixrac et və idxal et',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const BackupRestoreScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _AdminTile(
            icon: Icons.settings,
            title: 'Parametrlər',
            subtitle: 'Tətbiq parametrlərini dəyiş',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showCategoryPicker(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const _CategoryPickerDialog(),
    );
  }
}

/// Dialog to pick a category before editing cards
class _CategoryPickerDialog extends ConsumerWidget {
  const _CategoryPickerDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(allCategoriesProvider);

    return AlertDialog(
      title: const Text('Kateqoriya Seç'),
      content: categoriesAsync.when(
        data: (categories) {
          if (categories.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Heç bir kateqoriya yoxdur'),
            );
          }

          return SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return ListTile(
                  title: Text(category.nameAz),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CardListScreen(
                          categoryId: category.id,
                          categoryName: category.nameAz,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
        error: (error, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Xəta: $error'),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Ləğv et'),
        ),
      ],
    );
  }
}

class _AdminTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AdminTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}
