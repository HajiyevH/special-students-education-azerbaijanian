import 'package:aac_app/data/database/app_database.dart';
import 'package:aac_app/data/database/daos/category_dao.dart';
import 'package:aac_app/domain/entities/category.dart' as domain;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matcher/matcher.dart' as matcher;

void main() {
  late AppDatabase database;
  late CategoryDao dao;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    dao = database.categoryDao;
  });

  tearDown(() async {
    await database.close();
  });

  group('CategoryDao', () {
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

    test('insertCategory and getById should work correctly', () async {
      final category = createTestCategory();
      
      await dao.insertCategory(category);
      final retrieved = await dao.getById(category.id);
      
      expect(retrieved, matcher.isNotNull);
      expect(retrieved!.id, equals(category.id));
      expect(retrieved.nameAz, equals(category.nameAz));
    });

    test('getAll should return all categories ordered by sortOrder', () async {
      await dao.insertCategory(createTestCategory(id: 'cat-3', sortOrder: 2));
      await dao.insertCategory(createTestCategory(id: 'cat-1', sortOrder: 0));
      await dao.insertCategory(createTestCategory(id: 'cat-2', sortOrder: 1));
      
      final all = await dao.getAll();
      
      expect(all.length, equals(3));
      expect(all[0].id, equals('cat-1'));
      expect(all[1].id, equals('cat-2'));
      expect(all[2].id, equals('cat-3'));
    });

    test('getVisible should exclude hidden categories', () async {
      await dao.insertCategory(createTestCategory(id: 'visible-1', isHidden: false));
      await dao.insertCategory(createTestCategory(id: 'hidden-1', isHidden: true));
      await dao.insertCategory(createTestCategory(id: 'visible-2', isHidden: false));
      
      final visible = await dao.getVisible();
      
      expect(visible.length, equals(2));
      expect(visible.every((c) => !c.isHidden), isTrue);
    });

    test('updateCategory should modify existing category', () async {
      final category = createTestCategory(nameAz: 'Original');
      await dao.insertCategory(category);
      
      final updated = category.copyWith(nameAz: 'Updated', updatedAt: DateTime.now());
      await dao.updateCategory(updated);
      
      final retrieved = await dao.getById(category.id);
      expect(retrieved!.nameAz, equals('Updated'));
    });

    test('deleteCategory should remove category', () async {
      final category = createTestCategory();
      await dao.insertCategory(category);
      
      await dao.deleteCategory(category.id);
      
      final retrieved = await dao.getById(category.id);
      expect(retrieved, matcher.isNull);
    });

    test('hasAny should return false when empty, true when data exists', () async {
      expect(await dao.hasAny(), isFalse);
      
      await dao.insertCategory(createTestCategory());
      
      expect(await dao.hasAny(), isTrue);
    });

    test('insertAll should insert multiple categories', () async {
      final categories = <domain.Category>[
        createTestCategory(id: 'batch-1', sortOrder: 0),
        createTestCategory(id: 'batch-2', sortOrder: 1),
        createTestCategory(id: 'batch-3', sortOrder: 2),
      ];
      
      await dao.insertAll(categories);
      
      final all = await dao.getAll();
      expect(all.length, equals(3));
    });

    test('updateSortOrder should reorder categories', () async {
      await dao.insertCategory(createTestCategory(id: 'cat-a', sortOrder: 0));
      await dao.insertCategory(createTestCategory(id: 'cat-b', sortOrder: 1));
      await dao.insertCategory(createTestCategory(id: 'cat-c', sortOrder: 2));
      
      // Reverse the order
      await dao.updateSortOrder(['cat-c', 'cat-b', 'cat-a']);
      
      final all = await dao.getAll();
      expect(all[0].id, equals('cat-c'));
      expect(all[1].id, equals('cat-b'));
      expect(all[2].id, equals('cat-a'));
    });

    test('watchVisible should emit updates', () async {
      final stream = dao.watchVisible();
      
      await dao.insertCategory(createTestCategory(id: 'watch-1'));
      
      await expectLater(
        stream.first,
        completion(hasLength(1)),
      );
    });
  });
}
