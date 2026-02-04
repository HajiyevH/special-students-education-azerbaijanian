import '../../domain/entities/category.dart' as domain;
import '../../domain/repositories/category_repository.dart';
import '../database/daos/category_dao.dart';

/// Concrete implementation of CategoryRepository using Drift DAO
class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryDao _dao;

  CategoryRepositoryImpl(this._dao);

  @override
  Future<List<domain.Category>> getAll() => _dao.getAll();

  @override
  Future<List<domain.Category>> getVisible() => _dao.getVisible();

  @override
  Future<domain.Category?> getById(String id) => _dao.getById(id);

  @override
  Future<void> insert(domain.Category category) => _dao.insertCategory(category);

  @override
  Future<void> update(domain.Category category) => _dao.updateCategory(category);

  @override
  Future<void> delete(String id) => _dao.deleteCategory(id);

  @override
  Future<void> updateSortOrder(List<String> orderedIds) =>
      _dao.updateSortOrder(orderedIds);

  @override
  Future<bool> hasAny() => _dao.hasAny();

  @override
  Stream<List<domain.Category>> watchVisible() => _dao.watchVisible();

  @override
  Stream<List<domain.Category>> watchAll() => _dao.watchAll();
}
