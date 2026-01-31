import 'package:aac_app/data/database/app_database.dart';
import 'package:aac_app/data/repositories/card_repository_impl.dart';
import 'package:aac_app/domain/entities/card.dart' as domain;
import 'package:aac_app/domain/entities/category.dart' as domain;
import 'package:aac_app/domain/repositories/card_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matcher/matcher.dart' as matcher;

void main() {
  late AppDatabase database;
  late CardRepository repository;

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = CardRepositoryImpl(database.cardDao);
    
    // Insert a parent category for foreign key constraint
    final now = DateTime.now();
    await database.categoryDao.insertCategory(domain.Category(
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

  group('CardRepositoryImpl', () {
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

    test('implements CardRepository interface', () {
      expect(repository, isA<CardRepository>());
    });

    test('insert and getById work correctly', () async {
      final card = createTestCard();
      
      await repository.insert(card);
      final retrieved = await repository.getById(card.id);
      
      expect(retrieved, matcher.isNotNull);
      expect(retrieved!.id, equals(card.id));
      expect(retrieved.labelAz, equals(card.labelAz));
    });

    test('getAll returns all cards', () async {
      await repository.insert(createTestCard(id: 'c1'));
      await repository.insert(createTestCard(id: 'c2'));
      
      final all = await repository.getAll();
      
      expect(all.length, equals(2));
    });

    test('getByCategory returns cards for specific category', () async {
      await repository.insert(createTestCard(id: 'c1', categoryId: 'cat-1'));
      await repository.insert(createTestCard(id: 'c2', categoryId: 'cat-1'));
      
      final cards = await repository.getByCategory('cat-1');
      
      expect(cards.length, equals(2));
    });

    test('getByCategory with visibleOnly excludes hidden cards', () async {
      await repository.insert(createTestCard(id: 'visible', isHidden: false));
      await repository.insert(createTestCard(id: 'hidden', isHidden: true));
      
      final visibleOnly = await repository.getByCategory('cat-1', visibleOnly: true);
      final all = await repository.getByCategory('cat-1', visibleOnly: false);
      
      expect(visibleOnly.length, equals(1));
      expect(all.length, equals(2));
    });

    test('update modifies existing card', () async {
      final card = createTestCard(labelAz: 'Original');
      await repository.insert(card);
      
      final updated = card.copyWith(labelAz: 'Updated');
      await repository.update(updated);
      
      final retrieved = await repository.getById(card.id);
      expect(retrieved!.labelAz, equals('Updated'));
    });

    test('delete removes card', () async {
      final card = createTestCard();
      await repository.insert(card);
      
      await repository.delete(card.id);
      
      final retrieved = await repository.getById(card.id);
      expect(retrieved, matcher.isNull);
    });

    test('hasAny returns correct status', () async {
      expect(await repository.hasAny(), isFalse);
      
      await repository.insert(createTestCard());
      
      expect(await repository.hasAny(), isTrue);
    });

    test('insertAll inserts multiple cards', () async {
      final cards = <domain.AacCard>[
        createTestCard(id: 'batch-1'),
        createTestCard(id: 'batch-2'),
      ];
      
      await repository.insertAll(cards);
      
      final all = await repository.getAll();
      expect(all.length, equals(2));
    });

    test('updateSortOrder reorders cards', () async {
      await repository.insert(createTestCard(id: 'a', sortOrder: 0));
      await repository.insert(createTestCard(id: 'b', sortOrder: 1));
      
      await repository.updateSortOrder('cat-1', ['b', 'a']);
      
      final cards = await repository.getByCategory('cat-1', visibleOnly: false);
      expect(cards[0].id, equals('b'));
      expect(cards[1].id, equals('a'));
    });

    test('watchByCategory emits updates', () async {
      final stream = repository.watchByCategory('cat-1');
      
      await repository.insert(createTestCard(id: 'watch-test'));
      
      await expectLater(
        stream.first,
        completion(hasLength(1)),
      );
    });
  });
}
