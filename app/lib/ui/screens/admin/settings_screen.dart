import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/app_providers.dart';

/// Settings screen for adjusting app preferences
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late int _gridSize;
  late bool _animationsEnabled;
  bool _isLoading = true;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await ref.read(appSettingsProvider.future);
    setState(() {
      _gridSize = settings.gridSize;
      _animationsEnabled = settings.animationsEnabled;
      _isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    final settings = await ref.read(appSettingsProvider.future);
    final settingsRepo = ref.read(settingsRepositoryProvider);
    
    final updated = settings.copyWith(
      gridSize: _gridSize,
      animationsEnabled: _animationsEnabled,
    );
    
    await settingsRepo.update(updated);
    ref.invalidate(appSettingsProvider);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Parametrlər saxlandı'),
          backgroundColor: Colors.green,
        ),
      );
      setState(() => _hasChanges = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Parametrlər')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parametrlər'),
        actions: [
          if (_hasChanges)
            TextButton.icon(
              onPressed: _saveSettings,
              icon: const Icon(Icons.save, color: Colors.white),
              label: const Text('Saxla', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Display Settings Section
          _buildSectionHeader('Ekran'),
          const SizedBox(height: 8),
          
          // Grid size
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kartların sayı (cərgə)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Hər cərgədə göstəriləcək kartların sayı',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _gridSize > 2 
                            ? () => setState(() {
                                _gridSize--;
                                _hasChanges = true;
                              })
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Expanded(
                        child: Slider(
                          value: _gridSize.toDouble(),
                          min: 2,
                          max: 6,
                          divisions: 4,
                          label: _gridSize.toString(),
                          onChanged: (value) {
                            setState(() {
                              _gridSize = value.round();
                              _hasChanges = true;
                            });
                          },
                        ),
                      ),
                      IconButton(
                        onPressed: _gridSize < 6
                            ? () => setState(() {
                                _gridSize++;
                                _hasChanges = true;
                              })
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                      SizedBox(
                        width: 40,
                        child: Text(
                          '$_gridSize',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Animations toggle
          Card(
            child: SwitchListTile(
              title: const Text('Animasiyalar'),
              subtitle: const Text('Vizual animasiyaları aktivləşdir'),
              value: _animationsEnabled,
              onChanged: (value) {
                setState(() {
                  _animationsEnabled = value;
                  _hasChanges = true;
                });
              },
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Info Section
          _buildSectionHeader('Məlumat'),
          const SizedBox(height: 8),
          
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Versiya'),
                  trailing: const Text('1.0.0'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.storage),
                  title: const Text('Verilənlər bazası'),
                  trailing: FutureBuilder(
                    future: _getDatabaseInfo(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Text(snapshot.data!);
                      }
                      return const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Reset Section
          _buildSectionHeader('Sıfırlama'),
          const SizedBox(height: 8),
          
          Card(
            child: ListTile(
              leading: const Icon(Icons.restore, color: Colors.orange),
              title: const Text('Parametrləri sıfırla'),
              subtitle: const Text('Bütün parametrləri ilkin vəziyyətə qaytar'),
              onTap: _confirmResetSettings,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Future<String> _getDatabaseInfo() async {
    final categoryRepo = ref.read(categoryRepositoryProvider);
    final cardRepo = ref.read(cardRepositoryProvider);
    
    final categories = await categoryRepo.getAll();
    final cards = await cardRepo.getAll();
    
    return '${categories.length} kateqoriya, ${cards.length} kart';
  }

  void _confirmResetSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Parametrləri sıfırla?'),
        content: const Text(
          'Bütün parametrlər ilkin vəziyyətə qaytarılacaq. '
          'Bu əməliyyatı geri almaq mümkün deyil.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ləğv et'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _resetSettings();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );
  }

  Future<void> _resetSettings() async {
    final settingsRepo = ref.read(settingsRepositoryProvider);
    await settingsRepo.reset();
    ref.invalidate(appSettingsProvider);
    await _loadSettings();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Parametrlər sıfırlandı'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }
}
