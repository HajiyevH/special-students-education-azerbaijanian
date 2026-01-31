import 'package:aac_app/data/database/app_database.dart';
import 'package:aac_app/data/database/daos/settings_dao.dart';
import 'package:aac_app/domain/entities/app_settings.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late SettingsDao dao;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    dao = database.settingsDao;
  });

  tearDown(() async {
    await database.close();
  });

  group('SettingsDao', () {
    test('get should return default settings when empty', () async {
      final settings = await dao.get();
      
      expect(settings.gridSize, equals(AppSettings.defaults.gridSize));
      expect(settings.animationsEnabled, equals(AppSettings.defaults.animationsEnabled));
      expect(settings.languageMode, equals(AppSettings.defaults.languageMode));
    });

    test('get should create settings row if none exists', () async {
      expect(await dao.hasSettings(), isFalse);
      
      await dao.get();
      
      expect(await dao.hasSettings(), isTrue);
    });

    test('updateSettings should modify settings', () async {
      // First get to ensure row exists
      await dao.get();
      
      final newSettings = AppSettings(
        gridSize: 20,
        animationsEnabled: false,
        languageMode: 'az',
        basePhrase1Text: 'Custom phrase 1',
        basePhrase1AudioUri: 'asset://custom1.m4a',
        basePhrase2Text: 'Custom phrase 2',
        basePhrase2AudioUri: 'asset://custom2.m4a',
      );
      
      await dao.updateSettings(newSettings);
      
      final retrieved = await dao.get();
      expect(retrieved.gridSize, equals(20));
      expect(retrieved.animationsEnabled, isFalse);
      expect(retrieved.basePhrase1Text, equals('Custom phrase 1'));
    });

    test('reset should restore default values', () async {
      // First modify settings
      await dao.get();
      await dao.updateSettings(const AppSettings(
        gridSize: 6,
        animationsEnabled: false,
      ));
      
      // Then reset
      await dao.reset();
      
      final settings = await dao.get();
      expect(settings.gridSize, equals(AppSettings.defaults.gridSize));
      expect(settings.animationsEnabled, equals(AppSettings.defaults.animationsEnabled));
    });

    test('watch should emit updates', () async {
      final stream = dao.watch();
      
      // Get first emission (defaults)
      final first = await stream.first;
      expect(first.gridSize, equals(12));
      
      // Update settings
      await dao.updateSettings(const AppSettings(gridSize: 6));
      
      // Watch for the update
      await expectLater(
        dao.watch().first,
        completion(predicate<AppSettings>((s) => s.gridSize == 6)),
      );
    });

    test('AppSettings.defaults should have correct values', () {
      expect(AppSettings.defaults.gridSize, equals(12));
      expect(AppSettings.defaults.animationsEnabled, isTrue);
      expect(AppSettings.defaults.languageMode, equals('az'));
      expect(AppSettings.defaults.basePhrase1Text, equals('İstəyirəm'));
      expect(AppSettings.defaults.basePhrase2Text, equals('Mənə kömək et'));
    });

    test('AppSettings copyWith should work correctly', () {
      const original = AppSettings(gridSize: 12);
      final copied = original.copyWith(gridSize: 20);
      
      expect(original.gridSize, equals(12));
      expect(copied.gridSize, equals(20));
      expect(copied.animationsEnabled, equals(original.animationsEnabled));
    });
  });
}
