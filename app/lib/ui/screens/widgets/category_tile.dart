import 'package:flutter/material.dart';

import '../../../domain/entities/category.dart';
import '../../theme/app_theme.dart';

/// A category tile widget for the home screen grid
/// 
/// Features:
/// - Displays category icon and name
/// - Visual feedback on tap
/// - Accessible touch target
class CategoryTile extends StatelessWidget {
  final Category category;
  final IconData icon;
  final Color? iconColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const CategoryTile({
    super.key,
    required this.category,
    required this.icon,
    this.iconColor,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
            border: Border.all(color: AppTheme.cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: (iconColor ?? AppTheme.primaryColor).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: iconColor ?? AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  category.nameAz,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Map of category IDs to icons
class CategoryIcons {
  CategoryIcons._();

  static const Map<String, IconData> icons = {
    'cat-001-food': Icons.restaurant,
    'cat-002-drinks': Icons.local_cafe,
    'cat-003-toys': Icons.toys,
    'cat-004-actions': Icons.directions_run,
    'cat-005-feelings': Icons.emoji_emotions,
    'cat-006-people': Icons.people,
    'cat-007-places': Icons.place,
  };

  static const Map<String, Color> colors = {
    'cat-001-food': Color(0xFFFF7043), // Orange
    'cat-002-drinks': Color(0xFF42A5F5), // Blue
    'cat-003-toys': Color(0xFFAB47BC), // Purple
    'cat-004-actions': Color(0xFF66BB6A), // Green
    'cat-005-feelings': Color(0xFFFFCA28), // Yellow
    'cat-006-people': Color(0xFFEC407A), // Pink
    'cat-007-places': Color(0xFF26A69A), // Teal
  };

  static IconData getIcon(String categoryId) {
    return icons[categoryId] ?? Icons.category;
  }

  static Color getColor(String categoryId) {
    return colors[categoryId] ?? AppTheme.primaryColor;
  }
}
