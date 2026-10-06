import 'package:flutter/material.dart';

/// Utility functions for responsive layout based on screen size
class ResponsiveUtils {
  ResponsiveUtils._();

  /// Get responsive column count for category grid
  /// - Phone portrait: 2 columns
  /// - Tablet portrait: 3 columns
  /// - Tablet landscape: 4 columns
  static int getCategoryGridColumns(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 900) return 4; // Tablet landscape
    if (width > 600) return 3; // Tablet portrait
    return 2; // Phone
  }

  /// Get responsive column count for card grid
  /// Uses user setting as base, but adjusts for screen size
  /// - Phone: Use user setting (2-6)
  /// - Tablet portrait: User setting + 1 (max 6)
  /// - Tablet landscape: User setting + 2 (max 6)
  static int getCardGridColumns(BuildContext context, int userGridSize) {
    final width = MediaQuery.of(context).size.width;
    final safeGridSize = userGridSize.clamp(2, 6);
    final textScale = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(
      1,
      2,
    );
    final maxReadableColumns = ((width - 24) / (92 * textScale)).floor().clamp(
      2,
      6,
    );

    if (width > 900) {
      // Tablet landscape: add 2 columns
      return (safeGridSize + 2).clamp(2, maxReadableColumns);
    } else if (width > 600) {
      // Tablet portrait: add 1 column
      return (safeGridSize + 1).clamp(2, maxReadableColumns);
    }
    // Phone: use setting as-is
    return safeGridSize.clamp(2, maxReadableColumns);
  }

  /// Get responsive column count for admin card list
  /// - Phone: 3 columns
  /// - Tablet portrait: 4 columns
  /// - Tablet landscape: 6 columns
  static int getAdminCardGridColumns(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 900) return 6; // Tablet landscape
    if (width > 600) return 4; // Tablet portrait
    return 3; // Phone
  }

  /// Get responsive column count for core word bar
  /// - Phone: 2 columns
  /// - Tablet: 3 columns
  static int getCoreWordBarColumns(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 600) return 3; // Tablet (both orientations)
    return 2; // Phone
  }

  /// Check if device is tablet size
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width > 600;
  }

  /// Check if device is in landscape mode
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Get max width for sentence bar on wide screens
  /// Returns null for phones, constrains width on tablets
  static double? getSentenceBarMaxWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 900) return 800; // Constrain on large tablets/landscape
    if (width > 600) return 600; // Constrain on tablets
    return null; // Full width on phones
  }

  /// Get responsive padding based on screen size
  static EdgeInsets getScreenPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 900) {
      return const EdgeInsets.all(24); // More padding on tablets landscape
    } else if (width > 600) {
      return const EdgeInsets.all(20); // Medium padding on tablets
    }
    return const EdgeInsets.all(16); // Default phone padding
  }
}
