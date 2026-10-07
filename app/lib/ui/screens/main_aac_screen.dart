import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/card.dart';
import '../../domain/entities/category.dart';
import '../../domain/services/az_predicate_agreement.dart';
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
  bool _isSpeaking = false;
  int _tapOperation = 0;

  Future<void> _onWordTapped(AacCard card) async {
    final operation = ++_tapOperation;
    // Add to sentence
    final notifier = ref.read(sentenceNotifierProvider.notifier);
    final tappedForm = notifier.previewCard(card);
    final token = notifier.addWord(card);
    if (token.adjectiveRoot != null ||
        token.verbRoot != null ||
        token.nounRoot != null) {
      // Load recorded/generated whole-word forms without delaying board taps.
      ref
          .read(wordVariationsProvider(card.id).future)
          .then((variations) {
            if (!mounted) return;
            notifier.setFormAudio(token, {
              for (final variation in variations)
                if (variation.audioUri?.trim().isNotEmpty ?? false)
                  AzPredicateAgreement.lower(variation.form):
                      variation.audioUri!,
            });
          })
          .catchError((Object _) {});
    }
    // Play audio immediately
    final audio = ref.read(audioServiceProvider);
    final files = ref.read(fileServiceProvider);
    try {
      await audio.stop();
      if (!mounted || operation != _tapOperation) return;
      String? feedbackAudio = card.audioUri;
      if (AzPredicateAgreement.lower(tappedForm) !=
          AzPredicateAgreement.lower(card.labelAz)) {
        final variations = await ref.read(
          wordVariationsProvider(card.id).future,
        );
        feedbackAudio = null;
        for (final variation in variations) {
          if (AzPredicateAgreement.lower(variation.form) ==
                  AzPredicateAgreement.lower(tappedForm) &&
              (variation.audioUri?.isNotEmpty ?? false)) {
            feedbackAudio = variation.audioUri;
            break;
          }
        }
      }
      final available =
          feedbackAudio != null && await files.fileExists(feedbackAudio);
      if (!mounted || operation != _tapOperation) return;
      if (available) {
        await audio.play(feedbackAudio);
      } else {
        _showMessage('Səs yoxdur');
      }
    } catch (_) {
      _showMessage('Səs səsləndirilə bilmədi');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onSpeak() async {
    final audio = ref.read(audioServiceProvider);
    if (_isSpeaking) {
      await audio.stop();
      if (mounted) setState(() => _isSpeaking = false);
      return;
    }
    final state = ref.read(sentenceNotifierProvider);
    if (state.processedResult?.orderedTokens.any(
          (t) =>
              t.requiresExactAudio &&
              (t.audioUri == null || t.audioUri!.isEmpty),
        ) ??
        false) {
      _showMessage('Bu söz formasının səsi hələ yoxdur');
      return;
    }
    final sequence = ref
        .read(sentenceNotifierProvider.notifier)
        .getAudioSequence();
    if (sequence.isEmpty) {
      _showMessage('Səs yoxdur');
      return;
    }
    if (sequence.length < state.rawTokens.length) {
      _showMessage('Bəzi sözlərin səsi yoxdur');
    }
    setState(() => _isSpeaking = true);
    try {
      await audio.playSequence(sequence);
    } catch (_) {
      _showMessage('Səs səsləndirilə bilmədi');
    } finally {
      if (mounted) setState(() => _isSpeaking = false);
    }
  }

  void _showGrammarPopup(AacCard card) async {
    final variations = await ref.read(wordVariationsProvider(card.id).future);
    if (!mounted) return;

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
      ref.read(sentenceNotifierProvider.notifier).addVariation(card, selected);
      if (selected.audioUri != null) {
        ref.read(audioServiceProvider).play(selected.audioUri);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(sentenceNotifierProvider);
    final categoriesAsync = ref.watch(visibleCategoriesProvider);
    final settings = ref.watch(appSettingsProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 48,
        title: const Text('Səsim'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'İdarəetmə',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AdminDashboard()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            SentenceBar(
              isSpeaking: _isSpeaking,
              onSpeak: _onSpeak,
              onClear: () {
                ref.read(audioServiceProvider).stop();
                ref.read(sentenceNotifierProvider.notifier).clear();
              },
              onBackspace: () =>
                  ref.read(sentenceNotifierProvider.notifier).removeLastWord(),
            ),
            Expanded(
              child: categoriesAsync.when(
                data: (categories) => _buildBoard(
                  context,
                  categories.where((c) => c.id != 'core-words').toList(),
                  settings?.gridSize ?? 3,
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(
                  child: TextButton.icon(
                    onPressed: () => ref.invalidate(visibleCategoriesProvider),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Yenidən cəhd et'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoard(
    BuildContext context,
    List<Category> categories,
    int gridSize,
  ) {
    final selectedId = categories.any((c) => c.id == _selectedCategoryId)
        ? _selectedCategoryId
        : categories.firstOrNull?.id;
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            constraints.maxWidth >= 700 && constraints.maxHeight < 480;
        final core = CoreWordGrid(
          labelForCard: ref.read(sentenceNotifierProvider.notifier).previewCard,
          fillAvailableSpace: sideBySide,
          maxVisibleRows: constraints.maxHeight < 380 ? 1 : 2,
          onWordTapped: _onWordTapped,
          onWordLongPressed: _showGrammarPopup,
        );
        final vocabulary = Column(
          children: [
            CategoryTabBar(
              categories: categories,
              selectedCategoryId: selectedId,
              onCategorySelected: (category) =>
                  setState(() => _selectedCategoryId = category.id),
            ),
            Expanded(
              child: selectedId == null
                  ? const Center(child: Text('Kateqoriya yoxdur'))
                  : LayoutBuilder(
                      builder: (context, board) {
                        final desiredColumns =
                            ResponsiveUtils.getCardGridColumns(
                              context,
                              gridSize,
                            );
                        final fits = ((board.maxWidth - 24) / 92).floor().clamp(
                          2,
                          6,
                        );
                        return FringeWordGrid(
                          labelForCard: ref
                              .read(sentenceNotifierProvider.notifier)
                              .previewCard,
                          categoryId: selectedId,
                          crossAxisCount: desiredColumns.clamp(2, fits),
                          onWordTapped: _onWordTapped,
                          onWordLongPressed: _showGrammarPopup,
                        );
                      },
                    ),
            ),
          ],
        );
        if (sideBySide) {
          return Row(
            children: [
              SizedBox(width: 232, child: core),
              const VerticalDivider(width: 1),
              Expanded(child: vocabulary),
            ],
          );
        }
        return Column(
          children: [
            core,
            const Divider(height: 1),
            Expanded(child: vocabulary),
          ],
        );
      },
    );
  }
}
