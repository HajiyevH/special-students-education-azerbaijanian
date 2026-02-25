import 'package:drift/drift.dart';

import 'cards_table.dart';

/// Grammar variations table for storing Azerbaijani word forms
class GrammarVariations extends Table {
  /// UUID primary key
  TextColumn get id => text()();

  /// Reference to parent card
  TextColumn get wordId => text().references(Cards, #id)();

  /// The variation form, e.g., "getdi"
  TextColumn get form => text()();

  /// Display label, e.g., "Keçmiş zaman"
  TextColumn get label => text()();

  /// Grammar type: tense, case_, plural, possessive, person, negative, imperative
  TextColumn get grammarType => text()();

  /// Audio URI (asset:// or file://)
  TextColumn get audioUri => text().nullable()();

  /// Sort order within variations for a word
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
