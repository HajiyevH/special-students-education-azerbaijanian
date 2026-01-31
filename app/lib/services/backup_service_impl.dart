import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../data/database/app_database.dart';
import '../domain/entities/card.dart';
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
  })  : _database = database,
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
        'language_mode': settings.languageMode,
        'base_phrase_1_text': settings.basePhrase1Text,
        'base_phrase_1_audio_uri': settings.basePhrase1AudioUri,
        'base_phrase_2_text': settings.basePhrase2Text,
        'base_phrase_2_audio_uri': settings.basePhrase2AudioUri,
      };

      // 4. Create manifest
      final manifest = {
        'version': '1.0.0',
        'exported_at': DateTime.now().toUtc().toIso8601String(),
        'categories_count': categories.length,
        'cards_count': cards.length,
      };

      // 5. Write JSON files
      await File(path.join(backupDir.path, 'manifest.json'))
          .writeAsString(jsonEncode(manifest));
      await File(path.join(backupDir.path, 'categories.json'))
          .writeAsString(jsonEncode(categoriesJson));
      await File(path.join(backupDir.path, 'cards.json'))
          .writeAsString(jsonEncode(cardsJson));
      await File(path.join(backupDir.path, 'settings.json'))
          .writeAsString(jsonEncode(settingsJson));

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
            await file.copy(path.join(imagesDir.path, path.basename(file.path)));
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
      if (zipData != null) {
        await File(zipPath).writeAsBytes(zipData);
      }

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
      final zipFile = File(zipPath);
      if (!await zipFile.exists()) {
        return 'Backup file not found';
      }

      final bytes = await zipFile.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);

      // Check required files
      final requiredFiles = ['manifest.json', 'categories.json', 'cards.json', 'settings.json'];
      final archiveFiles = archive.files.map((f) => f.name).toSet();
      
      for (final required in requiredFiles) {
        if (!archiveFiles.contains(required)) {
          return 'Missing required file: $required';
        }
      }

      // Validate manifest
      final manifestFile = archive.files.firstWhere((f) => f.name == 'manifest.json');
      final manifestJson = jsonDecode(utf8.decode(manifestFile.content as List<int>));
      
      if (manifestJson['version'] == null) {
        return 'Invalid manifest: missing version';
      }

      // Validate categories JSON structure
      final categoriesFile = archive.files.firstWhere((f) => f.name == 'categories.json');
      final categoriesJson = jsonDecode(utf8.decode(categoriesFile.content as List<int>));
      if (categoriesJson is! List) {
        return 'Invalid categories format';
      }

      // Validate cards JSON structure
      final cardsFile = archive.files.firstWhere((f) => f.name == 'cards.json');
      final cardsJson = jsonDecode(utf8.decode(cardsFile.content as List<int>));
      if (cardsJson is! List) {
        return 'Invalid cards format';
      }

      return null; // Valid
    } catch (e) {
      return 'Error validating backup: $e';
    }
  }

  @override
  Future<void> importBackup(String zipPath) async {
    // Validate first
    final validationError = await validateBackup(zipPath);
    if (validationError != null) {
      throw Exception(validationError);
    }

    final tempDir = await getTemporaryDirectory();
    final extractDir = Directory(path.join(tempDir.path, 'import_${DateTime.now().millisecondsSinceEpoch}'));
    await extractDir.create(recursive: true);

    try {
      // 1. Extract zip
      final bytes = await File(zipPath).readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);
      
      for (final file in archive.files) {
        final filename = file.name;
        if (file.isFile) {
          final data = file.content as List<int>;
          final outFile = File(path.join(extractDir.path, filename));
          await outFile.parent.create(recursive: true);
          await outFile.writeAsBytes(data);
        }
      }

      // 2. Read data files
      final categoriesJson = jsonDecode(
        await File(path.join(extractDir.path, 'categories.json')).readAsString()
      ) as List;
      final cardsJson = jsonDecode(
        await File(path.join(extractDir.path, 'cards.json')).readAsString()
      ) as List;
      final settingsJson = jsonDecode(
        await File(path.join(extractDir.path, 'settings.json')).readAsString()
      ) as Map<String, dynamic>;

      // 3. Clear existing data and import using repositories
      // First delete all cards, then all categories (due to foreign key constraints)
      final existingCards = await _cardRepository.getAll();
      for (final card in existingCards) {
        await _cardRepository.delete(card.id);
      }
      
      final existingCategories = await _categoryRepository.getAll();
      for (final cat in existingCategories) {
        await _categoryRepository.delete(cat.id);
      }
      
      // Import categories
      for (final catJson in categoriesJson) {
        final now = DateTime.now();
        final category = domain.Category(
          id: catJson['id'] as String,
          nameAz: catJson['name_az'] as String,
          sortOrder: catJson['sort_order'] as int? ?? 0,
          isHidden: catJson['is_hidden'] as bool? ?? false,
          createdAt: catJson['created_at'] != null 
              ? DateTime.parse(catJson['created_at'] as String) 
              : now,
          updatedAt: now,
        );
        await _categoryRepository.insert(category);
      }
      
      // Import cards
      for (final cardJson in cardsJson) {
        final now = DateTime.now();
        final card = AacCard(
          id: cardJson['id'] as String,
          categoryId: cardJson['category_id'] as String,
          labelAz: cardJson['label_az'] as String,
          imageUri: cardJson['image_uri'] as String?,
          audioUri: cardJson['audio_uri'] as String?,
          isHidden: cardJson['is_hidden'] as bool? ?? false,
          sortOrder: cardJson['sort_order'] as int? ?? 0,
          createdAt: cardJson['created_at'] != null 
              ? DateTime.parse(cardJson['created_at'] as String) 
              : now,
          updatedAt: now,
        );
        await _cardRepository.insert(card);
      }
      
      // Update settings by updating the entire settings object
      final currentSettings = await _settingsRepository.get();
      final updatedSettings = currentSettings.copyWith(
        gridSize: settingsJson['grid_size'] as int? ?? 12,
        animationsEnabled: settingsJson['animations_enabled'] as bool? ?? true,
      );
      await _settingsRepository.update(updatedSettings);

      // 4. Copy media files
      final mediaImagesDir = Directory(path.join(extractDir.path, 'media', 'images'));
      if (await mediaImagesDir.exists()) {
        final targetImagesDir = Directory(await _fileService.getImagesDirectory());
        await targetImagesDir.create(recursive: true);
        await for (final file in mediaImagesDir.list()) {
          if (file is File) {
            await file.copy(path.join(targetImagesDir.path, path.basename(file.path)));
          }
        }
      }
      
      final mediaAudioDir = Directory(path.join(extractDir.path, 'media', 'audio'));
      if (await mediaAudioDir.exists()) {
        final targetAudioDir = Directory(await _fileService.getAudioDirectory());
        await targetAudioDir.create(recursive: true);
        await for (final file in mediaAudioDir.list()) {
          if (file is File) {
            await file.copy(path.join(targetAudioDir.path, path.basename(file.path)));
          }
        }
      }

      // 5. Cleanup
      await extractDir.delete(recursive: true);
    } catch (e) {
      // Cleanup on error
      if (await extractDir.exists()) {
        await extractDir.delete(recursive: true);
      }
      rethrow;
    }
  }

  // Helper methods
  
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
      'created_at': card.createdAt.toIso8601String(),
      'updated_at': card.updatedAt.toIso8601String(),
    };
  }

  Future<void> _addDirectoryToArchive(Archive archive, Directory dir, String basePath) async {
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) {
        final relativePath = path.relative(entity.path, from: basePath);
        final data = await entity.readAsBytes();
        archive.addFile(ArchiveFile(relativePath, data.length, data));
      }
    }
  }
}
