import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/category.dart';
import '../../theme/app_theme.dart';
import 'category_tile.dart';

/// Horizontal scrollable row of category tabs for the main AAC screen.
/// Each tab shows a category icon and name. Tapping selects that category.
class CategoryTabBar extends ConsumerWidget {
  final List<Category> categories;
  final String? selectedCategoryId;
  final void Function(Category category)? onCategorySelected;

  const CategoryTabBar({
    super.key,
    required this.categories,
    this.selectedCategoryId,
    this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 56,
          child: Row(
            children: [
              Expanded(
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return _CategoryTab(
                      category: category,
                      isSelected: category.id == selectedCategoryId,
                      onTap: () => onCategorySelected?.call(category),
                    );
                  },
                ),
              ),
              IconButton(
                tooltip: 'Bütün kateqoriyalar',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: const Icon(Icons.grid_view_rounded),
                onPressed: () => _showCategories(context),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 4, 12, 4),
          child: Text(
            'Başqa forma üçün kartı basılı saxlayın.',
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ),
      ],
    );
  }

  Future<void> _showCategories(BuildContext context) async {
    final selected = await showDialog<Category>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Kateqoriyalar'),
        children: [
          for (final category in categories)
            SimpleDialogOption(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              onPressed: () => Navigator.pop(context, category),
              child: Row(
                children: [
                  Icon(
                    CategoryIcons.getIcon(category.id),
                    color: CategoryIcons.getColor(category.id),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(category.nameAz)),
                  if (category.id == selectedCategoryId)
                    const Icon(Icons.check, color: AppTheme.primaryColor),
                ],
              ),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context),
            child: const Text('Bağla'),
          ),
        ],
      ),
    );
    if (selected != null) onCategorySelected?.call(selected);
  }
}

/// Individual tab chip showing category icon and name.
/// Highlights when selected with primary color background.
class _CategoryTab extends StatelessWidget {
  final Category category;
  final bool isSelected;
  final VoidCallback? onTap;

  const _CategoryTab({
    required this.category,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconData = CategoryIcons.getIcon(category.id);
    final iconColor = CategoryIcons.getColor(category.id);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppTheme.minTouchTarget,
              minWidth: AppTheme.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryColor
                  : AppTheme.cardBackground,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isSelected ? AppTheme.primaryColor : AppTheme.cardBorder,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  iconData,
                  size: 20,
                  color: isSelected ? Colors.white : iconColor,
                ),
                const SizedBox(width: 6),
                Text(
                  category.nameAz,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
