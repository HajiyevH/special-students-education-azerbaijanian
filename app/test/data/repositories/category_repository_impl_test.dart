import 'package:aac_app/data/database/app_database.dart';
import 'package:aac_app/data/repositories/category_repository_impl.dart';
import 'package:aac_app/domain/entities/category.dart' as domain;
import 'package:aac_app/domain/repositories/category_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matcher/matcher.dart' as matcher;

void main() {
  late AppDatabase database;
  late CategoryRepository repository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = CategoryRepositoryImpl(database.categoryDao);
  });

  tearDown(() async {
    await database.close();
  });

  group('CategoryRepositoryImpl', () {
    domain.Category createTestCategory({
      String id = 'test-1',
      String nameAz = 'Test Category',
      int sortOrder = 0,
      bool isHidden = false,
    }) {
      final now = DateTime.now();
      return domain.Category(
        id: id,
        nameAz: nameAz,
        sortOrder: sortOrder,
        isHidden: isHidden,
        createdAt: now,
        updatedAt: now,
      );
    }

    test('implements CategoryRepository interface', () {
      expect(repository, isA<CategoryRepository>());
    });

    test('insert and getById work correctly', () async {
      final category = createTestCategory();
      
      await repository.insert(category);
      final retrieved = await repository.getById(category.id);
      
      expect(retrieved, matcher.isNotNull);
      expect(retrieved!.id, equals(category.id));
      expect(retrieved.nameAz, equals(category.nameAz));
    });

    test('getAll returns all categories', () async {
      await repository.insert(createTestCategory(id: 'cat-1', sortOrder: 0));
      await repository.insert(createTestCategory(id: 'cat-2', sortOrder: 1));
      
      final all = await repository.getAll();
      
      expect(all.length, equals(2));
    });

    test('getVisible excludes hidden categories', () async {
      await repository.insert(createTestCategory(id: 'visible', isHidden: false));
      await repository.insert(createTestCategory(id: 'hidden', isHidden: true));
      
      final visible = await repository.getVisible();
      
      expect(visible.length, equals(1));
      expect(visible.first.id, equals('visible'));
    });

    test('update modifies existing category', () async {
      final category = createTestCategory(nameAz: 'Original');
      await repository.insert(category);
      
      final updated = category.copyWith(nameAz: 'Updated');
      await repository.update(updated);
      
      final retrieved = await repository.getById(category.id);
      expect(retrieved!.nameAz, equals('Updated'));
    });

    test('delete removes category', () async {
      final category = createTestCategory();
      await repository.insert(category);
      
      await repository.delete(category.id);
      
      final retrieved = await repository.getById(category.id);
      expect(retrieved, matcher.isNull);
    });

    test('hasAny returns correct status', () async {
      expect(await repository.hasAny(), isFalse);
      
      await repository.insert(createTestCategory());
      
      expect(await repository.hasAny(), isTrue);
    });

    test('updateSortOrder reorders categories', () async {
      await repository.insert(createTestCategory(id: 'a', sortOrder: 0));
      await repository.insert(createTestCategory(id: 'b', sortOrder: 1));
      
      await repository.updateSortOrder(['b', 'a']);
      
      final all = await repository.getAll();
      expect(all[0].id, equals('b'));
      expect(all[1].id, equals('a'));
    });

    test('watchVisible emits updates', () async {
      final stream = repository.watchVisible();
      
      await repository.insert(createTestCategory(id: 'watch-test'));
      
      await expectLater(
        stream.first,
        completion(hasLength(1)),
      );
    });
  });
}
