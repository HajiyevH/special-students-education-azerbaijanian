import 'package:drift/drift.dart';

/// Categories table for storing AAC category data
class Categories extends Table {
  /// UUID primary key
  TextColumn get id => text()();

  /// Category name in Azerbaijani
  TextColumn get nameAz => text()();

  /// Sort order for display
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Whether this category is hidden from child mode
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();

  /// Creation timestamp (ISO 8601)
  TextColumn get createdAt => text()();

  /// Last update timestamp (ISO 8601)
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}
