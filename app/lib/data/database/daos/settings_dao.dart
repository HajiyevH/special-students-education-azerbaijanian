import 'package:drift/drift.dart';

import '../../../domain/entities/app_settings.dart';
import '../app_database.dart';
import '../tables/settings_table.dart';

part 'settings_dao.g.dart';

/// Data Access Object for App Settings table
@DriftAccessor(tables: [AppSettingsTable])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  /// Get current app settings (creates defaults if none exist)
  Future<AppSettings> get() async {
    final query = select(appSettingsTable);
    final row = await query.getSingleOrNull();

    if (row == null) {
      // Insert defaults and return them
      await _insertDefaults();
      return AppSettings.defaults;
    }

    return _rowToEntity(row);
  }

  /// Update app settings
  Future<void> updateSettings(AppSettings settings) async {
    // Ensure a row exists first
    final existing = await select(appSettingsTable).getSingleOrNull();
    if (existing == null) {
      await _insertDefaults();
    }

    await (update(
      appSettingsTable,
    )..where((t) => t.id.equals(1))).write(_entityToCompanion(settings));
  }

  /// Reset to default settings
  Future<void> reset() async {
    await (update(appSettingsTable)..where((t) => t.id.equals(1))).write(
      _entityToCompanion(AppSettings.defaults),
    );
  }

  /// Watch settings for changes
  Stream<AppSettings> watch() {
    final query = select(appSettingsTable);
    return query.watchSingleOrNull().asyncMap((row) async {
      if (row == null) {
        await _insertDefaults();
        return AppSettings.defaults;
      }
      return _rowToEntity(row);
    });
  }

  /// Check if settings exist
  Future<bool> hasSettings() async {
    final row = await select(appSettingsTable).getSingleOrNull();
    return row != null;
  }

  /// Insert default settings
  Future<void> _insertDefaults() async {
    await into(appSettingsTable).insert(AppSettingsTableCompanion.insert());
  }

  /// Convert database row to domain entity
  AppSettings _rowToEntity(AppSettingsTableData row) {
    // Fix legacy .m4a extensions to .wav (migration fix)
    var phrase1Audio = row.basePhrase1AudioUri;
    var phrase2Audio = row.basePhrase2AudioUri;
    if (phrase1Audio == 'asset://audio/isteyirem.m4a') {
      phrase1Audio = 'asset://audio/isteyirem.wav';
    }
    if (phrase2Audio == 'asset://audio/mene_komek_et.m4a') {
      phrase2Audio = 'asset://audio/mene_komek_et.wav';
    }

    return AppSettings(
      gridSize: row.gridSize,
      animationsEnabled: row.animationsEnabled,
      showLabels: row.showLabels,
      languageMode: row.languageMode,
      basePhrase1Text: row.basePhrase1Text,
      basePhrase1AudioUri: phrase1Audio,
      basePhrase2Text: row.basePhrase2Text,
      basePhrase2AudioUri: phrase2Audio,
    );
  }

  /// Convert domain entity to database companion
  AppSettingsTableCompanion _entityToCompanion(AppSettings entity) {
    return AppSettingsTableCompanion(
      gridSize: Value(entity.gridSize),
      animationsEnabled: Value(entity.animationsEnabled),
      showLabels: Value(entity.showLabels),
      languageMode: Value(entity.languageMode),
      basePhrase1Text: Value(entity.basePhrase1Text),
      basePhrase1AudioUri: Value(entity.basePhrase1AudioUri),
      basePhrase2Text: Value(entity.basePhrase2Text),
      basePhrase2AudioUri: Value(entity.basePhrase2AudioUri),
    );
  }
}
