import 'package:drift/drift.dart';

import 'categories_table.dart';

/// Cards table for storing AAC card data
class Cards extends Table {
  /// UUID primary key
  TextColumn get id => text()();

  /// Reference to parent category
  TextColumn get categoryId => text().references(Categories, #id)();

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

  /// Creation timestamp (ISO 8601)
  TextColumn get createdAt => text()();

  /// Last update timestamp (ISO 8601)
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}
