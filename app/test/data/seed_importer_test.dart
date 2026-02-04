import 'package:aac_app/data/database/app_database.dart';
import 'package:aac_app/data/seed/seed_importer.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mock AssetBundle that returns predefined JSON
class MockAssetBundle extends CachingAssetBundle {
  final Map<String, String> _assets;
  final Set<String> _validAssetPaths;

  MockAssetBundle(this._assets, {Set<String>? validAssetPaths}) 
    : _validAssetPaths = validAssetPaths ?? {};

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (_assets.containsKey(key)) {
      return _assets[key]!;
    }
    throw Exception('Asset not found: $key');
  }

  @override
  Future<ByteData> load(String key) async {
    if (_validAssetPaths.contains(key)) {
      return ByteData(0);
    }
    throw Exception('Asset not found: $key');
  }
}

void main() {
  late AppDatabase database;
  late SeedImporter importer;

  const testSeedJson = '''
{
  "version": "1.0.0",
  "generated_at": "2026-01-31T00:00:00Z",
  "categories": [
    {
      "id": "cat-001",
      "name_az": "Test Category 1",
      "sort_order": 0,
      "is_hidden": false
    },
    {
      "id": "cat-002",
      "name_az": "Test Category 2",
      "sort_order": 1,
      "is_hidden": false
    }
  ],
  "cards": [
    {
      "id": "card-001",
      "category_id": "cat-001",
      "label_az": "Card 1",
      "image_uri": "asset://symbols/test.png",
      "audio_uri": "",
      "is_hidden": false,
      "sort_order": 0
    },
    {
      "id": "card-002",
      "category_id": "cat-001",
      "label_az": "Card 2",
      "image_uri": "asset://symbols/test2.png",
      "audio_uri": "asset://audio/test.m4a",
      "is_hidden": false,
      "sort_order": 1
    },
    {
      "id": "card-003",
      "category_id": "cat-002",
      "label_az": "Card 3",
      "image_uri": "",
      "audio_uri": "",
      "is_hidden": true,
      "sort_order": 0
    }
  ]
}
''';

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    
    final mockBundle = MockAssetBundle(
      {
        SeedImporter.defaultSeedPath: testSeedJson,
        'custom/path/seed.json': testSeedJson,
      },
      validAssetPaths: {
        'assets/symbols/test.png',
        'assets/symbols/test2.png',
        'assets/audio/test.m4a',
      },
    );
    
    importer = SeedImporter(
      database: database,
      assetBundle: mockBundle,
    );
  });

  tearDown(() async {
    await database.close();
  });

  group('SeedImporter', () {
    test('needsSeeding returns true when database is empty', () async {
      expect(await importer.needsSeeding(), isTrue);
    });

    test('needsSeeding returns false after seeding', () async {
      await importer.importFromJson(testSeedJson);
      expect(await importer.needsSeeding(), isFalse);
    });

    test('importFromJson correctly parses categories', () async {
      await importer.importFromJson(testSeedJson);
      
      final categories = await database.categoryDao.getAll();
      
      expect(categories.length, equals(2));
      expect(categories[0].id, equals('cat-001'));
      expect(categories[0].nameAz, equals('Test Category 1'));
      expect(categories[0].sortOrder, equals(0));
      expect(categories[0].isHidden, isFalse);
    });

    test('importFromJson correctly parses cards', () async {
      await importer.importFromJson(testSeedJson);
      
      final cards = await database.cardDao.getAll();
      
      expect(cards.length, equals(3));
      
      // Find cards by ID for reliable testing
      final card1 = cards.firstWhere((c) => c.id == 'card-001');
      final card2 = cards.firstWhere((c) => c.id == 'card-002');
      final card3 = cards.firstWhere((c) => c.id == 'card-003');
      
      // Check first card
      expect(card1.categoryId, equals('cat-001'));
      expect(card1.labelAz, equals('Card 1'));
      expect(card1.imageUri, equals('asset://symbols/test.png'));
      expect(card1.audioUri, isNull); // Empty string becomes null
      
      // Check second card with audio
      expect(card2.audioUri, equals('asset://audio/test.m4a'));
      
      // Check hidden card
      expect(card3.isHidden, isTrue);
    });

    test('importFromJson handles empty URIs as null', () async {
      await importer.importFromJson(testSeedJson);
      
      final card3 = await database.cardDao.getById('card-003');
      
      expect(card3?.imageUri, isNull);
      expect(card3?.audioUri, isNull);
    });

    test('importIfNeeded imports on first run and skips on second', () async {
      // First run should import
      final firstResult = await importer.importIfNeeded();
      expect(firstResult, isTrue);
      
      final stats1 = await importer.getSeedStats();
      expect(stats1.categoryCount, equals(2));
      expect(stats1.cardCount, equals(3));
      
      // Second run should skip
      final secondResult = await importer.importIfNeeded();
      expect(secondResult, isFalse);
      
      // Data should still be the same
      final stats2 = await importer.getSeedStats();
      expect(stats2.categoryCount, equals(2));
      expect(stats2.cardCount, equals(3));
    });

    test('importFromAsset loads from asset bundle', () async {
      await importer.importFromAsset(SeedImporter.defaultSeedPath);
      
      final categories = await database.categoryDao.getAll();
      expect(categories.length, equals(2));
    });

    test('importFromAsset can load from custom path', () async {
      await importer.importFromAsset('custom/path/seed.json');
      
      final categories = await database.categoryDao.getAll();
      expect(categories.length, equals(2));
    });

    test('getSeedStats returns correct statistics', () async {
      // Before seeding
      var stats = await importer.getSeedStats();
      expect(stats.isSeeded, isFalse);
      expect(stats.categoryCount, equals(0));
      expect(stats.cardCount, equals(0));
      
      // After seeding
      await importer.importFromJson(testSeedJson);
      stats = await importer.getSeedStats();
      
      expect(stats.isSeeded, isTrue);
      expect(stats.categoryCount, equals(2));
      expect(stats.cardCount, equals(3));
    });

    test('SeedStats toString provides useful debug output', () {
      const stats = SeedStats(
        categoryCount: 7,
        cardCount: 70,
        isSeeded: true,
      );
      
      expect(
        stats.toString(),
        equals('SeedStats(categories: 7, cards: 70, seeded: true)'),
      );
    });

    test('cards are correctly linked to categories', () async {
      await importer.importFromJson(testSeedJson);
      
      final cat1Cards = await database.cardDao.getByCategory('cat-001', visibleOnly: false);
      final cat2Cards = await database.cardDao.getByCategory('cat-002', visibleOnly: false);
      
      expect(cat1Cards.length, equals(2));
      expect(cat2Cards.length, equals(1));
    });
  });
}
