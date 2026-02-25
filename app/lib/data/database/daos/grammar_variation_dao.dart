import 'package:drift/drift.dart';

import '../../../domain/entities/grammar_variation.dart' as domain;
import '../app_database.dart';
import '../tables/grammar_variations_table.dart';

part 'grammar_variation_dao.g.dart';

/// Data Access Object for GrammarVariations table
@DriftAccessor(tables: [GrammarVariations])
class GrammarVariationDao extends DatabaseAccessor<AppDatabase>
    with _$GrammarVariationDaoMixin {
  GrammarVariationDao(super.db);

  /// Get all variations for a word
  Future<List<domain.GrammarVariation>> getVariationsForWord(
      String wordId) async {
    final query = select(grammarVariations)
      ..where((t) => t.wordId.equals(wordId))
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    final rows = await query.get();
    return rows.map(_rowToEntity).toList();
  }

  /// Get variations by grammar type
  Future<List<domain.GrammarVariation>> getVariationsByType(
      String wordId, String grammarType) async {
    final query = select(grammarVariations)
      ..where(
          (t) => t.wordId.equals(wordId) & t.grammarType.equals(grammarType))
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    final rows = await query.get();
    return rows.map(_rowToEntity).toList();
  }

  /// Insert a variation
  Future<void> insertVariation(GrammarVariationsCompanion variation) async {
    await into(grammarVariations).insert(variation);
  }

  /// Insert multiple variations
  Future<void> insertVariations(
      List<GrammarVariationsCompanion> variations) async {
    await batch((batch) {
      batch.insertAll(grammarVariations, variations);
    });
  }

  /// Delete all variations for a word
  Future<void> deleteVariationsForWord(String wordId) async {
    await (delete(grammarVariations)..where((t) => t.wordId.equals(wordId)))
        .go();
  }

  /// Delete a specific variation
  Future<void> deleteVariation(String id) async {
    await (delete(grammarVariations)..where((t) => t.id.equals(id))).go();
  }

  /// Convert database row to domain entity
  domain.GrammarVariation _rowToEntity(GrammarVariation row) {
    return domain.GrammarVariation(
      id: row.id,
      wordId: row.wordId,
      form: row.form,
      label: row.label,
      type: domain.GrammarType.values.firstWhere(
        (e) => e.name == row.grammarType,
        orElse: () => domain.GrammarType.tense,
      ),
      audioUri: row.audioUri,
      sortOrder: row.sortOrder,
    );
  }
}
