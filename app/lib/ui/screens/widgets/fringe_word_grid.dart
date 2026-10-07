import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/card.dart';
import '../../providers/vocabulary_providers.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import 'card_tile.dart';

/// Grid of fringe words for a category.
/// Shows L1 words immediately, L2 words behind "Daha çox" button.
class FringeWordGrid extends ConsumerStatefulWidget {
  final String categoryId;
  final void Function(AacCard card)? onWordTapped;
  final void Function(AacCard card)? onWordLongPressed;
  final int crossAxisCount;
  final String Function(AacCard)? labelForCard;

  const FringeWordGrid({
    super.key,
    required this.categoryId,
    this.onWordTapped,
    this.onWordLongPressed,
    this.crossAxisCount = 3,
    this.labelForCard,
  });

  @override
  ConsumerState<FringeWordGrid> createState() => _FringeWordGridState();
}

class _FringeWordGridState extends ConsumerState<FringeWordGrid> {
  bool _showL2 = false;

  @override
  void didUpdateWidget(FringeWordGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset L2 visibility when category changes
    if (oldWidget.categoryId != widget.categoryId) {
      setState(() => _showL2 = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l1Words = ref.watch(categoryWordsL1Provider(widget.categoryId));
    final l2Words = ref.watch(categoryWordsL2Provider(widget.categoryId));

    return l1Words.when(
      data: (words) => _buildContent(
        context,
        words,
        hasMore: l2Words.valueOrNull?.isNotEmpty ?? false,
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Xəta: $e')),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<AacCard> l1Words, {
    required bool hasMore,
  }) {
    if (!_showL2) {
      return _buildSingleGrid(context, l1Words, showMoreButton: hasMore);
    }

    // When L2 is shown, combine L1 + L2 words in a single grid
    final l2Words = ref.watch(categoryWordsL2Provider(widget.categoryId));

    return l2Words.when(
      data: (l2) =>
          _buildSingleGrid(context, [...l1Words, ...l2], showMoreButton: false),
      loading: () => Column(
        children: [
          Expanded(
            child: _buildSingleGrid(context, l1Words, showMoreButton: false),
          ),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: CircularProgressIndicator(),
          ),
        ],
      ),
      error: (e, _) => Column(
        children: [
          Expanded(
            child: _buildSingleGrid(context, l1Words, showMoreButton: false),
          ),
          Padding(padding: const EdgeInsets.all(8.0), child: Text('Xəta: $e')),
        ],
      ),
    );
  }

  Widget _buildSingleGrid(
    BuildContext context,
    List<AacCard> words, {
    required bool showMoreButton,
  }) {
    final itemCount = words.length + (showMoreButton ? 1 : 0);
    final settings = ref.watch(appSettingsProvider).valueOrNull;

    if (itemCount == 0) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.grid_off, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'Bu kateqoriyada söz yoxdur',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 144,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        // "Daha çox" button as the last item
        if (showMoreButton && index == words.length) {
          return _MoreButton(onTap: () => setState(() => _showL2 = true));
        }

        final card = words[index];
        return CardTile(
          card: card,
          displayLabel: widget.labelForCard?.call(card),
          showLabel: settings?.showLabels ?? true,
          animationsEnabled: settings?.animationsEnabled ?? true,
          onTap: () => widget.onWordTapped?.call(card),
          onLongPress: () => widget.onWordLongPressed?.call(card),
        );
      },
    );
  }
}

/// "Daha çox" (More) button styled as a grid tile.
/// Reveals L2 words when tapped.
class _MoreButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _MoreButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppTheme.minTouchTarget,
            minWidth: AppTheme.minTouchTarget,
          ),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
            border: Border.all(
              color: AppTheme.primaryColor.withValues(alpha: 0.4),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.expand_more, size: 32, color: AppTheme.primaryColor),
              const SizedBox(height: 4),
              Text(
                'Daha çox',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
