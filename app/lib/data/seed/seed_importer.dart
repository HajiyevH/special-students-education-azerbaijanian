import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/card.dart' as domain;
import '../../domain/entities/category.dart' as domain;
import '../../domain/entities/grammar_variation.dart';
import '../../domain/entities/word_type.dart';
import '../../services/asset_validator.dart';
import '../database/app_database.dart';

/// Service to import seed data from JSON on first run
class SeedImporter {
  final AppDatabase _database;
  final AssetBundle _assetBundle;
  final AssetValidator _assetValidator;

  /// Default asset path for seed data
  static const String defaultSeedPath = 'assets/data/seed.json';

  SeedImporter({
    required AppDatabase database,
    AssetBundle? assetBundle,
    AssetValidator? assetValidator,
  })  : _database = database,
        _assetBundle = assetBundle ?? rootBundle,
        _assetValidator = assetValidator ?? AssetValidator(assetBundle: assetBundle);

  /// Check if seed data has already been imported
  Future<bool> needsSeeding() async {
    final hasCategories = await _database.categoryDao.hasAny();
    return !hasCategories;
  }

  /// Import seed data from the default asset path
  /// Returns true if data was imported, false if already seeded
  Future<bool> importIfNeeded({String? seedPath}) async {
    if (!await needsSeeding()) {
      return false;
    }

    await importFromAsset(seedPath ?? defaultSeedPath);
    return true;
  }

  /// Import seed data from a specific asset path
  Future<void> importFromAsset(String assetPath) async {
    final jsonString = await _assetBundle.loadString(assetPath);
    await importFromJson(jsonString);
  }

  /// Import seed data from a JSON string
  Future<void> importFromJson(String jsonString) async {
    final data = json.decode(jsonString) as Map<String, dynamic>;
    
    final categoriesJson = data['categories'] as List<dynamic>;
    final cardsJson = data['cards'] as List<dynamic>;
    final grammarVariationsJson =
        data['grammar_variations'] as List<dynamic>? ?? [];
    
    final now = DateTime.now();
    
    // Parse categories
    final categories = categoriesJson.map((c) {
      final map = c as Map<String, dynamic>;
      return domain.Category(
        id: map['id'] as String,
        nameAz: map['name_az'] as String,
        sortOrder: map['sort_order'] as int,
        isHidden: map['is_hidden'] as bool,
        createdAt: now,
        updatedAt: now,
      );
    }).toList();

    // Validate all assets and collect missing asset info
    final invalidAssets = await _assetValidator.validateCardAssets(
      cardsJson.cast<Map<String, dynamic>>(),
    );
    
    if (invalidAssets.isNotEmpty) {
      debugPrint(
        '[AssetValidator] Found ${invalidAssets.length} card(s) with missing assets:\n'
        '${invalidAssets.entries.map((e) => '  - ${e.key}: ${e.value.join(", ")}').join('\n')}'
      );
    }

    // Parse cards and filter out those with missing image assets
    final cards = cardsJson.map((c) {
      final map = c as Map<String, dynamic>;
      final cardId = map['id'] as String;
      final imageUri = map['image_uri'] as String?;
      final audioUri = map['audio_uri'] as String?;
      final wordTypeStr = map['word_type'] as String?;
      final isCore = map['is_core'] as bool? ?? false;
      final categoryId = map['category_id'] as String?;
      final priorityLevelStr = map['priority_level'] as String?;
      final grammarRoleStr = map['grammar_role'] as String?;
      final rootForm = map['root_form'] as String?;
      
      return domain.AacCard(
        id: cardId,
        categoryId: categoryId,
        labelAz: map['label_az'] as String,
        imageUri: imageUri?.isEmpty ?? true ? null : imageUri,
        audioUri: audioUri?.isEmpty ?? true ? null : audioUri,
        isHidden: map['is_hidden'] as bool,
        sortOrder: map['sort_order'] as int,
        wordType: WordTypeColors.fromString(wordTypeStr),
        isCore: isCore,
        priorityLevel: PriorityLevelParser.fromString(priorityLevelStr),
        grammarRole: GrammarRoleParser.fromString(grammarRoleStr),
        rootForm: rootForm,
        createdAt: now,
        updatedAt: now,
      );
    })
    .where((card) {
      // Filter out cards with missing image assets
      if (card.imageUri != null && invalidAssets.containsKey(card.id)) {
        final invalid = invalidAssets[card.id] ?? [];
        if (invalid.contains(card.imageUri)) {
          debugPrint(
            '[SeedImporter] Filtering out card "${card.id}" due to missing image asset'
          );
          return false;
        }
      }
      return true;
    })
    .toList();

    // Parse grammar variations
    final insertedCardIds = cards.map((c) => c.id).toSet();
    final grammarVariationCompanions = grammarVariationsJson
        .map((gv) {
          final map = gv as Map<String, dynamic>;
          return map;
        })
        .where((map) => insertedCardIds.contains(map['word_id'] as String))
        .map((map) {
          return GrammarVariationsCompanion(
            id: Value(map['id'] as String),
            wordId: Value(map['word_id'] as String),
            form: Value(map['form'] as String),
            label: Value(map['label'] as String),
            grammarType: Value(map['grammar_type'] as String),
            audioUri: Value(map['audio_uri'] as String?),
            sortOrder: Value(map['sort_order'] as int? ?? 0),
          );
        })
        .toList();

    // Insert into database (categories first due to foreign key)
    await _database.categoryDao.insertAll(categories);
    await _database.cardDao.insertAll(cards);

    // Insert grammar variations (after cards due to foreign key)
    if (grammarVariationCompanions.isNotEmpty) {
      await _database.grammarVariationDao
          .insertVariations(grammarVariationCompanions);
      debugPrint(
        '[SeedImporter] Imported ${grammarVariationCompanions.length} grammar variation(s)',
      );
    }
    
    if (invalidAssets.isNotEmpty) {
      final filteredCount = cardsJson.length - cards.length;
      debugPrint('[SeedImporter] Filtered out $filteredCount card(s) with missing assets');
    }
  }

  /// Get seed data statistics for debugging
  Future<SeedStats> getSeedStats() async {
    final categoryDao = _database.categoryDao;
    final cardDao = _database.cardDao;
    
    final categories = await categoryDao.getAll();
    final cards = await cardDao.getAll();
    
    return SeedStats(
      categoryCount: categories.length,
      cardCount: cards.length,
      isSeeded: categories.isNotEmpty,
    );
  }
}

/// Statistics about seed data
class SeedStats {
  final int categoryCount;
  final int cardCount;
  final bool isSeeded;

  const SeedStats({
    required this.categoryCount,
    required this.cardCount,
    required this.isSeeded,
  });

  @override
  String toString() =>
      'SeedStats(categories: $categoryCount, cards: $cardCount, seeded: $isSeeded)';
}
