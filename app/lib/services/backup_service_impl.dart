import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../data/database/app_database.dart';
import '../domain/entities/card.dart';
import '../domain/entities/app_settings.dart';
import '../domain/entities/grammar_variation.dart';
import '../domain/entities/word_type.dart';
import '../domain/entities/category.dart' as domain;
import '../domain/repositories/card_repository.dart';
import '../domain/repositories/category_repository.dart';
import '../domain/repositories/settings_repository.dart';
import 'backup_service.dart';
import 'file_service_impl.dart';

/// Implementation of BackupService for export/import functionality
class BackupServiceImpl implements BackupService {
  final AppDatabase _database;
  final CategoryRepository _categoryRepository;
  final CardRepository _cardRepository;
  final SettingsRepository _settingsRepository;
  final FileServiceImpl _fileService;

  BackupServiceImpl({
    required AppDatabase database,
    required CategoryRepository categoryRepository,
    required CardRepository cardRepository,
    required SettingsRepository settingsRepository,
    required FileServiceImpl fileService,
  }) : _database = database,
       _categoryRepository = categoryRepository,
       _cardRepository = cardRepository,
       _settingsRepository = settingsRepository,
       _fileService = fileService;

  @override
  Future<String> exportBackup() async {
    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final backupDir = Directory(path.join(tempDir.path, 'backup_$timestamp'));
    await backupDir.create(recursive: true);

    try {
      // 1. Export categories
      final categories = await _categoryRepository.getAll();
      final categoriesJson = categories.map((c) => _categoryToJson(c)).toList();

      // 2. Export cards
      final cards = await _cardRepository.getAll();
      final cardsJson = cards.map((c) => _cardToJson(c)).toList();

      // 3. Export settings
      final settings = await _settingsRepository.get();
      final settingsJson = {
        'grid_size': settings.gridSize,
        'animations_enabled': settings.animationsEnabled,
        'show_labels': settings.showLabels,
        'language_mode': settings.languageMode,
        'base_phrase_1_text': settings.basePhrase1Text,
        'base_phrase_1_audio_uri': settings.basePhrase1AudioUri,
        'base_phrase_2_text': settings.basePhrase2Text,
        'base_phrase_2_audio_uri': settings.basePhrase2AudioUri,
      };

      // 4. Create manifest
      final manifest = {
        'version': '2.0.0',
        'exported_at': DateTime.now().toUtc().toIso8601String(),
        'categories_count': categories.length,
        'cards_count': cards.length,
      };

      // 5. Write JSON files
      await File(
        path.join(backupDir.path, 'manifest.json'),
      ).writeAsString(jsonEncode(manifest));
      await File(
        path.join(backupDir.path, 'categories.json'),
      ).writeAsString(jsonEncode(categoriesJson));
      await File(
        path.join(backupDir.path, 'cards.json'),
      ).writeAsString(jsonEncode(cardsJson));
      await File(
        path.join(backupDir.path, 'settings.json'),
      ).writeAsString(jsonEncode(settingsJson));
      final variations = await _database
          .select(_database.grammarVariations)
          .get();
      await File(
        path.join(backupDir.path, 'grammar_variations.json'),
      ).writeAsString(
        jsonEncode(
          variations
              .map(
                (v) => {
                  'id': v.id,
                  'word_id': v.wordId,
                  'form': v.form,
                  'label': v.label,
                  'grammar_type': v.grammarType,
                  'audio_uri': v.audioUri,
                  'sort_order': v.sortOrder,
                },
              )
              .toList(),
        ),
      );

      // 6. Copy user media files (file:// URIs only, not bundled assets)
      final mediaDir = Directory(path.join(backupDir.path, 'media'));
      await mediaDir.create();

      final imagesDir = Directory(path.join(mediaDir.path, 'images'));
      final audioDir = Directory(path.join(mediaDir.path, 'audio'));
      await imagesDir.create();
      await audioDir.create();

      // Copy user images
      final userImagesDir = Directory(await _fileService.getImagesDirectory());
      if (await userImagesDir.exists()) {
        await for (final file in userImagesDir.list()) {
          if (file is File) {
            await file.copy(
              path.join(imagesDir.path, path.basename(file.path)),
            );
          }
        }
      }

      // Copy user audio
      final userAudioDir = Directory(await _fileService.getAudioDirectory());
      if (await userAudioDir.exists()) {
        await for (final file in userAudioDir.list()) {
          if (file is File) {
            await file.copy(path.join(audioDir.path, path.basename(file.path)));
          }
        }
      }

      // 7. Create zip archive
      final archive = Archive();
      await _addDirectoryToArchive(archive, backupDir, backupDir.path);

      final zipPath = path.join(tempDir.path, 'aac_backup_$timestamp.zip');
      final zipData = ZipEncoder().encode(archive);
      await File(zipPath).writeAsBytes(zipData);

      // 8. Cleanup temp directory
      await backupDir.delete(recursive: true);

      return zipPath;
    } catch (e) {
      // Cleanup on error
      if (await backupDir.exists()) {
        await backupDir.delete(recursive: true);
      }
      rethrow;
    }
  }

