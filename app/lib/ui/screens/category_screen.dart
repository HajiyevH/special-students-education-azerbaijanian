import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/card.dart';
import '../providers/app_providers.dart';
import '../providers/sentence_provider.dart';
import '../utils/responsive_utils.dart';
import 'widgets/card_tile.dart';
import 'widgets/sentence_bar.dart';

/// Category board screen with card grid and sentence bar
class CategoryScreen extends ConsumerStatefulWidget {
  final String categoryId;
  final String categoryName;

  const CategoryScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  void _onCardTap(AacCard card) {
    // Play card audio if available
    final audioService = ref.read(audioServiceProvider);
    if (card.hasAudio) {
      audioService.play(card.audioUri);
    }

    // Add word to sentence via provider
    ref.read(sentenceNotifierProvider.notifier).addWord(card);

    // Show feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(card.labelAz),
        duration: const Duration(milliseconds: 500),
      ),
    );
  }

  Future<void> _onSpeak() async {
    final audioService = ref.read(audioServiceProvider);
    final notifier = ref.read(sentenceNotifierProvider.notifier);

    final audioSequence = notifier.getAudioSequence();
    if (audioSequence.isNotEmpty) {
      await audioService.playSequence(audioSequence);
    }

    final state = ref.read(sentenceNotifierProvider);
    if (mounted && state.displayText.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Danışır: ${state.displayText}')),
      );
    }
  }

  void _onClear() {
    ref.read(sentenceNotifierProvider.notifier).clear();
  }

  void _onBackspace() {
    ref.read(sentenceNotifierProvider.notifier).removeLastWord();
  }

  @override
  Widget build(BuildContext context) {
    final cardsAsync = ref.watch(categoryCardsProvider(widget.categoryId));
    final settingsAsync = ref.watch(appSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
      ),
      body: Column(
        children: [
          // Sentence bar
          Container(
            constraints: BoxConstraints(
              maxWidth: ResponsiveUtils.getSentenceBarMaxWidth(context) ?? double.infinity,
            ),
            child: SentenceBar(
              onSpeak: _onSpeak,
              onClear: _onClear,
              onBackspace: _onBackspace,
            ),
          ),
          
          // Card grid
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: ResponsiveUtils.getSentenceBarMaxWidth(context) ?? double.infinity,
                ),
                child: Padding(
                  padding: ResponsiveUtils.getScreenPadding(context),
                  child: cardsAsync.when(
                    data: (cards) => settingsAsync.when(
                      data: (settings) => _buildCardGrid(cards, settings.gridSize, settings.showLabels),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (error, stack) => Center(child: Text('Xəta: $error')),
                    ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, stack) => Center(
                      child: Text('Xəta: $error'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardGrid(List<AacCard> cards, int gridSize, bool showLabels) {
    // Get responsive column count based on screen size and user setting
    final responsiveColumns = ResponsiveUtils.getCardGridColumns(context, gridSize);
    
    if (cards.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.grid_off, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'Bu kateqoriyada kart yoxdur',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: responsiveColumns,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.8,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        return CardTile(
          card: card,
          onTap: () => _onCardTap(card),
          showLabel: showLabels,
        );
      },
    );
  }
}
