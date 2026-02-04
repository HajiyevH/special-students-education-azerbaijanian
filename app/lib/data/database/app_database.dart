import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'daos/card_dao.dart';
import 'daos/category_dao.dart';
import 'daos/settings_dao.dart';
import 'tables/cards_table.dart';
import 'tables/categories_table.dart';
import 'tables/settings_table.dart';

part 'app_database.g.dart';

/// Main application database
@DriftDatabase(
  tables: [Categories, Cards, AppSettingsTable],
  daos: [CategoryDao, CardDao, SettingsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor for testing with custom executor
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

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
