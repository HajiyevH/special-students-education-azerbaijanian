import 'package:drift/drift.dart';

/// App settings table (single row)
class AppSettingsTable extends Table {
  /// Auto-increment ID (always 1)
  IntColumn get id => integer().autoIncrement()();

  /// Grid size for card display (2-6 columns)
  IntColumn get gridSize => integer().withDefault(const Constant(3))();

  /// Whether animations are enabled
  BoolColumn get animationsEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Whether to show labels on cards
  BoolColumn get showLabels =>
      boolean().withDefault(const Constant(true))();

  /// Language mode (always 'az' for MVP)
  TextColumn get languageMode =>
      text().withDefault(const Constant('az'))();

  /// Base phrase 1 text (İstəyirəm = I want)
  TextColumn get basePhrase1Text =>
      text().withDefault(const Constant('İstəyirəm'))();

  /// Base phrase 1 audio URI
  TextColumn get basePhrase1AudioUri =>
      text().withDefault(const Constant('asset://audio/isteyirem.wav'))();

  /// Base phrase 2 text (Ver = Give)
  TextColumn get basePhrase2Text =>
      text().withDefault(const Constant('Ver'))();

  /// Base phrase 2 audio URI
  TextColumn get basePhrase2AudioUri =>
      text().withDefault(const Constant('asset://audio/ver.wav'))();

  @override
  String get tableName => 'app_settings';
}
