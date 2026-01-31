import 'package:flutter/material.dart';

import 'backup_restore_screen.dart';
import 'settings_screen.dart';

/// Admin dashboard screen
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _AdminTile(
            icon: Icons.grid_view,
            title: 'Kartlar',
            subtitle: 'Kartları əlavə et və redaktə et',
            onTap: () {
              // TODO: Navigate to CardListScreen
              _showComingSoon(context, 'Kartlar');
            },
          ),
          const SizedBox(height: 12),
          _AdminTile(
            icon: Icons.category,
            title: 'Kateqoriyalar',
            subtitle: 'Kateqoriyaları idarə et',
            onTap: () {
              // TODO: Navigate to CategoryListScreen
              _showComingSoon(context, 'Kateqoriyalar');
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
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature - Tezliklə...'),
        duration: const Duration(seconds: 1),
      ),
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
