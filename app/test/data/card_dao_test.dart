import 'package:aac_app/data/database/app_database.dart';
import 'package:aac_app/data/database/daos/card_dao.dart';
import 'package:aac_app/data/database/daos/category_dao.dart';
import 'package:aac_app/domain/entities/card.dart' as domain;
import 'package:aac_app/domain/entities/category.dart' as domain;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matcher/matcher.dart' as matcher;

void main() {
  late AppDatabase database;
  late CardDao cardDao;
  late CategoryDao categoryDao;

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    cardDao = database.cardDao;
    categoryDao = database.categoryDao;
    
    // Insert a parent category for foreign key constraint
    final now = DateTime.now();
    await categoryDao.insertCategory(domain.Category(
      id: 'cat-1',
      nameAz: 'Test Category',
      sortOrder: 0,
      isHidden: false,
      createdAt: now,
      updatedAt: now,
    ));
  });

  tearDown(() async {
    await database.close();
  });

  group('CardDao', () {
    domain.AacCard createTestCard({
      String id = 'card-1',
      String categoryId = 'cat-1',
      String labelAz = 'Test Card',
      String? imageUri,
      String? audioUri,
      int sortOrder = 0,
      bool isHidden = false,
    }) {
      final now = DateTime.now();
      return domain.AacCard(
        id: id,
        categoryId: categoryId,
        labelAz: labelAz,
        imageUri: imageUri,
        audioUri: audioUri,
        sortOrder: sortOrder,
        isHidden: isHidden,
        createdAt: now,
        updatedAt: now,
      );
    }

    test('insertCard and getById should work correctly', () async {
      final card = createTestCard();
      
      await cardDao.insertCard(card);
      final retrieved = await cardDao.getById(card.id);
      
      expect(retrieved, matcher.isNotNull);
      expect(retrieved!.id, equals(card.id));
      expect(retrieved.labelAz, equals(card.labelAz));
    });

    test('getByCategory should return cards for specific category', () async {
      await cardDao.insertCard(createTestCard(id: 'c1', categoryId: 'cat-1'));
      await cardDao.insertCard(createTestCard(id: 'c2', categoryId: 'cat-1'));
      
      final cards = await cardDao.getByCategory('cat-1');
      
      expect(cards.length, equals(2));
      expect(cards.every((c) => c.categoryId == 'cat-1'), isTrue);
    });

    test('getByCategory with visibleOnly should exclude hidden cards', () async {
      await cardDao.insertCard(createTestCard(id: 'visible', isHidden: false));
      await cardDao.insertCard(createTestCard(id: 'hidden', isHidden: true));
      
      final visibleOnly = await cardDao.getByCategory('cat-1', visibleOnly: true);
      final all = await cardDao.getByCategory('cat-1', visibleOnly: false);
      
      expect(visibleOnly.length, equals(1));
      expect(all.length, equals(2));
    });

    test('getAll should return all cards ordered by sortOrder', () async {
      await cardDao.insertCard(createTestCard(id: 'c3', sortOrder: 2));
      await cardDao.insertCard(createTestCard(id: 'c1', sortOrder: 0));
      await cardDao.insertCard(createTestCard(id: 'c2', sortOrder: 1));
      
      final all = await cardDao.getAll();
      
      expect(all.length, equals(3));
      expect(all[0].id, equals('c1'));
      expect(all[1].id, equals('c2'));
      expect(all[2].id, equals('c3'));
    });

    test('updateCard should modify existing card', () async {
      final card = createTestCard(labelAz: 'Original');
      await cardDao.insertCard(card);
      
      final updated = card.copyWith(labelAz: 'Updated', updatedAt: DateTime.now());
      await cardDao.updateCard(updated);
      
      final retrieved = await cardDao.getById(card.id);
      expect(retrieved!.labelAz, equals('Updated'));
    });

    test('deleteCard should remove card', () async {
      final card = createTestCard();
      await cardDao.insertCard(card);
      
      await cardDao.deleteCard(card.id);
      
      final retrieved = await cardDao.getById(card.id);
      expect(retrieved, matcher.isNull);
    });

    test('hasAny should return false when empty, true when data exists', () async {
      expect(await cardDao.hasAny(), isFalse);
      
      await cardDao.insertCard(createTestCard());
      
      expect(await cardDao.hasAny(), isTrue);
    });

    test('insertAll should insert multiple cards', () async {
      final cards = <domain.AacCard>[
        createTestCard(id: 'batch-1', sortOrder: 0),
        createTestCard(id: 'batch-2', sortOrder: 1),
        createTestCard(id: 'batch-3', sortOrder: 2),
      ];
      
      await cardDao.insertAll(cards);
      
      final all = await cardDao.getAll();
      expect(all.length, equals(3));
    });

    test('countByCategory should return correct count', () async {
      await cardDao.insertCard(createTestCard(id: 'c1'));
      await cardDao.insertCard(createTestCard(id: 'c2'));
      await cardDao.insertCard(createTestCard(id: 'c3'));
      
      final count = await cardDao.countByCategory('cat-1');
      expect(count, equals(3));
    });

    test('deleteByCategory should remove all cards in category', () async {
      await cardDao.insertCard(createTestCard(id: 'c1'));
      await cardDao.insertCard(createTestCard(id: 'c2'));
      
      await cardDao.deleteByCategory('cat-1');
      
      final remaining = await cardDao.getByCategory('cat-1');
      expect(remaining, isEmpty);
    });

    test('updateSortOrder should reorder cards', () async {
      await cardDao.insertCard(createTestCard(id: 'a', sortOrder: 0));
      await cardDao.insertCard(createTestCard(id: 'b', sortOrder: 1));
      await cardDao.insertCard(createTestCard(id: 'c', sortOrder: 2));
      
      // Reverse the order
      await cardDao.updateSortOrder('cat-1', ['c', 'b', 'a']);
      
      final all = await cardDao.getByCategory('cat-1', visibleOnly: false);
      expect(all[0].id, equals('c'));
      expect(all[1].id, equals('b'));
      expect(all[2].id, equals('a'));
    });

    test('card should correctly report hasAudio and hasImage', () {
      final cardWithMedia = createTestCard(
        imageUri: 'asset://symbols/test.png',
        audioUri: 'asset://audio/test.m4a',
      );
      final cardWithoutMedia = createTestCard();
      
      expect(cardWithMedia.hasAudio, isTrue);
      expect(cardWithMedia.hasImage, isTrue);
      expect(cardWithoutMedia.hasAudio, isFalse);
      expect(cardWithoutMedia.hasImage, isFalse);
    });

    test('watchByCategory should emit updates', () async {
      final stream = cardDao.watchByCategory('cat-1');
      
      await cardDao.insertCard(createTestCard(id: 'watch-1'));
      
      await expectLater(
        stream.first,
        completion(hasLength(1)),
      );
    });
  });
}
