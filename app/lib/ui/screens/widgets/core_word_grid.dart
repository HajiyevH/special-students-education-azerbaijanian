import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/card.dart';
import '../../../domain/entities/grammar_variation.dart';
import '../../providers/vocabulary_providers.dart';
import '../../theme/app_theme.dart';

/// Grid of core words (L1 priority) always visible on the main screen.
/// Follows Crescendo model: core words = building blocks of language.
class CoreWordGrid extends ConsumerWidget {
  /// Called when a core word is tapped
  final void Function(AacCard card)? onWordTapped;

  /// Called when a core word is long-pressed (for grammar popup)
  final void Function(AacCard card)? onWordLongPressed;

  /// Maximum number of rows to show (before scrolling)
  final int maxVisibleRows;

  const CoreWordGrid({
    super.key,
    this.onWordTapped,
    this.onWordLongPressed,
    this.maxVisibleRows = 2,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coreWords = ref.watch(coreWordsL1Provider);

    return coreWords.when(
      data: (words) => _buildGrid(context, words),
      loading: () => const SizedBox(
        height: 100,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => SizedBox(
        height: 100,
        child: Center(child: Text('Xəta: $e')),
      ),
    );
  }

  Widget _buildGrid(BuildContext context, List<AacCard> words) {
    if (words.isEmpty) {
      return const SizedBox.shrink();
    }

    // Responsive columns: phone=4, tablet=6
    final screenWidth = MediaQuery.of(context).size.width;
    final columns = screenWidth > 600 ? 6 : 4;

    return SizedBox(
      height: _calculateHeight(words.length, columns, screenWidth),
      child: GridView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
          childAspectRatio: 1.4, // Wider than tall for text-heavy core words
        ),
        itemCount: words.length,
        itemBuilder: (context, index) => _CoreWordTile(
          card: words[index],
          onTap: () => onWordTapped?.call(words[index]),
          onLongPress: () => onWordLongPressed?.call(words[index]),
        ),
      ),
    );
  }

  double _calculateHeight(int itemCount, int columns, double screenWidth) {
    final rows = (itemCount / columns).ceil();
    final visibleRows = rows.clamp(1, maxVisibleRows);
    // Compute actual item height from available width and aspect ratio
    const horizontalPadding = 16.0; // 8 each side
    const spacing = 6.0;
    final totalSpacing = (columns - 1) * spacing;
    final itemWidth = (screenWidth - horizontalPadding - totalSpacing) / columns;
    final itemHeight = itemWidth / 1.4; // matches childAspectRatio
    return (visibleRows * (itemHeight + spacing)) + 8;
  }
}

/// A single core word tile with Fitzgerald Key color coding
class _CoreWordTile extends StatelessWidget {
  final AacCard card;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const _CoreWordTile({
    required this.card,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final role = card.grammarRole;
    final color = _colorForRole(role);

    return Material(
      color: color.withOpacity(0.15),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppTheme.minTouchTarget,
            minWidth: AppTheme.minTouchTarget,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Text(
            card.labelAz,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  Color _colorForRole(GrammarRole role) {
    switch (role) {
      case GrammarRole.directObject:
        return const Color(0xFFFFA000); // Gold
      case GrammarRole.verb:
        return const Color(0xFF4CAF50); // Green
      case GrammarRole.modifier:
        return const Color(0xFF2196F3); // Blue
      case GrammarRole.subject:
        return const Color(0xFFFBC02D); // Yellow
      case GrammarRole.social:
        return const Color(0xFFE91E63); // Pink
      case GrammarRole.question:
        return const Color(0xFF9C27B0); // Purple
      default:
        return const Color(0xFF9E9E9E); // Gray
    }
  }
}
