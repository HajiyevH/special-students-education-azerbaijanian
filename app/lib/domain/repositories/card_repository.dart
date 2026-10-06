import '../entities/card.dart';
import '../entities/grammar_variation.dart';

/// Repository interface for Card operations
abstract class CardRepository {
  /// Get all cards ordered by sort_order
  Future<List<AacCard>> getAll();
  Stream<List<AacCard>> watchAll();
  Future<List<GrammarVariation>> getVariations(String wordId);

  /// Get cards by category ID, optionally filtering hidden cards
  Future<List<AacCard>> getByCategory(
    String categoryId, {
    bool visibleOnly = true,
  });

  /// Get all core words (always visible, independent of categories)
  Future<List<AacCard>> getCoreWords({bool visibleOnly = true});

  /// Get a single card by ID
  Future<AacCard?> getById(String id);

  /// Insert a new card
  Future<void> insert(AacCard card);

  /// Update an existing card
  Future<void> update(AacCard card);

  /// Delete a card by ID
  Future<void> delete(String id);

  /// Update sort order for cards within a category
  Future<void> updateSortOrder(String categoryId, List<String> orderedIds);

  /// Check if any cards exist
  Future<bool> hasAny();

  /// Watch cards for a specific category
  Stream<List<AacCard>> watchByCategory(
    String categoryId, {
    bool visibleOnly = true,
  });

  /// Watch core words for reactive updates
  Stream<List<AacCard>> watchCoreWords({bool visibleOnly = true});

  /// Insert multiple cards at once (for seed import)
  Future<void> insertAll(List<AacCard> cards);
}
