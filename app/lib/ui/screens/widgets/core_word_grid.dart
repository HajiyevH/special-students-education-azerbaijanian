import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/card.dart';
import '../../providers/vocabulary_providers.dart';
import 'card_tile.dart';
import '../../providers/app_providers.dart';

/// Grid of core words (L1 priority) always visible on the main screen.
/// Follows Crescendo model: core words = building blocks of language.
class CoreWordGrid extends ConsumerWidget {
  /// Called when a core word is tapped
  final void Function(AacCard card)? onWordTapped;

  /// Called when a core word is long-pressed (for grammar popup)
  final void Function(AacCard card)? onWordLongPressed;

  /// Maximum number of rows to show (before scrolling)
  final int maxVisibleRows;
  final bool fillAvailableSpace;
  final String Function(AacCard)? labelForCard;

  const CoreWordGrid({
    super.key,
    this.onWordTapped,
    this.onWordLongPressed,
    this.maxVisibleRows = 2,
    this.fillAvailableSpace = false,
    this.labelForCard,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coreWords = ref.watch(coreWordsL1Provider);

    return coreWords.when(
      data: (words) => _buildGrid(context, ref, words),
      loading: () => const SizedBox(
        height: 100,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) =>
          SizedBox(height: 100, child: Center(child: Text('Xəta: $e'))),
    );
  }

  Widget _buildGrid(BuildContext context, WidgetRef ref, List<AacCard> words) {
    if (words.isEmpty) return const SizedBox.shrink();
    final settings = ref.watch(appSettingsProvider).valueOrNull;
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final columns = (constraints.maxWidth / (96 * textScale.clamp(1, 2)))
            .floor()
            .clamp(2, 6);
        final tileHeight = 104.0 + 32.0 * (textScale.clamp(1.0, 2.0) - 1.0);
        final rows = (words.length / columns).ceil().clamp(1, maxVisibleRows);
        final grid = GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            mainAxisExtent: tileHeight,
          ),
          itemCount: words.length,
          itemBuilder: (context, index) => CardTile(
            card: words[index],
            displayLabel: labelForCard?.call(words[index]),
            showLabel: settings?.showLabels ?? true,
            animationsEnabled: settings?.animationsEnabled ?? true,
            onTap: () => onWordTapped?.call(words[index]),
            onLongPress: () => onWordLongPressed?.call(words[index]),
          ),
        );
        return fillAvailableSpace
            ? grid
            : SizedBox(height: rows * (tileHeight + 8) + 8, child: grid);
      },
    );
  }
}
