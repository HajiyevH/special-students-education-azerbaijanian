import '../entities/category.dart';

/// Repository interface for Category operations
abstract class CategoryRepository {
  /// Get all categories ordered by sort_order
  Future<List<Category>> getAll();

  /// Get only visible categories (not hidden)
  Future<List<Category>> getVisible();

  /// Get a single category by ID
  Future<Category?> getById(String id);

  /// Insert a new category
  Future<void> insert(Category category);

  /// Update an existing category
  Future<void> update(Category category);

  /// Delete a category by ID
  Future<void> delete(String id);

  /// Update sort order for multiple categories
  Future<void> updateSortOrder(List<String> orderedIds);

  /// Check if any categories exist
  Future<bool> hasAny();

  /// Watch all visible categories for changes
  Stream<List<Category>> watchVisible();

  /// Watch all categories (including hidden) for changes
  Stream<List<Category>> watchAll();
}
