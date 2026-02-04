import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/category.dart' as domain;
import '../../providers/app_providers.dart';

/// Screen for managing categories (add, edit, reorder, hide)
class CategoryListScreen extends ConsumerStatefulWidget {
  const CategoryListScreen({super.key});

  @override
  ConsumerState<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends ConsumerState<CategoryListScreen> {
  final _nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(allCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kateqoriyalar'),
      ),
      body: categoriesAsync.when(
        data: (categories) => _buildBody(categories),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Xəta: $error'),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        tooltip: 'Yeni kateqoriya',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(List<domain.Category> categories) {
    if (categories.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Heç bir kateqoriya yoxdur',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ReorderableListView.builder(
      onReorder: (oldIndex, newIndex) => _onReorder(categories, oldIndex, newIndex),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return _buildCategoryTile(category, key: ValueKey(category.id));
      },
    );
  }

  Widget _buildCategoryTile(domain.Category category, {required ValueKey key}) {
    final cardsAsync = ref.watch(categoryCardsProvider(category.id));

    return Padding(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Card(
        child: ListTile(
          leading: ReorderableDragStartListener(
            index: 0, // Will be overridden by ReorderableListView
            child: Icon(Icons.drag_handle, color: Colors.grey),
          ),
          title: Text(category.nameAz),
          subtitle: cardsAsync.when(
            data: (cards) => Text('${cards.length} kart'),
            loading: () => const Text('...'),
            error: (_, __) => const Text('Xəta'),
          ),
          trailing: SizedBox(
            width: 120,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Visibility toggle
                Switch(
                  value: !category.isHidden,
                  onChanged: (value) => _toggleVisibility(category, value),
                ),
                // Delete button
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _showDeleteDialog(category),
                ),
              ],
            ),
          ),
          onTap: () => _showEditDialog(category),
        ),
      ),
    );
  }

  Future<void> _onReorder(
    List<domain.Category> categories,
    int oldIndex,
    int newIndex,
  ) async {
    // Adjust index if moving down
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    // Reorder list
    final reorderedCategories = [...categories];
    final item = reorderedCategories.removeAt(oldIndex);
    reorderedCategories.insert(newIndex, item);

    // Extract ordered IDs
    final orderedIds = reorderedCategories.map((c) => c.id).toList();

    // Update in database
    try {
      final categoryRepo = ref.read(categoryRepositoryProvider);
      await categoryRepo.updateSortOrder(orderedIds);

      // Force refresh
      ref.invalidate(allCategoriesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sıra yeniləndi'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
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

  Future<void> _toggleVisibility(domain.Category category, bool isVisible) async {
    try {
      final categoryRepo = ref.read(categoryRepositoryProvider);
      final updated = category.copyWith(isHidden: !isVisible);
      await categoryRepo.update(updated);

      ref.invalidate(allCategoriesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isVisible ? 'Göstərildi' : 'Gizləndi'),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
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

  void _showEditDialog(domain.Category category) {
    _nameController.text = category.nameAz;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Redaktə et'),
        content: TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Kateqoriya adı (Azərbaycanca)',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Adı boş buraxmayın';
            }
            return null;
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ləğv et'),
          ),
          TextButton(
            onPressed: () => _saveEdit(category),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.primary,
            ),
            child: const Text('Yadda saxla'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveEdit(domain.Category category) async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kateqoriya adını daxil edin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pop(context);

    try {
      final categoryRepo = ref.read(categoryRepositoryProvider);
      final updated = category.copyWith(nameAz: _nameController.text);
      await categoryRepo.update(updated);

      ref.invalidate(allCategoriesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kateqoriya yeniləndi'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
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

  void _showDeleteDialog(domain.Category category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Təsdiq'),
        content: const Text(
          'Bu kateqoriyanı silmək istəyirsiniz? Bütün kartlar da silinəcək.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Xeyr'),
          ),
          TextButton(
            onPressed: () => _deleteCategory(category),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Bəli, sil'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteCategory(domain.Category category) async {
    Navigator.pop(context);

    setState(() => _isLoading = true);

    try {
      final categoryRepo = ref.read(categoryRepositoryProvider);
      await categoryRepo.delete(category.id);

      ref.invalidate(allCategoriesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kateqoriya silindi'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Xəta: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showAddDialog() {
    _nameController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yeni kateqoriya'),
        content: TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Kateqoriya adı (Azərbaycanca)',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Adı boş buraxmayın';
            }
            return null;
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ləğv et'),
          ),
          TextButton(
            onPressed: _createCategory,
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.primary,
            ),
            child: const Text('Yaratla'),
          ),
        ],
      ),
    );
  }

  Future<void> _createCategory() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kateqoriya adını daxil edin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pop(context);

    try {
      final categoryRepo = ref.read(categoryRepositoryProvider);

      // Get highest sort order to determine next one
      final allCategories = await categoryRepo.getAll();
      final nextSortOrder = allCategories.isEmpty
          ? 0
          : allCategories.map((c) => c.sortOrder).reduce((a, b) => a > b ? a : b) + 1;

      final now = DateTime.now();
      final newCategory = domain.Category(
        id: _generateId(),
        nameAz: _nameController.text,
        sortOrder: nextSortOrder,
        isHidden: false,
        createdAt: now,
        updatedAt: now,
      );

      await categoryRepo.insert(newCategory);

      ref.invalidate(allCategoriesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kateqoriya yaradıldı'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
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

  String _generateId() {
    final now = DateTime.now();
    return 'cat-${now.millisecondsSinceEpoch}';
  }
}
