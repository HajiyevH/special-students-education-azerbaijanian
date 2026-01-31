import 'package:aac_app/data/database/app_database.dart';
import 'package:aac_app/data/repositories/settings_repository_impl.dart';
import 'package:aac_app/domain/entities/app_settings.dart';
import 'package:aac_app/domain/repositories/settings_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late SettingsRepository repository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = SettingsRepositoryImpl(database.settingsDao);
  });

  tearDown(() async {
    await database.close();
  });

  group('SettingsRepositoryImpl', () {
    test('implements SettingsRepository interface', () {
      expect(repository, isA<SettingsRepository>());
    });

    test('get returns default settings when empty', () async {
      final settings = await repository.get();
      
      expect(settings.gridSize, equals(AppSettings.defaults.gridSize));
      expect(settings.animationsEnabled, equals(AppSettings.defaults.animationsEnabled));
    });

    test('update modifies settings', () async {
      // First get to ensure row exists
      await repository.get();
      
      const newSettings = AppSettings(
        gridSize: 20,
        animationsEnabled: false,
      );
      
      await repository.update(newSettings);
      
      final retrieved = await repository.get();
      expect(retrieved.gridSize, equals(20));
      expect(retrieved.animationsEnabled, isFalse);
    });

    test('reset restores default values', () async {
      // Modify settings first
      await repository.get();
      await repository.update(const AppSettings(gridSize: 6));
      
      // Reset
      await repository.reset();
      
      final settings = await repository.get();
      expect(settings.gridSize, equals(AppSettings.defaults.gridSize));
    });

    test('watch emits updates', () async {
      final stream = repository.watch();
      
      // First emission is defaults
      final first = await stream.first;
      expect(first.gridSize, equals(12));
      
      // Update and check
      await repository.update(const AppSettings(gridSize: 6));
      
      await expectLater(
        repository.watch().first,
        completion(predicate<AppSettings>((s) => s.gridSize == 6)),
      );
    });

    test('base phrases are preserved through update', () async {
      const custom = AppSettings(
        gridSize: 12,
        basePhrase1Text: 'Custom 1',
        basePhrase1AudioUri: 'asset://custom1.m4a',
        basePhrase2Text: 'Custom 2',
        basePhrase2AudioUri: 'asset://custom2.m4a',
      );
      
      await repository.update(custom);
      
      final retrieved = await repository.get();
      expect(retrieved.basePhrase1Text, equals('Custom 1'));
      expect(retrieved.basePhrase2Text, equals('Custom 2'));
    });
  });
}
