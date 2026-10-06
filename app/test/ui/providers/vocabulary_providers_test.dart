import 'package:aac_app/data/database/app_database.dart';
import 'package:aac_app/domain/entities/card.dart';
import 'package:aac_app/domain/entities/category.dart' as domain;
import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:aac_app/ui/providers/app_providers.dart';
import 'package:aac_app/ui/providers/vocabulary_providers.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late ProviderContainer container;

  final now = DateTime.now();

  AacCard createCard({
    required String id,
    String? categoryId = 'cat-1',
    required String labelAz,
    bool isCore = false,
    PriorityLevel priorityLevel = PriorityLevel.level1,
    GrammarRole grammarRole = GrammarRole.directObject,
    bool isHidden = false,
    int sortOrder = 0,
    String? audioUri,
  }) {
    return AacCard(
      id: id,
      categoryId: categoryId,
      labelAz: labelAz,
      isHidden: isHidden,
      sortOrder: sortOrder,
      isCore: isCore,
      priorityLevel: priorityLevel,
      grammarRole: grammarRole,
      audioUri: audioUri,
      createdAt: now,
      updatedAt: now,
    );
  }

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(database)],
    );

    // Insert a parent category
    await database.categoryDao.insertCategory(
      domain.Category(
        id: 'cat-1',
        nameAz: 'Yemək',
        sortOrder: 0,
        isHidden: false,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await database.categoryDao.insertCategory(
      domain.Category(
        id: 'cat-2',
        nameAz: 'İçki',
        sortOrder: 1,
        isHidden: false,
        createdAt: now,
        updatedAt: now,
      ),
    );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  group('coreWordsL1Provider', () {
    test('returns only L1 core words', () async {
      await database.cardDao.insertAll([
        createCard(
          id: 'c1',
          labelAz: 'Mən',
          isCore: true,
          priorityLevel: PriorityLevel.level1,
        ),
        createCard(
          id: 'c2',
          labelAz: 'Sən',
          isCore: true,
          priorityLevel: PriorityLevel.level2,
        ),
        createCard(
          id: 'c3',
          labelAz: 'alma',
          isCore: false,
          priorityLevel: PriorityLevel.level1,
        ),
      ]);

      final result = await container.read(coreWordsL1Provider.future);

      expect(result.length, 1);
      expect(result.first.labelAz, 'Mən');
      expect(result.first.isCore, isTrue);
      expect(result.first.priorityLevel, PriorityLevel.level1);
    });

    test('excludes hidden core words', () async {
      await database.cardDao.insertAll([
        createCard(
          id: 'c1',
          labelAz: 'Mən',
          isCore: true,
          priorityLevel: PriorityLevel.level1,
        ),
        createCard(
          id: 'c2',
          labelAz: 'O',
          isCore: true,
          priorityLevel: PriorityLevel.level1,
          isHidden: true,
        ),
      ]);

      final result = await container.read(coreWordsL1Provider.future);

      expect(result.length, 1);
      expect(result.first.labelAz, 'Mən');
    });

    test('returns empty list when no core L1 words exist', () async {
      await database.cardDao.insertAll([
        createCard(
          id: 'c1',
          labelAz: 'alma',
          isCore: false,
          priorityLevel: PriorityLevel.level1,
        ),
      ]);

      final result = await container.read(coreWordsL1Provider.future);

      expect(result, isEmpty);
    });
  });

  group('categoryWordsL1Provider', () {
    test('returns only L1 words for the given category', () async {
      await database.cardDao.insertAll([
        createCard(
          id: 'c1',
          categoryId: 'cat-1',
          labelAz: 'alma',
          priorityLevel: PriorityLevel.level1,
        ),
        createCard(
          id: 'c2',
          categoryId: 'cat-1',
          labelAz: 'çörək',
          priorityLevel: PriorityLevel.level2,
        ),
        createCard(
          id: 'c3',
          categoryId: 'cat-2',
          labelAz: 'su',
          priorityLevel: PriorityLevel.level1,
        ),
      ]);

      final result = await container.read(
        categoryWordsL1Provider('cat-1').future,
      );

      expect(result.length, 1);
      expect(result.first.labelAz, 'alma');
      expect(result.first.priorityLevel, PriorityLevel.level1);
    });

    test('excludes hidden cards', () async {
      await database.cardDao.insertAll([
        createCard(
          id: 'c1',
          categoryId: 'cat-1',
          labelAz: 'alma',
          priorityLevel: PriorityLevel.level1,
        ),
        createCard(
          id: 'c2',
          categoryId: 'cat-1',
          labelAz: 'çörək',
          priorityLevel: PriorityLevel.level1,
          isHidden: true,
        ),
      ]);

      final result = await container.read(
        categoryWordsL1Provider('cat-1').future,
      );

      expect(result.length, 1);
      expect(result.first.labelAz, 'alma');
    });
  });

  group('categoryWordsL2Provider', () {
    test('returns only L2 words for the given category', () async {
      await database.cardDao.insertAll([
        createCard(
          id: 'c1',
          categoryId: 'cat-1',
          labelAz: 'alma',
          priorityLevel: PriorityLevel.level1,
        ),
        createCard(
          id: 'c2',
          categoryId: 'cat-1',
          labelAz: 'çörək',
          priorityLevel: PriorityLevel.level2,
        ),
        createCard(
          id: 'c3',
          categoryId: 'cat-1',
          labelAz: 'tort',
          priorityLevel: PriorityLevel.level2,
        ),
      ]);

      final result = await container.read(
        categoryWordsL2Provider('cat-1').future,
      );

      expect(result.length, 2);
      expect(result.map((c) => c.labelAz).toList(), ['çörək', 'tort']);
      expect(
        result.every((c) => c.priorityLevel == PriorityLevel.level2),
        isTrue,
      );
    });

    test('returns empty list when no L2 words exist', () async {
      await database.cardDao.insertAll([
        createCard(
          id: 'c1',
          categoryId: 'cat-1',
          labelAz: 'alma',
          priorityLevel: PriorityLevel.level1,
        ),
      ]);

      final result = await container.read(
        categoryWordsL2Provider('cat-1').future,
      );

      expect(result, isEmpty);
    });
  });

  group('wordVariationsProvider', () {
    test('returns variations for a word', () async {
      await database.cardDao.insertCard(
        createCard(id: 'word-1', labelAz: 'getmək'),
      );

      await database.grammarVariationDao.insertVariations([
        GrammarVariationsCompanion.insert(
          id: 'v1',
          wordId: 'word-1',
          form: 'gedir',
          label: 'Present',
          grammarType: 'tense',
          sortOrder: const Value(0),
        ),
        GrammarVariationsCompanion.insert(
          id: 'v2',
          wordId: 'word-1',
          form: 'getdi',
          label: 'Past',
          grammarType: 'tense',
          sortOrder: const Value(1),
        ),
      ]);

      final result = await container.read(
        wordVariationsProvider('word-1').future,
      );

      expect(result.length, greaterThanOrEqualTo(2));
      expect(result[0].form, 'gedir');
      expect(result[1].form, 'getdi');
    });

    test('returns empty list for word with no variations', () async {
      final result = await container.read(
        wordVariationsProvider('nonexistent').future,
      );

      expect(result, isEmpty);
    });
  });

  group('wordSearchProvider', () {
    test('returns matching words by label', () async {
      await database.cardDao.insertAll([
        createCard(id: 'c1', labelAz: 'alma', sortOrder: 0),
        createCard(id: 'c2', labelAz: 'su', sortOrder: 1),
        createCard(id: 'c3', labelAz: 'çörək', sortOrder: 2),
      ]);

      final result = await container.read(wordSearchProvider('alma').future);

      expect(result.length, 1);
      expect(result.first.labelAz, 'alma');
    });

    test('search is case-insensitive', () async {
      await database.cardDao.insertAll([
        createCard(id: 'c1', labelAz: 'Alma', sortOrder: 0),
      ]);

      final result = await container.read(wordSearchProvider('alma').future);

      expect(result.length, 1);
      expect(result.first.labelAz, 'Alma');
    });

    test('returns empty list for empty query', () async {
      await database.cardDao.insertAll([
        createCard(id: 'c1', labelAz: 'alma', sortOrder: 0),
      ]);

      final result = await container.read(wordSearchProvider('').future);

      expect(result, isEmpty);
    });

    test('returns empty list for no matches', () async {
      await database.cardDao.insertAll([
        createCard(id: 'c1', labelAz: 'alma', sortOrder: 0),
      ]);

      final result = await container.read(wordSearchProvider('xyz').future);

      expect(result, isEmpty);
    });
  });
}
