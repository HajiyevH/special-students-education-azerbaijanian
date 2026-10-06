import 'package:drift/drift.dart';
import 'connection_native.dart'
    if (dart.library.js_interop) 'connection_preview.dart';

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
  AppDatabase() : super(openConnection());

  /// Constructor for testing with custom executor
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 5;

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
        if (from < 5) {
          // Older upgrades added metadata without rebuilding categoryId's
          // NOT NULL constraint. Preserve rows and allow category-free core words.
          await m.alterTable(TableMigration(cards));
        }
      },
    );
  }
}
