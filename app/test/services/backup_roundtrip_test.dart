import 'dart:io';
import 'package:aac_app/data/database/app_database.dart';
import 'package:aac_app/data/repositories/card_repository_impl.dart';
import 'package:aac_app/data/repositories/category_repository_impl.dart';
import 'package:aac_app/data/repositories/settings_repository_impl.dart';
import 'package:aac_app/domain/entities/app_settings.dart';
import 'package:aac_app/domain/entities/card.dart';
import 'package:aac_app/domain/entities/category.dart' as domain;
import 'package:aac_app/domain/entities/grammar_variation.dart';
import 'package:aac_app/domain/entities/word_type.dart';
import 'package:aac_app/services/backup_service_impl.dart';
import 'package:aac_app/services/file_service_impl.dart';
import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import '../test_utils/fake_path_provider.dart';

class FailingFileService extends FileServiceImpl {
  bool failAudioDirectory = false;
  @override
  Future<String> getAudioDirectory() async {
    if (failAudioDirectory)
      throw const FileSystemException('Simulated disk failure');
    return super.getAudioDirectory();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late AppDatabase db;
  late FailingFileService files;
  late BackupServiceImpl service;
  late PathProviderPlatform previousPaths;
  late AacCard original;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('sesim_backup_');
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = FakePathProviderPlatform()
      ..setDocumentsPath('${root.path}/documents')
      ..setTempPath(root.path);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    files = FailingFileService();
    service = BackupServiceImpl(
      database: db,
      categoryRepository: CategoryRepositoryImpl(db.categoryDao),
      cardRepository: CardRepositoryImpl(db.cardDao),
      settingsRepository: SettingsRepositoryImpl(db.settingsDao),
      fileService: files,
    );
    final now = DateTime(2026, 1, 1);
    await db.categoryDao.insertCategory(
      domain.Category(
        id: 'food',
        nameAz: 'Yemək',
        sortOrder: 0,
        isHidden: false,
        createdAt: now,
        updatedAt: now,
      ),
    );
    original = AacCard(
      id: 'want',
      labelAz: 'İstəyirəm',
      categoryId: null,
      imageUri: 'file://images/want.png',
      audioUri: 'file://audio/want.m4a',
      isHidden: true,
      sortOrder: 3,
      wordType: WordType.verb,
      isCore: true,
      priorityLevel: PriorityLevel.level2,
      grammarRole: GrammarRole.verb,
      rootForm: 'istəmək',
      createdAt: now,
      updatedAt: now,
    );
    await db.cardDao.insertCard(original);
    await File(
      '${await files.getImagesDirectory()}/want.png',
    ).writeAsBytes([1, 2, 3]);
    await File(
      '${await files.getAudioDirectory()}/want.m4a',
    ).writeAsBytes([4, 5, 6]);
    await db.grammarVariationDao.insertVariation(
      GrammarVariationsCompanion.insert(
        id: 'past',
        wordId: 'want',
        form: 'istədim',
        label: 'Keçmiş zaman',
        grammarType: 'tense',
        audioUri: const Value('file://audio/want.m4a'),
      ),
    );
    await db.settingsDao.updateSettings(
      const AppSettings(
        gridSize: 4,
        showLabels: false,
        animationsEnabled: false,
        basePhrase1Text: 'Ver',
        basePhrase1AudioUri: 'file://audio/want.m4a',
      ),
    );
  });
  tearDown(() async {
    await db.close();
    PathProviderPlatform.instance = previousPaths;
    await root.delete(recursive: true);
  });

  test(
    'roundtrip preserves core metadata, variations, settings and media',
    () async {
      final zip = await service.exportBackup();
      expect(await service.validateBackup(zip), isNull);
      await db.cardDao.updateCard(
        original.copyWith(
          labelAz: 'Changed',
          grammarRole: GrammarRole.directObject,
        ),
      );
      await db.settingsDao.updateSettings(AppSettings.defaults);
      await File(
        '${await files.getImagesDirectory()}/old.png',
      ).writeAsBytes([9]);
      await service.importBackup(zip);
      expect(await db.cardDao.getById('want'), original);
      final restored = await db.cardDao.getById('want');
      expect(restored!.updatedAt, original.updatedAt);
      expect(
        (await db.grammarVariationDao.getVariationsForWord('want')).single.form,
        'istədim',
      );
      final settings = await db.settingsDao.get();
      expect(settings.gridSize, 4);
      expect(settings.showLabels, false);
      expect(settings.animationsEnabled, false);
      expect(settings.basePhrase1Text, 'Ver');
      expect(
        await File(
          '${await files.getImagesDirectory()}/want.png',
        ).readAsBytes(),
        [1, 2, 3],
      );
      expect(
        await File('${await files.getImagesDirectory()}/old.png').exists(),
        false,
      );
    },
  );

  test(
    'media failure rolls back database and already-swapped images',
    () async {
      final zip = await service.exportBackup();
      await db.cardDao.updateCard(original.copyWith(labelAz: 'Keep me'));
      final imagePath = '${await files.getImagesDirectory()}/want.png';
      await File(imagePath).writeAsBytes([8]);
      files.failAudioDirectory = true;
      await expectLater(
        service.importBackup(zip),
        throwsA(isA<FileSystemException>()),
      );
      files.failAudioDirectory = false;
      expect((await db.cardDao.getById('want'))!.labelAz, 'Keep me');
      expect(await File(imagePath).readAsBytes(), [8]);
      expect(
        (await db.grammarVariationDao.getVariationsForWord('want')).length,
        1,
      );
    },
  );

  test('unsafe ZIP is rejected before changing existing state', () async {
    final zip = await service.exportBackup();
    final archive = ZipDecoder().decodeBytes(await File(zip).readAsBytes());
    archive.addFile(ArchiveFile('../escape.txt', 1, [1]));
    await File(zip).writeAsBytes(ZipEncoder().encode(archive));
    expect(await service.validateBackup(zip), isNotNull);
    await expectLater(service.importBackup(zip), throwsFormatException);
    expect(await db.cardDao.getById('want'), original);
    expect(await File('${root.path}/escape.txt').exists(), false);
  });
}
