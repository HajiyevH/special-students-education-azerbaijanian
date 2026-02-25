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

    return SizedBox(
      height: AppTheme.minTouchTarget,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category.id == selectedCategoryId;
          return _CategoryTab(
            category: category,
            isSelected: isSelected,
            onTap: () => onCategorySelected?.call(category),
          );
        },
      ),
    );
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
            padding: const EdgeInsets.symmetric(horizontal: 12),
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
                    fontSize: 13,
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