  @override
  Future<String?> validateBackup(String zipPath) async {
    try {
      await _readBackup(zipPath);
      return null; // Valid
    } catch (e) {
      return 'Error validating backup: $e';
    }
  }

  @override
  Future<void> importBackup(String zipPath) async {
    // Fully parse and validate before changing either database or media.
    final backup = await _readBackup(zipPath);
    final appDir = await _fileService.getAppDirectory();
    final extractDir = Directory(
      path.join(appDir, '.restore_${DateTime.now().microsecondsSinceEpoch}'),
    );
    await extractDir.create(recursive: true);
    final swaps =
        <({Directory target, Directory previous, bool hadPrevious})>[];
    var committed = false;
    var rolledBack = false;
    try {
      for (final name in ['images', 'audio']) {
        await Directory(
          path.join(extractDir.path, 'media', name),
        ).create(recursive: true);
      }
      for (final file in backup.archive.files.where(
        (f) => f.isFile && f.name.startsWith('media/'),
      )) {
        final output = File(path.join(extractDir.path, file.name));
        await output.parent.create(recursive: true);
        await output.writeAsBytes(file.content as List<int>);
      }
      await _database.transaction(() async {
        await _database.delete(_database.grammarVariations).go();
        await _database.delete(_database.cards).go();
        await _database.delete(_database.categories).go();
        for (final category in backup.categories) {
          await _categoryRepository.insert(category);
        }
        await _cardRepository.insertAll(backup.cards);
        await _database.grammarVariationDao.insertVariations(backup.variations);
        await _settingsRepository.update(backup.settings);
        for (final name in ['images', 'audio']) {
          final target = Directory(
            name == 'images'
                ? await _fileService.getImagesDirectory()
                : await _fileService.getAudioDirectory(),
          );
          final previous = Directory(
            path.join(extractDir.path, 'previous_$name'),
          );
          final hadPrevious = await target.exists();
          if (hadPrevious) await target.rename(previous.path);
          swaps.add((
            target: target,
            previous: previous,
            hadPrevious: hadPrevious,
          ));
          await Directory(
            path.join(extractDir.path, 'media', name),
          ).rename(target.path);
        }
      });
      committed = true;
    } catch (e) {
      // The SQL transaction rolls back; restore any media already swapped.
      for (final swap in swaps.reversed) {
        if (await swap.target.exists())
          await swap.target.delete(recursive: true);
        if (swap.hadPrevious) await swap.previous.rename(swap.target.path);
      }
      rolledBack = true;
      rethrow;
    } finally {
      // Cleanup failures after commit must not report a failed restore.
      if ((committed || rolledBack || swaps.isEmpty) &&
          await extractDir.exists()) {
        try {
          await extractDir.delete(recursive: true);
        } catch (_) {
          if (!committed) rethrow;
        }
      }
    }
  }

  // Helper methods

