import 'package:drift/drift.dart';

import 'categories_table.dart';

/// Cards table for storing AAC card data
class Cards extends Table {
  /// UUID primary key
  TextColumn get id => text()();

  /// Reference to parent category (nullable for core words)
  TextColumn get categoryId => text().nullable().references(Categories, #id)();

  /// Card label in Azerbaijani
  TextColumn get labelAz => text()();

  /// Image URI (asset:// or file://)
  TextColumn get imageUri => text().nullable()();

  /// Audio URI (asset:// or file://)
  TextColumn get audioUri => text().nullable()();

  /// Whether this card is hidden from child mode
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();

  /// Sort order within category
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Word type for Fitzgerald Key color coding (noun, verb, adjective, etc.)
  TextColumn get wordType => text().withDefault(const Constant('noun'))();

  /// Whether this is a core word (always visible, independent of categories)
  BoolColumn get isCore => boolean().withDefault(const Constant(false))();

  /// Priority level for Crescendo vocabulary model (level1, level2, storage)
  TextColumn get priorityLevel =>
      text().withDefault(const Constant('level1'))();

  /// Grammar role in Azerbaijani SOV sentence structure
  TextColumn get grammarRole =>
      text().withDefault(const Constant('directObject'))();

  /// Root form of the word (for grammar variation lookup)
  TextColumn get rootForm => text().nullable()();

  /// Creation timestamp (ISO 8601)
  TextColumn get createdAt => text()();

  /// Last update timestamp (ISO 8601)
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}
