import 'package:aac_app/data/database/app_database.dart';
import 'package:aac_app/data/database/daos/card_dao.dart';
import 'package:aac_app/data/database/daos/category_dao.dart';
import 'package:aac_app/data/database/daos/grammar_variation_dao.dart';
import 'package:aac_app/domain/entities/card.dart' as domain;
import 'package:aac_app/domain/entities/category.dart' as domain;
import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matcher/matcher.dart' as matcher;

void main() {
  late AppDatabase database;
  late GrammarVariationDao grammarVariationDao;
  late CardDao cardDao;
  late CategoryDao categoryDao;

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    grammarVariationDao = database.grammarVariationDao;
    cardDao = database.cardDao;
    categoryDao = database.categoryDao;

    // Insert parent category and card for FK constraints
    final now = DateTime.now();
    await categoryDao.insertCategory(domain.Category(
      id: 'cat-1',
      nameAz: 'Test Category',
      sortOrder: 0,
      isHidden: false,
      createdAt: now,
      updatedAt: now,
    ));
    await cardDao.insertCard(domain.AacCard(
      id: 'card-1',
      categoryId: 'cat-1',
      labelAz: 'Getmək',
      sortOrder: 0,
      isHidden: false,
      createdAt: now,
      updatedAt: now,
    ));
    await cardDao.insertCard(domain.AacCard(
      id: 'card-2',
      categoryId: 'cat-1',
      labelAz: 'Alma',
      sortOrder: 1,
      isHidden: false,
      createdAt: now,
      updatedAt: now,
    ));
  });

  tearDown(() async {
    await database.close();
  });

  GrammarVariationsCompanion createVariation({
    String id = 'var-1',
    String wordId = 'card-1',
    String form = 'getdi',
    String label = 'Keçmiş zaman',
    String grammarType = 'tense',
    String? audioUri,
    int sortOrder = 0,
  }) {
    return GrammarVariationsCompanion(
      id: Value(id),
      wordId: Value(wordId),
      form: Value(form),
      label: Value(label),
      grammarType: Value(grammarType),
      audioUri: Value(audioUri),
      sortOrder: Value(sortOrder),
    );
  }

  group('GrammarVariationDao', () {
    test('insertVariation and getVariationsForWord should work correctly',
        () async {
      await grammarVariationDao.insertVariation(createVariation());

      final variations =
          await grammarVariationDao.getVariationsForWord('card-1');

      expect(variations.length, equals(1));
      expect(variations.first.id, equals('var-1'));
      expect(variations.first.wordId, equals('card-1'));
      expect(variations.first.form, equals('getdi'));
      expect(variations.first.label, equals('Keçmiş zaman'));
      expect(variations.first.type, equals(GrammarType.tense));
      expect(variations.first.sortOrder, equals(0));
    });

    test('getVariationsForWord returns only variations for the specified word',
        () async {
      await grammarVariationDao
          .insertVariation(createVariation(id: 'v1', wordId: 'card-1'));
      await grammarVariationDao.insertVariation(
          createVariation(id: 'v2', wordId: 'card-2', form: 'almalar'));

      final card1Variations =
          await grammarVariationDao.getVariationsForWord('card-1');
      final card2Variations =
          await grammarVariationDao.getVariationsForWord('card-2');

      expect(card1Variations.length, equals(1));
      expect(card1Variations.first.id, equals('v1'));
      expect(card2Variations.length, equals(1));
      expect(card2Variations.first.id, equals('v2'));
    });

    test('getVariationsForWord returns results ordered by sortOrder', () async {
      await grammarVariationDao.insertVariation(
          createVariation(id: 'v3', form: 'gedəcək', sortOrder: 2));
      await grammarVariationDao.insertVariation(
          createVariation(id: 'v1', form: 'gedir', sortOrder: 0));
      await grammarVariationDao.insertVariation(
          createVariation(id: 'v2', form: 'getdi', sortOrder: 1));

      final variations =
          await grammarVariationDao.getVariationsForWord('card-1');

      expect(variations.length, equals(3));
      expect(variations[0].form, equals('gedir'));
      expect(variations[1].form, equals('getdi'));
      expect(variations[2].form, equals('gedəcək'));
    });

    test('getVariationsByType filters by grammar type', () async {
      await grammarVariationDao.insertVariation(createVariation(
          id: 'v1', form: 'getdi', grammarType: 'tense', sortOrder: 0));
      await grammarVariationDao.insertVariation(createVariation(
          id: 'v2', form: 'getmir', grammarType: 'negative', sortOrder: 0));
      await grammarVariationDao.insertVariation(createVariation(
          id: 'v3', form: 'gedəcək', grammarType: 'tense', sortOrder: 1));

      final tenseVariations =
          await grammarVariationDao.getVariationsByType('card-1', 'tense');
      final negativeVariations =
          await grammarVariationDao.getVariationsByType('card-1', 'negative');

      expect(tenseVariations.length, equals(2));
      expect(negativeVariations.length, equals(1));
      expect(negativeVariations.first.form, equals('getmir'));
    });

    test('deleteVariationsForWord removes all variations for a word', () async {
      await grammarVariationDao
          .insertVariation(createVariation(id: 'v1', wordId: 'card-1'));
      await grammarVariationDao
          .insertVariation(createVariation(id: 'v2', wordId: 'card-1'));
      await grammarVariationDao.insertVariation(
          createVariation(id: 'v3', wordId: 'card-2', form: 'almalar'));

      await grammarVariationDao.deleteVariationsForWord('card-1');

      final card1Variations =
          await grammarVariationDao.getVariationsForWord('card-1');
      final card2Variations =
          await grammarVariationDao.getVariationsForWord('card-2');

      expect(card1Variations, isEmpty);
      expect(card2Variations.length, equals(1));
    });

    test('deleteVariation removes a specific variation', () async {
      await grammarVariationDao
          .insertVariation(createVariation(id: 'v1', form: 'getdi'));
      await grammarVariationDao
          .insertVariation(createVariation(id: 'v2', form: 'gedəcək'));

      await grammarVariationDao.deleteVariation('v1');

      final variations =
          await grammarVariationDao.getVariationsForWord('card-1');

      expect(variations.length, equals(1));
      expect(variations.first.id, equals('v2'));
    });

    test('insertVariations inserts multiple variations at once', () async {
      final variations = [
        createVariation(id: 'v1', form: 'gedir', sortOrder: 0),
        createVariation(id: 'v2', form: 'getdi', sortOrder: 1),
        createVariation(id: 'v3', form: 'gedəcək', sortOrder: 2),
      ];

      await grammarVariationDao.insertVariations(variations);

      final result =
          await grammarVariationDao.getVariationsForWord('card-1');

      expect(result.length, equals(3));
      expect(result[0].form, equals('gedir'));
      expect(result[1].form, equals('getdi'));
      expect(result[2].form, equals('gedəcək'));
    });

    test('variation with audioUri stores and retrieves correctly', () async {
      await grammarVariationDao.insertVariation(createVariation(
        audioUri: 'asset://audio/getdi.m4a',
      ));

      final variations =
          await grammarVariationDao.getVariationsForWord('card-1');

      expect(variations.first.audioUri, equals('asset://audio/getdi.m4a'));
    });

    test('variation with null audioUri stores and retrieves correctly',
        () async {
      await grammarVariationDao.insertVariation(createVariation());

      final variations =
          await grammarVariationDao.getVariationsForWord('card-1');

      expect(variations.first.audioUri, matcher.isNull);
    });

    test('getVariationsForWord returns empty list for word with no variations',
        () async {
      final variations =
          await grammarVariationDao.getVariationsForWord('card-1');

      expect(variations, isEmpty);
    });
  });
}