  Future<_BackupData> _readBackup(String zipPath) async {
    final archive = ZipDecoder().decodeBytes(await File(zipPath).readAsBytes());
    final names = <String>{};
    const jsonFiles = {
      'manifest.json',
      'categories.json',
      'cards.json',
      'settings.json',
      'grammar_variations.json',
    };
    for (final file in archive.files) {
      final parts = file.name.split('/');
      if (path.posix.isAbsolute(file.name) ||
          file.name.contains('\\') ||
          parts.contains('..') ||
          parts.contains('.') ||
          !names.add(file.name)) {
        throw const FormatException('Unsafe or duplicate backup path');
      }
      if (file.isFile &&
          !jsonFiles.contains(file.name) &&
          !(parts.length >= 3 &&
              parts.first == 'media' &&
              ['images', 'audio'].contains(parts[1]) &&
              !parts.contains(''))) {
        throw const FormatException('Unknown backup file');
      }
      if (file.isFile &&
          (file.isSymbolicLink || file.mode & 0xF000 == 0xA000)) {
        throw const FormatException('Links are not allowed in backups');
      }
    }
    dynamic readJson(String name) {
      final file = archive.files
          .where((f) => f.name == name && f.isFile)
          .firstOrNull;
      if (file == null) throw FormatException('Missing required file: $name');
      return jsonDecode(utf8.decode(file.content as List<int>));
    }

    final manifest = readJson('manifest.json') as Map<String, dynamic>;
    final version = manifest['version'];
    if (!['1.0.0', '2.0.0', 1, 2].contains(version)) {
      throw const FormatException('Unsupported backup version');
    }
    String requiredText(Map<String, dynamic> data, String key) {
      final value = data[key] as String;
      if (value.trim().isEmpty) throw FormatException('Empty $key');
      return value;
    }

    String enumName(
      Map<String, dynamic> data,
      String key,
      List<String> valid,
      String fallback,
    ) {
      final value = data[key] as String? ?? fallback;
      if (!valid.contains(value)) throw FormatException('Invalid $key');
      return value;
    }

    final now = DateTime.now();
    DateTime date(Map<String, dynamic> data, String key) =>
        data[key] == null ? now : DateTime.parse(data[key] as String);
    final categoryIds = <String>{};
    final categories = (readJson('categories.json') as List).map((value) {
      final data = value as Map<String, dynamic>;
      final id = requiredText(data, 'id');
      if (!categoryIds.add(id))
        throw const FormatException('Duplicate category');
      return domain.Category(
        id: id,
        nameAz: requiredText(data, 'name_az'),
        sortOrder: data['sort_order'] as int? ?? 0,
        isHidden: data['is_hidden'] as bool? ?? false,
        createdAt: date(data, 'created_at'),
        updatedAt: date(data, 'updated_at'),
      );
    }).toList();
    final cardIds = <String>{};
    void validateMedia(String? uri) {
      if (uri == null || uri.isEmpty || uri.startsWith('asset://')) return;
      if (!uri.startsWith('file://'))
        throw const FormatException('Invalid media URI');
      final relative = uri.substring(7);
      final parts = relative.split('/');
      if (parts.length < 2 ||
          !['images', 'audio'].contains(parts.first) ||
          parts.contains('..') ||
          parts.contains('.') ||
          parts.contains('') ||
          relative.contains('\\') ||
          !names.contains('media/$relative')) {
        throw const FormatException('Missing or unsafe media reference');
      }
    }

    final cards = (readJson('cards.json') as List).map((value) {
      final data = value as Map<String, dynamic>;
      final id = requiredText(data, 'id');
      if (!cardIds.add(id)) throw const FormatException('Duplicate card');
      final categoryId = data['category_id'] as String?;
      if (categoryId != null && !categoryIds.contains(categoryId)) {
        throw const FormatException('Card category does not exist');
      }
      final image = data['image_uri'] as String?;
      final audio = data['audio_uri'] as String?;
      validateMedia(image);
      validateMedia(audio);
      return AacCard(
        id: id,
        categoryId: categoryId,
        labelAz: requiredText(data, 'label_az'),
        imageUri: image,
        audioUri: audio,
        sortOrder: data['sort_order'] as int? ?? 0,
        isHidden: data['is_hidden'] as bool? ?? false,
        wordType: WordType.values.byName(
          enumName(
            data,
            'word_type',
            WordType.values.map((e) => e.name).toList(),
            'noun',
          ),
        ),
        isCore: data['is_core'] as bool? ?? false,
        priorityLevel: PriorityLevel.values.byName(
          enumName(
            data,
            'priority_level',
            PriorityLevel.values.map((e) => e.name).toList(),
            'level1',
          ),
        ),
        grammarRole: GrammarRole.values.byName(
          enumName(
            data,
            'grammar_role',
            GrammarRole.values.map((e) => e.name).toList(),
            'directObject',
          ),
        ),
        rootForm: data['root_form'] as String?,
        createdAt: date(data, 'created_at'),
        updatedAt: date(data, 'updated_at'),
      );
    }).toList();
    final variationIds = <String>{};
    final variationJson = names.contains('grammar_variations.json')
        ? readJson('grammar_variations.json') as List
        : (version == '2.0.0' || version == 2)
        ? throw const FormatException('Missing grammar variations')
        : <dynamic>[];
    final variations = variationJson.map((value) {
      final data = value as Map<String, dynamic>;
      final id = requiredText(data, 'id');
      final wordId = requiredText(data, 'word_id');
      if (!variationIds.add(id) || !cardIds.contains(wordId)) {
        throw const FormatException('Invalid grammar variation reference');
      }
      final audio = data['audio_uri'] as String?;
      validateMedia(audio);
      return GrammarVariationsCompanion.insert(
        id: id,
        wordId: wordId,
        form: requiredText(data, 'form'),
        label: requiredText(data, 'label'),
        grammarType: enumName(
          data,
          'grammar_type',
          GrammarType.values.map((e) => e.name).toList(),
          'tense',
        ),
        audioUri: Value(audio),
        sortOrder: Value(data['sort_order'] as int? ?? 0),
      );
    }).toList();
    final data = readJson('settings.json') as Map<String, dynamic>;
    final gridSize = data['grid_size'] as int? ?? 3;
    // Legacy exports stored card counts up to 20 instead of column counts.
    if (gridSize < 2 || gridSize > 20)
      throw const FormatException('Invalid grid size');
    final settings = AppSettings(
      gridSize: gridSize.clamp(2, 6),
      animationsEnabled: data['animations_enabled'] as bool? ?? true,
      showLabels: data['show_labels'] as bool? ?? true,
      languageMode: data['language_mode'] as String? ?? 'az',
      basePhrase1Text:
          data['base_phrase_1_text'] as String? ??
          AppSettings.defaults.basePhrase1Text,
      basePhrase1AudioUri:
          data['base_phrase_1_audio_uri'] as String? ??
          AppSettings.defaults.basePhrase1AudioUri,
      basePhrase2Text:
          data['base_phrase_2_text'] as String? ??
          AppSettings.defaults.basePhrase2Text,
      basePhrase2AudioUri:
          data['base_phrase_2_audio_uri'] as String? ??
          AppSettings.defaults.basePhrase2AudioUri,
    );
    validateMedia(settings.basePhrase1AudioUri);
    validateMedia(settings.basePhrase2AudioUri);
    return _BackupData(archive, categories, cards, variations, settings);
  }

