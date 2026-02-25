import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/card.dart';
import '../../domain/services/az_word_reorder.dart';
import '../providers/app_providers.dart';
import '../providers/sentence_provider.dart';
import '../providers/vocabulary_providers.dart';
import '../utils/responsive_utils.dart';
import 'admin/admin_dashboard.dart';
import 'widgets/category_tab_bar.dart';
import 'widgets/core_word_grid.dart';
import 'widgets/fringe_word_grid.dart';
import 'widgets/grammar_popup.dart';
import 'widgets/sentence_bar.dart';

/// Main AAC screen with 4-tier layout:
/// 1. Sentence Bar - displays current phrase and speak button
/// 2. Core Word Grid - always-visible essential words (L1 core words)
/// 3. Category Tabs - horizontal scrolling category selector
/// 4. Fringe Word Grid - words from selected category with L1/L2 "More" button
class MainAacScreen extends ConsumerStatefulWidget {
  const MainAacScreen({super.key});

  @override
  ConsumerState<MainAacScreen> createState() => _MainAacScreenState();
}

class _MainAacScreenState extends ConsumerState<MainAacScreen> {
  String? _selectedCategoryId;

  void _onWordTapped(AacCard card) {
    // Add to sentence
    ref.read(sentenceNotifierProvider.notifier).addWord(card);
    // Play audio immediately
    if (card.hasAudio) {
      ref.read(audioServiceProvider).play(card.audioUri);
    }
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

  void _showGrammarPopup(AacCard card) async {
    final variations = await ref.read(wordVariationsProvider(card.id).future);
    if (variations.isEmpty || !mounted) return;

    final selected = await showGrammarPopup(
      context: context,
      wordLabel: card.labelAz,
      variations: variations,
      onPreview: (v) {
        if (v.audioUri != null) {
          ref.read(audioServiceProvider).play(v.audioUri);
        }
      },
    );

    if (selected != null && mounted) {
      // Add the variation form to sentence as a token
      ref.read(sentenceNotifierProvider.notifier).addToken(
        WordToken(
          text: selected.form,
          role: card.grammarRole,
          audioUri: selected.audioUri,
        ),
      );
      if (selected.audioUri != null) {
        ref.read(audioServiceProvider).play(selected.audioUri);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(visibleCategoriesProvider);
    final settingsAsync = ref.watch(appSettingsProvider);

    // Determine grid columns from settings
    final gridSize = settingsAsync.whenData((s) => s.gridSize).valueOrNull ?? 3;
    final responsiveColumns = ResponsiveUtils.getCardGridColumns(context, gridSize);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo.png',
                width: 36,
                height: 36,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.record_voice_over,
                  size: 36,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text('Səsim'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Tənzimləmələr',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AdminDashboard()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // TIER 1: Sentence Bar
          SentenceBar(
            onSpeak: _onSpeak,
            onClear: () => ref.read(sentenceNotifierProvider.notifier).clear(),
            onBackspace: () => ref.read(sentenceNotifierProvider.notifier).removeLastWord(),
          ),

          // TIER 2: Core Word Grid (always visible)
          CoreWordGrid(
            onWordTapped: _onWordTapped,
            onWordLongPressed: _showGrammarPopup,
          ),

          const Divider(height: 1),

          // TIER 3: Category Tabs
          categoriesAsync.when(
            data: (categories) {
              // Filter out the core-words category (already shown in tier 2)
              final fringeCategories = categories
                  .where((c) => c.id != 'core-words')
                  .toList();

              // Auto-select first category if none selected
              if (_selectedCategoryId == null && fringeCategories.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    setState(() {
                      _selectedCategoryId = fringeCategories.first.id;
                    });
                  }
                });
              }

              return CategoryTabBar(
                categories: fringeCategories,
                selectedCategoryId: _selectedCategoryId ?? fringeCategories.firstOrNull?.id,
                onCategorySelected: (cat) => setState(() => _selectedCategoryId = cat.id),
              );
            },
            loading: () => const SizedBox(
              height: 48,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
            error: (error, stack) => SizedBox(
              height: 48,
              child: Center(
                child: Text(
                  'Kateqoriya xətası',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
          ),

          // TIER 4: Fringe Word Grid
          Expanded(
            child: _selectedCategoryId != null
                ? FringeWordGrid(
                    categoryId: _selectedCategoryId!,
                    crossAxisCount: responsiveColumns,
                    onWordTapped: _onWordTapped,
                    onWordLongPressed: _showGrammarPopup,
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.touch_app,
                          size: 64,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Kateqoriya seçin',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
