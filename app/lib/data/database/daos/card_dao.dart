import 'package:drift/drift.dart';

import '../../../domain/entities/card.dart' as domain;
import '../../../domain/entities/grammar_variation.dart';
import '../../../domain/entities/word_type.dart';
import '../app_database.dart';
import '../tables/cards_table.dart';

part 'card_dao.g.dart';

/// Data Access Object for Cards table
@DriftAccessor(tables: [Cards])
class CardDao extends DatabaseAccessor<AppDatabase> with _$CardDaoMixin {
  CardDao(super.db);

  /// Get all cards ordered by sortOrder
  Future<List<domain.AacCard>> getAll() async {
    final query = select(cards)
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    final rows = await query.get();
    return rows.map(_rowToEntity).toList();
  }

  /// Get cards by category ID
  Future<List<domain.AacCard>> getByCategory(
    String categoryId, {
    bool visibleOnly = true,
  }) async {
    final query = select(cards)
      ..where((t) => t.categoryId.equals(categoryId))
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);

    if (visibleOnly) {
      query.where((t) => t.isHidden.equals(false));
    }

    final rows = await query.get();
    return rows.map(_rowToEntity).toList();
  }

  /// Get all core words (always visible, independent of categories)
  Future<List<domain.AacCard>> getCoreWords({bool visibleOnly = true}) async {
    final query = select(cards)
      ..where((t) => t.isCore.equals(true))
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);

    if (visibleOnly) {
      query.where((t) => t.isHidden.equals(false));
    }

    final rows = await query.get();
    return rows.map(_rowToEntity).toList();
  }

  /// Watch core words for reactive updates
  Stream<List<domain.AacCard>> watchCoreWords({bool visibleOnly = true}) {
    var query = select(cards)
      ..where((t) => t.isCore.equals(true))
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);

    if (visibleOnly) {
      query = query..where((t) => t.isHidden.equals(false));
    }

    return query.watch().map((rows) => rows.map(_rowToEntity).toList());
  }

  /// Get a single card by ID
  Future<domain.AacCard?> getById(String id) async {
    final query = select(cards)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _rowToEntity(row);
  }

  /// Insert a new card
  Future<void> insertCard(domain.AacCard card) async {
    await into(cards).insert(_entityToCompanion(card));
  }

  /// Insert multiple cards at once (for seed import)
  Future<void> insertAll(List<domain.AacCard> cardList) async {
    await batch((batch) {
      batch.insertAll(cards, cardList.map(_entityToCompanion).toList());
    });
  }

  /// Update an existing card
  Future<void> updateCard(domain.AacCard card) async {
    await (update(
      cards,
    )..where((t) => t.id.equals(card.id))).write(_entityToCompanion(card));
  }

  /// Delete a card by ID
  Future<void> deleteCard(String id) async {
    await transaction(() async {
      await attachedDatabase.grammarVariationDao.deleteVariationsForWord(id);
      await (delete(cards)..where((t) => t.id.equals(id))).go();
    });
  }

  /// Delete all cards in a category
  Future<void> deleteByCategory(String categoryId) async {
    await transaction(() async {
      final existing = await getByCategory(categoryId, visibleOnly: false);
      for (final card in existing) {
        await attachedDatabase.grammarVariationDao.deleteVariationsForWord(
          card.id,
        );
      }
      await (delete(cards)..where((t) => t.categoryId.equals(categoryId))).go();
    });
  }

  /// Update sort order for cards within a category
  Future<void> updateSortOrder(
    String categoryId,
    List<String> orderedIds,
  ) async {
    await transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        await (update(cards)..where((t) => t.id.equals(orderedIds[i]))).write(
          CardsCompanion(sortOrder: Value(i)),
        );
      }
    });
  }

  /// Check if any cards exist
  Future<bool> hasAny() async {
    final query = selectOnly(cards)..addColumns([cards.id]);
    query.limit(1);
    final result = await query.get();
    return result.isNotEmpty;
  }

  /// Count cards in a category
  Future<int> countByCategory(String categoryId) async {
    final count = cards.id.count();
    final query = selectOnly(cards)
      ..addColumns([count])
      ..where(cards.categoryId.equals(categoryId));
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }

  /// Watch cards for a specific category
  Stream<List<domain.AacCard>> watchByCategory(
    String categoryId, {
    bool visibleOnly = true,
  }) {
    var query = select(cards)
      ..where((t) => t.categoryId.equals(categoryId))
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);

    if (visibleOnly) {
      query = query..where((t) => t.isHidden.equals(false));
    }

    return query.watch().map((rows) => rows.map(_rowToEntity).toList());
  }

  /// Watch all cards
  Stream<List<domain.AacCard>> watchAll() {
    final query = select(cards)
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    return query.watch().map((rows) => rows.map(_rowToEntity).toList());
  }

  /// Convert database row to domain entity
  domain.AacCard _rowToEntity(Card row) {
    return domain.AacCard(
      id: row.id,
      categoryId: row.categoryId,
      labelAz: row.labelAz,
      imageUri: row.imageUri,
      audioUri: row.audioUri,
      isHidden: row.isHidden,
      sortOrder: row.sortOrder,
      wordType: WordTypeColors.fromString(row.wordType),
      isCore: row.isCore,
      priorityLevel: PriorityLevelParser.fromString(row.priorityLevel),
      grammarRole: GrammarRoleParser.fromString(row.grammarRole),
      rootForm: row.rootForm,
      createdAt: DateTime.parse(row.createdAt),
      updatedAt: DateTime.parse(row.updatedAt),
    );
  }

  /// Convert domain entity to database companion
  CardsCompanion _entityToCompanion(domain.AacCard entity) {
    return CardsCompanion(
      id: Value(entity.id),
      categoryId: Value(entity.categoryId),
      labelAz: Value(entity.labelAz),
      imageUri: Value(entity.imageUri),
      audioUri: Value(entity.audioUri),
      isHidden: Value(entity.isHidden),
      sortOrder: Value(entity.sortOrder),
      wordType: Value(entity.wordType.name),
      isCore: Value(entity.isCore),
      priorityLevel: Value(entity.priorityLevel.name),
      grammarRole: Value(entity.grammarRole.name),
      rootForm: Value(entity.rootForm),
      createdAt: Value(entity.createdAt.toIso8601String()),
      updatedAt: Value(entity.updatedAt.toIso8601String()),
    );
  }
}
