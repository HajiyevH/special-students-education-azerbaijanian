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
    final settings = await ref.read(appSettingsProvider.future);
    final audioService = ref.read(audioServiceProvider);
    
    // Build sequence: base phrase audio + all card audio URIs
    final baseAudioUri = _selectedBasePhrase == 0 
        ? settings.basePhrase1AudioUri 
        : settings.basePhrase2AudioUri;
    
    final sequence = [baseAudioUri, ..._phraseAudioUris];
    
    // Play the sequence
    await audioService.playSequence(sequence);
    
    // Also show text feedback
    final basePhrase = _selectedBasePhrase == 0 
        ? settings.basePhrase1Text 
        : settings.basePhrase2Text;
    final fullPhrase = [basePhrase, ..._phraseTokens].join(' ');
    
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
                data: (cards) => _buildCardGrid(cards),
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

  Widget _buildCardGrid(List<AacCard> cards) {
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
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        return CardTile(
          card: card,
          onTap: () => _onCardTap(card),
        );
      },
    );
  }
}
