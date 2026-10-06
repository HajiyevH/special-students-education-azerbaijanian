import 'package:drift/drift.dart';

import '../../../domain/entities/category.dart' as domain;
import '../app_database.dart';
import '../tables/categories_table.dart';

part 'category_dao.g.dart';

/// Data Access Object for Categories table
@DriftAccessor(tables: [Categories])
class CategoryDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryDaoMixin {
  CategoryDao(super.db);

  /// Get all categories ordered by sortOrder
  Future<List<domain.Category>> getAll() async {
    final query = select(categories)
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    final rows = await query.get();
    return rows.map(_rowToEntity).toList();
  }

  /// Get only visible categories (not hidden)
  Future<List<domain.Category>> getVisible() async {
    final query = select(categories)
      ..where((t) => t.isHidden.equals(false))
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    final rows = await query.get();
    return rows.map(_rowToEntity).toList();
  }

  /// Get a single category by ID
  Future<domain.Category?> getById(String id) async {
    final query = select(categories)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _rowToEntity(row);
  }

  /// Insert a new category
  Future<void> insertCategory(domain.Category category) async {
    await into(categories).insert(_entityToCompanion(category));
  }

  /// Insert multiple categories at once
  Future<void> insertAll(List<domain.Category> categoryList) async {
    await batch((batch) {
      batch.insertAll(
        categories,
        categoryList.map(_entityToCompanion).toList(),
      );
    });
  }

  /// Update an existing category
  Future<void> updateCategory(domain.Category category) async {
    await (update(categories)..where((t) => t.id.equals(category.id))).write(
      _entityToCompanion(category),
    );
  }

  /// Delete a category by ID
  Future<void> deleteCategory(String id) async {
    await transaction(() async {
      await attachedDatabase.cardDao.deleteByCategory(id);
      await (delete(categories)..where((t) => t.id.equals(id))).go();
    });
  }

  /// Update sort order for multiple categories
  Future<void> updateSortOrder(List<String> orderedIds) async {
    await transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        await (update(categories)..where((t) => t.id.equals(orderedIds[i])))
            .write(CategoriesCompanion(sortOrder: Value(i)));
      }
    });
  }

  /// Check if any categories exist
  Future<bool> hasAny() async {
    final query = selectOnly(categories)..addColumns([categories.id]);
    query.limit(1);
    final result = await query.get();
    return result.isNotEmpty;
  }

  /// Watch visible categories for changes
  Stream<List<domain.Category>> watchVisible() {
    final query = select(categories)
      ..where((t) => t.isHidden.equals(false))
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    return query.watch().map((rows) => rows.map(_rowToEntity).toList());
  }

  /// Watch all categories for changes
  Stream<List<domain.Category>> watchAll() {
    final query = select(categories)
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
    return query.watch().map((rows) => rows.map(_rowToEntity).toList());
  }

  /// Convert database row to domain entity
  domain.Category _rowToEntity(Category row) {
    return domain.Category(
      id: row.id,
      nameAz: row.nameAz,
      sortOrder: row.sortOrder,
      isHidden: row.isHidden,
      createdAt: DateTime.parse(row.createdAt),
      updatedAt: DateTime.parse(row.updatedAt),
    );
  }

  /// Convert domain entity to database companion
  CategoriesCompanion _entityToCompanion(domain.Category entity) {
    return CategoriesCompanion(
      id: Value(entity.id),
      nameAz: Value(entity.nameAz),
      sortOrder: Value(entity.sortOrder),
      isHidden: Value(entity.isHidden),
      createdAt: Value(entity.createdAt.toIso8601String()),
      updatedAt: Value(entity.updatedAt.toIso8601String()),
    );
  }
}
