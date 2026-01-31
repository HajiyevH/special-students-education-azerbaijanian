import 'package:drift/drift.dart';

/// App settings table (single row)
class AppSettingsTable extends Table {
  /// Auto-increment ID (always 1)
  IntColumn get id => integer().autoIncrement()();

  /// Grid size for card display (6, 12, or 20)
  IntColumn get gridSize => integer().withDefault(const Constant(12))();

  /// Whether animations are enabled
  BoolColumn get animationsEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Language mode (always 'az' for MVP)
  TextColumn get languageMode =>
      text().withDefault(const Constant('az'))();

  /// Base phrase 1 text
  TextColumn get basePhrase1Text =>
      text().withDefault(const Constant('İstəyirəm'))();

  /// Base phrase 1 audio URI
  TextColumn get basePhrase1AudioUri =>
      text().withDefault(const Constant('asset://audio/isteyirem.m4a'))();

  /// Base phrase 2 text
  TextColumn get basePhrase2Text =>
      text().withDefault(const Constant('Mənə kömək et'))();

  /// Base phrase 2 audio URI
  TextColumn get basePhrase2AudioUri =>
      text().withDefault(const Constant('asset://audio/mene_komek_et.m4a'))();

  @override
  String get tableName => 'app_settings';
}
