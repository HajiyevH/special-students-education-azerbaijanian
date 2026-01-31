import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../providers/app_providers.dart';

/// Screen for backup and restore functionality
class BackupRestoreScreen extends ConsumerStatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  ConsumerState<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends ConsumerState<BackupRestoreScreen> {
  bool _isExporting = false;
  bool _isImporting = false;
  String? _lastExportPath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ehtiyat Nüsxəsi'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Export Section
          _buildSectionHeader('İxrac'),
          const SizedBox(height: 8),
          
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.upload_file,
                    size: 32,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: const Text('Məlumatları ixrac et'),
                  subtitle: const Text(
                    'Bütün kateqoriyalar, kartlar və parametrlər ZIP faylına saxlanılacaq',
                  ),
                  contentPadding: const EdgeInsets.all(16),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isExporting ? null : _exportBackup,
                      icon: _isExporting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.download),
                      label: Text(_isExporting ? 'İxrac edilir...' : 'İxrac et'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          if (_lastExportPath != null) ...[
            const SizedBox(height: 8),
            Card(
              color: Colors.green.shade50,
              child: ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: const Text('İxrac uğurla tamamlandı'),
                subtitle: Text(
                  _lastExportPath!.split('/').last,
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.share),
                  onPressed: () => _shareBackup(_lastExportPath!),
                ),
              ),
            ),
          ],
          
          const SizedBox(height: 24),
          
          // Import Section
          _buildSectionHeader('İdxal'),
          const SizedBox(height: 8),
          
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.download_for_offline,
                    size: 32,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  title: const Text('Məlumatları idxal et'),
                  subtitle: const Text(
                    'Əvvəlcədən ixrac edilmiş ZIP faylından məlumatları bərpa et',
                  ),
                  contentPadding: const EdgeInsets.all(16),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.warning_amber, color: Colors.orange),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Diqqət: İdxal zamanı mövcud məlumatlar silinəcək!',
                                style: TextStyle(color: Colors.orange),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _isImporting ? null : _importBackup,
                          icon: _isImporting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.file_open),
                          label: Text(_isImporting ? 'İdxal edilir...' : 'Fayl seç'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Info Section
          _buildSectionHeader('Məlumat'),
          const SizedBox(height: 8),
          
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ehtiyat nüsxəsi haqqında',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '• Ehtiyat nüsxəsi bütün kateqoriyaları, kartları və parametrləri saxlayır\n'
                    '• Öz yaratdığınız media faylları (şəkillər və səslər) də daxil edilir\n'
                    '• Ehtiyat nüsxəsi başqa cihazda istifadə edilə bilər\n'
                    '• Zibil qovluğuna mütəmadi ehtiyat nüsxəsi çıxarmağınız tövsiyə olunur',
                    style: TextStyle(color: Colors.grey, height: 1.5),
                  ),
                ],
              ),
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

  Future<void> _exportBackup() async {
    setState(() => _isExporting = true);
    
    try {
      final backupService = ref.read(backupServiceProvider);
      final zipPath = await backupService.exportBackup();
      
      setState(() {
        _lastExportPath = zipPath;
        _isExporting = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ehtiyat nüsxəsi hazırlandı'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _isExporting = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Xəta: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _shareBackup(String path) async {
    try {
      await Share.shareXFiles(
        [XFile(path)],
        subject: 'AAC Ehtiyat Nüsxəsi',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Paylaşma xətası: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _importBackup() async {
    // First, show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('İdxal etmək istəyirsiniz?'),
        content: const Text(
          'Bu əməliyyat mövcud bütün məlumatları silərək idxal edilən məlumatlarla '
          'əvəz edəcək. Bu əməliyyatı geri almaq mümkün deyil.\n\n'
          'Davam etmək istəyirsiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Ləğv et'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('İdxal et'),
          ),
        ],
      ),
    );
    
    if (confirmed != true) return;
    
    // Pick file
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip'],
    );
    
    if (result == null || result.files.single.path == null) {
      return;
    }
    
    final filePath = result.files.single.path!;
    setState(() => _isImporting = true);
    
    try {
      final backupService = ref.read(backupServiceProvider);
      
      // Validate first
      final validationError = await backupService.validateBackup(filePath);
      if (validationError != null) {
        throw Exception(validationError);
      }
      
      // Import
      await backupService.importBackup(filePath);
      
      // Refresh providers
      ref.invalidate(visibleCategoriesProvider);
      ref.invalidate(appSettingsProvider);
      
      setState(() => _isImporting = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Məlumatlar uğurla idxal edildi'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Go back to dashboard
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isImporting = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('İdxal xətası: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
