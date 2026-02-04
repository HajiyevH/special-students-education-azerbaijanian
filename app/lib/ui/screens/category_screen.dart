import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/card.dart';
import '../providers/app_providers.dart';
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
  final List<String> _phraseTokens = [];
  final List<String?> _phraseAudioUris = [];
  int _selectedBasePhrase = 0; // 0 = İstəyirəm, 1 = Mənə kömək et

  void _onCardTap(AacCard card) {
    // Play card audio if available
    final audioService = ref.read(audioServiceProvider);
    if (card.hasAudio) {
      audioService.play(card.audioUri);
    }
    
    setState(() {
      _phraseTokens.add(card.labelAz);
      _phraseAudioUris.add(card.audioUri);
    });
    
    // Show feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(card.labelAz),
        duration: const Duration(milliseconds: 500),
      ),
    );
  }

  Future<void> _onSpeak() async {
    final settingsRepo = ref.read(settingsRepositoryProvider);
    final settings = await settingsRepo.get();
    final audioService = ref.read(audioServiceProvider);
    
    // Build sequence: card audio URIs + base phrase audio (Azerbaijani word order)
    final baseAudioUri = _selectedBasePhrase == 0 
        ? settings.basePhrase1AudioUri 
        : settings.basePhrase2AudioUri;
    
    final sequence = [..._phraseAudioUris, baseAudioUri];
    
    // Play the sequence
    await audioService.playSequence(sequence);
    
    // Also show text feedback (cards first, then base phrase)
    final basePhrase = _selectedBasePhrase == 0 
        ? settings.basePhrase1Text 
        : settings.basePhrase2Text;
    final fullPhrase = [..._phraseTokens, basePhrase].join(' ');
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Danışır: $fullPhrase')),
      );
    }
  }

  void _onClear() {
    setState(() {
      _phraseTokens.clear();
      _phraseAudioUris.clear();
    });
  }

  void _onBackspace() {
    if (_phraseTokens.isNotEmpty) {
      setState(() {
        _phraseTokens.removeLast();
        _phraseAudioUris.removeLast();
      });
    }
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
          SentenceBar(
            selectedBasePhrase: _selectedBasePhrase,
            tokens: _phraseTokens,
            onBasePhraseChanged: (index) {
              setState(() {
                _selectedBasePhrase = index;
              });
            },
            onSpeak: _onSpeak,
            onClear: _onClear,
            onBackspace: _onBackspace,
          ),
          
          // Card grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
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
        ],
      ),
    );
  }

  Widget _buildCardGrid(List<AacCard> cards, int gridSize, bool showLabels) {
    // Clamp gridSize to valid range (2-6) for safety
    final safeGridSize = gridSize.clamp(2, 6);
    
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
        crossAxisCount: safeGridSize,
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
