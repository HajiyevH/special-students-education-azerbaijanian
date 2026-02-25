import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'daos/card_dao.dart';
import 'daos/category_dao.dart';
import 'daos/grammar_variation_dao.dart';
import 'daos/settings_dao.dart';
import 'tables/cards_table.dart';
import 'tables/categories_table.dart';
import 'tables/grammar_variations_table.dart';
import 'tables/settings_table.dart';

part 'app_database.g.dart';

/// Main application database
@DriftDatabase(
  tables: [Categories, Cards, AppSettingsTable, GrammarVariations],
  daos: [CategoryDao, CardDao, SettingsDao, GrammarVariationDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor for testing with custom executor
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          // Add showLabels column to app_settings table with default value true
          await m.addColumn(appSettingsTable, appSettingsTable.showLabels);
        }
        if (from < 3) {
          // Add wordType and isCore columns to cards table (preserving existing data)
          await m.addColumn(cards, cards.wordType);
          await m.addColumn(cards, cards.isCore);
          // Make categoryId nullable for core words
          // Note: SQLite doesn't support ALTER COLUMN, so we keep existing data as-is
          // New core words can have null categoryId
        }
        if (from < 4) {
          // Add Crescendo vocabulary model columns to cards table
          await m.addColumn(cards, cards.priorityLevel);
          await m.addColumn(cards, cards.grammarRole);
          await m.addColumn(cards, cards.rootForm);
          // Create grammar variations table
          await m.createTable(grammarVariations);
        }
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'aac_app.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
