import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/repositories/card_repository_impl.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../data/seed/seed_importer.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/card.dart';
import '../../domain/entities/category.dart' as domain;
import '../../domain/repositories/card_repository.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../services/audio_service.dart';
import '../../services/audio_service_factory.dart'
    if (dart.library.js_interop) '../../services/audio_service_web.dart';
import '../../services/backup_service.dart';
import '../../services/backup_service_impl.dart';
import '../../services/file_service.dart';
import '../../services/file_service_impl.dart';

// ============================================================================
// Database & DAOs
// ============================================================================

/// Singleton database instance
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

// ============================================================================
// Repositories
// ============================================================================

/// Category repository provider
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return CategoryRepositoryImpl(db.categoryDao);
});

/// Card repository provider
final cardRepositoryProvider = Provider<CardRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return CardRepositoryImpl(db.cardDao);
});

/// Settings repository provider
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return SettingsRepositoryImpl(db.settingsDao);
});

// ============================================================================
// Services
// ============================================================================

/// Audio service provider
final audioServiceProvider = Provider<AudioService>((ref) {
  final service = createAudioService();
  ref.onDispose(() => service.dispose());
  return service;
});

/// File service provider
final fileServiceProvider = Provider<FileService>((ref) {
  return FileServiceImpl();
});

/// Backup service provider
final backupServiceProvider = Provider<BackupService>((ref) {
  final db = ref.watch(databaseProvider);
  final categoryRepo = ref.watch(categoryRepositoryProvider);
  final cardRepo = ref.watch(cardRepositoryProvider);
  final settingsRepo = ref.watch(settingsRepositoryProvider);
  final fileService = ref.watch(fileServiceProvider) as FileServiceImpl;

  return BackupServiceImpl(
    database: db,
    categoryRepository: categoryRepo,
    cardRepository: cardRepo,
    settingsRepository: settingsRepo,
    fileService: fileService,
  );
});

// ============================================================================
// Seed Importer
// ============================================================================

/// Seed importer for first-run data
final seedImporterProvider = Provider<SeedImporter>((ref) {
  final db = ref.watch(databaseProvider);
  return SeedImporter(database: db);
});

// ============================================================================
// App Initialization
// ============================================================================

/// Initialize app data (seed on first run)
final appInitializerProvider = FutureProvider<bool>((ref) async {
  final seedImporter = ref.watch(seedImporterProvider);

  // Check if this is first run and import seed data if needed
  final imported = await seedImporter.importIfNeeded();

  return imported;
});

// ============================================================================
// Data Providers
// ============================================================================

/// Watch all categories (visible and hidden)
final allCategoriesProvider = StreamProvider<List<domain.Category>>((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return repo.watchAll();
});

/// Watch all visible categories
final visibleCategoriesProvider = StreamProvider<List<domain.Category>>((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return repo.watchVisible();
});

/// Watch cards for a specific category
final categoryCardsProvider = StreamProvider.family<List<AacCard>, String>((
  ref,
  categoryId,
) {
  final repo = ref.watch(cardRepositoryProvider);
  return repo.watchByCategory(categoryId, visibleOnly: true);
});

/// Watch core words (always visible, cross-category vocabulary)
final coreWordsProvider = StreamProvider<List<AacCard>>((ref) {
  final repo = ref.watch(cardRepositoryProvider);
  return repo.watchCoreWords(visibleOnly: true);
});

/// Watch current app settings (real-time updates)
final appSettingsProvider = StreamProvider<AppSettings>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watch();
});

// ============================================================================
// UI State Providers
// ============================================================================

/// Currently selected base phrase index (0 or 1)
final selectedBasePhraseProvider = StateProvider<int>((ref) => 0);

/// Current phrase tokens (labels of tapped cards)
final phraseTokensProvider = StateProvider<List<String>>((ref) => []);
