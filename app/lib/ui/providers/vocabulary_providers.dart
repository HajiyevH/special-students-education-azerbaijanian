import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/card.dart';
import '../../domain/entities/grammar_variation.dart';
import '../../domain/services/az_word_forms.dart';
import '../../domain/services/az_predicate_agreement.dart';
import 'app_providers.dart';

part 'vocabulary_providers.g.dart';

/// Provider for core words at L1 priority (always visible on main screen)
@riverpod
Stream<List<AacCard>> coreWordsL1(CoreWordsL1Ref ref) {
  return ref
      .watch(cardRepositoryProvider)
      .watchCoreWords(visibleOnly: true)
      .map(
        (cards) => cards
            .where((c) => c.priorityLevel == PriorityLevel.level1)
            .toList(),
      );
}

/// Provider for fringe words in a category at L1 priority
@riverpod
Stream<List<AacCard>> categoryWordsL1(
  CategoryWordsL1Ref ref,
  String categoryId,
) {
  return ref
      .watch(cardRepositoryProvider)
      .watchByCategory(categoryId, visibleOnly: true)
      .map(
        (cards) => cards
            .where((c) => !c.isCore && c.priorityLevel == PriorityLevel.level1)
            .toList(),
      );
}

/// Provider for fringe words in a category at L2 priority
@riverpod
Stream<List<AacCard>> categoryWordsL2(
  CategoryWordsL2Ref ref,
  String categoryId,
) {
  return ref
      .watch(cardRepositoryProvider)
      .watchByCategory(categoryId, visibleOnly: true)
      .map(
        (cards) => cards
            .where((c) => !c.isCore && c.priorityLevel == PriorityLevel.level2)
            .toList(),
      );
}

/// Provider for grammar variations of a specific word
@riverpod
Future<List<GrammarVariation>> wordVariations(
  WordVariationsRef ref,
  String wordId,
) async {
  final repo = ref.watch(cardRepositoryProvider);
  final stored = await repo.getVariations(wordId);
  final card = await repo.getById(wordId);
  if (card == null) return stored;
  final forms = AzWordForms();
  final generated = forms
      .generate(
        id: card.id,
        label: card.labelAz,
        wordType: card.wordType.name,
        rootForm: card.rootForm,
      )
      .map((form) {
        final audio = stored
            .where(
              (v) => v.form == form.form && (v.audioUri?.isNotEmpty ?? false),
            )
            .firstOrNull
            ?.audioUri;
        if (audio != null) return form.copyWith(audioUri: audio);
        return AzPredicateAgreement.lower(form.form) ==
                    AzPredicateAgreement.lower(card.labelAz) &&
                card.hasAudio
            ? form.copyWith(audioUri: card.audioUri)
            : form;
      })
      .toList();
  return forms.merge(stored, generated);
}

/// Provider for searching words across all categories by label
@riverpod
Future<List<AacCard>> wordSearch(WordSearchRef ref, String query) async {
  if (query.isEmpty) return [];
  final allCards = await ref.watch(cardRepositoryProvider).getAll();
  final lowerQuery = query
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase();
  return allCards
      .where(
        (c) => c.labelAz
            .replaceAll('İ', 'i')
            .replaceAll('I', 'ı')
            .toLowerCase()
            .contains(lowerQuery),
      )
      .toList();
}