  Map<String, dynamic> _categoryToJson(domain.Category category) {
    return {
      'id': category.id,
      'name_az': category.nameAz,
      'sort_order': category.sortOrder,
      'is_hidden': category.isHidden,
      'created_at': category.createdAt.toIso8601String(),
      'updated_at': category.updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> _cardToJson(AacCard card) {
    return {
      'id': card.id,
      'category_id': card.categoryId,
      'label_az': card.labelAz,
      'image_uri': card.imageUri,
      'audio_uri': card.audioUri,
      'is_hidden': card.isHidden,
      'sort_order': card.sortOrder,
      'word_type': card.wordType.name,
      'is_core': card.isCore,
      'priority_level': card.priorityLevel.name,
      'grammar_role': card.grammarRole.name,
      'root_form': card.rootForm,
      'created_at': card.createdAt.toIso8601String(),
      'updated_at': card.updatedAt.toIso8601String(),
    };
  }

  Future<void> _addDirectoryToArchive(
    Archive archive,
    Directory dir,
    String basePath,
  ) async {
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) {
        final relativePath = path.relative(entity.path, from: basePath);
        final data = await entity.readAsBytes();
        archive.addFile(ArchiveFile(relativePath, data.length, data));
      }
    }
  }
}

class _BackupData {
  final Archive archive;
  final List<domain.Category> categories;
  final List<AacCard> cards;
  final List<GrammarVariationsCompanion> variations;
  final AppSettings settings;
  const _BackupData(
    this.archive,
    this.categories,
    this.cards,
    this.variations,
    this.settings,
  );
}
