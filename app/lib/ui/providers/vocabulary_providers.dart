import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/card.dart';
import '../../domain/entities/grammar_variation.dart';
import 'app_providers.dart';

part 'vocabulary_providers.g.dart';

/// Provider for core words at L1 priority (always visible on main screen)
@riverpod
Future<List<AacCard>> coreWordsL1(CoreWordsL1Ref ref) async {
  final db = ref.watch(databaseProvider);
  final cards = await db.cardDao.getCoreWords(visibleOnly: true);
  return cards
      .where((c) => c.priorityLevel == PriorityLevel.level1)
      .toList();
}

/// Provider for fringe words in a category at L1 priority
@riverpod
Future<List<AacCard>> categoryWordsL1(
  CategoryWordsL1Ref ref,
  String categoryId,
) async {
  final db = ref.watch(databaseProvider);
  final cards = await db.cardDao.getByCategory(categoryId, visibleOnly: true);
  return cards
      .where((c) => c.priorityLevel == PriorityLevel.level1)
      .toList();
}

/// Provider for fringe words in a category at L2 priority
@riverpod
Future<List<AacCard>> categoryWordsL2(
  CategoryWordsL2Ref ref,
  String categoryId,
) async {
  final db = ref.watch(databaseProvider);
  final cards = await db.cardDao.getByCategory(categoryId, visibleOnly: true);
  return cards
      .where((c) => c.priorityLevel == PriorityLevel.level2)
      .toList();
}

/// Provider for grammar variations of a specific word
@riverpod
Future<List<GrammarVariation>> wordVariations(
  WordVariationsRef ref,
  String wordId,
) async {
  final db = ref.watch(databaseProvider);
  return db.grammarVariationDao.getVariationsForWord(wordId);
}

/// Provider for searching words across all categories by label
@riverpod
Future<List<AacCard>> wordSearch(
  WordSearchRef ref,
  String query,
) async {
  if (query.isEmpty) return [];
  final db = ref.watch(databaseProvider);
  final allCards = await db.cardDao.getAll();
  final lowerQuery = query.toLowerCase();
  return allCards
      .where((c) => c.labelAz.toLowerCase().contains(lowerQuery))
      .toList();
}
