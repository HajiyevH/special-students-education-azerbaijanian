# Architecture Document — Autism AAC Education App

This document defines the engineering contract for the MVP. All agents must follow this structure.


## Current wiring (October 2026)

The startup route is `SplashScreen → MainAacScreen`. The older home/category screens remain compatibility code. UI vocabulary providers use repository streams for reactive updates; providers are the composition root for database/repository/service instances. `CardRepository` also exposes grammar variation lookup and all-card streams.

The vocabulary and sentence domains remain separate from playback. `AudioServiceImpl` serializes source changes, cancels outdated taps/sequences, resolves local file paths, and awaits `just_audio.play()` completion without a second completion-stream wait. The card editor delegates recording to the same service, stopping playback before microphone use.

Backup v2 exports grammar variations and full card/settings metadata. Imports parse and validate before mutations, run writes inside a Drift transaction, and stage/rename media on the app-documents filesystem. On a handled failure, the database rolls back and previous media directories are restored. Crash recovery for abrupt termination during filesystem/SQL coordination is not implemented.

Schema v5 rebuilds Cards to make categoryId nullable on databases whose earlier upgrades did not rebuild that column. Deletion removes dependent variations transactionally. No new runtime dependency was introduced for this pass.

`tools/generate_elevenlabs_audio.py` is a development-only, standard-library Python tool. It reads credentials locally, caches by text/voice/model, produces samples for pronunciation review, and bundles reviewed audio only with `--apply`. Installed applications retain their offline behavior. The older dependency examples and proposed use-case filenames below are illustrative; `app/pubspec.yaml` and the implemented repository/provider files define the actual baseline.

## 1. Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                        UI Layer                              │
│   (Screens, Widgets, Riverpod Providers/Controllers)         │
├─────────────────────────────────────────────────────────────┤
│                      Domain Layer                            │
│   (Entities, Use Cases, Repository Interfaces)               │
│   (Domain Services: AzLinguisticEngine, SentenceBuilder)     │
├─────────────────────────────────────────────────────────────┤
│                       Data Layer                             │
│   (Drift DB v5, Repository Implementations, DTOs)            │
├─────────────────────────────────────────────────────────────┤
│                     Services Layer                           │
│   (AudioService, FileService, BackupService)                 │
├─────────────────────────────────────────────────────────────┤
│                    Platform / OS                             │
│   (File System, Audio Hardware, Camera)                      │
└─────────────────────────────────────────────────────────────┘
```

### Layer Rules
| Layer | Can Depend On | Cannot Depend On |
|-------|---------------|------------------|
| UI | Domain, Services (via providers) | Data (directly) |
| Domain | Nothing (pure Dart) | UI, Data, Services |
| Domain Services | Domain entities only (pure Dart) | UI, Data, Services |
| Data | Domain (implements interfaces) | UI |
| Services | Domain (entities) | UI, Data |

## 2. Project Structure

```
app/
├── lib/
│   ├── main.dart                 # Entry point
│   ├── app.dart                  # MaterialApp setup
│   │
│   ├── domain/                   # Pure Dart, no Flutter imports
│   │   ├── entities/
│   │   │   ├── category.dart
│   │   │   ├── card.dart             # AacCard with wordType, isCore, priorityLevel, grammarRole
│   │   │   ├── app_settings.dart
│   │   │   ├── phrase_token.dart
│   │   │   ├── word_type.dart        # WordType enum + Fitzgerald Key colors
│   │   │   └── grammar_variation.dart # GrammarVariation, GrammarRole, GrammarType, PriorityLevel
│   │   ├── repositories/         # Abstract interfaces
│   │   │   ├── category_repository.dart
│   │   │   ├── card_repository.dart
│   │   │   └── settings_repository.dart
│   │   ├── services/             # Domain-level linguistic services (pure Dart)
│   │   │   ├── az_vowel_harmony.dart     # Vowel classification, suffix selection
│   │   │   ├── az_suffix_engine.dart     # Case suffixes, person agreement, plurals, negation
│   │   │   ├── az_word_reorder.dart      # SOV word order reordering, WordToken
│   │   │   ├── az_linguistic_engine.dart # Main orchestrator, SentenceResult
│   │   │   └── sentence_builder.dart     # Manages token list, bridges UI and engine
│   │   └── usecases/
│   │       ├── get_categories.dart
│   │       ├── get_cards_by_category.dart
│   │       ├── play_card_audio.dart
│   │       ├── speak_phrase.dart
│   │       ├── add_or_update_card.dart
│   │       ├── export_backup.dart
│   │       └── import_backup.dart
│   │
│   ├── data/                     # Drift DB v5 + implementations
│   │   ├── database/
│   │   │   ├── app_database.dart     # Schema v5, migration strategy
│   │   │   ├── tables/
│   │   │   │   ├── categories_table.dart
│   │   │   │   ├── cards_table.dart           # Extended: wordType, isCore, priorityLevel, grammarRole, rootForm
│   │   │   │   ├── settings_table.dart
│   │   │   │   └── grammar_variations_table.dart  # NEW: grammar variations for word forms
│   │   │   └── daos/
│   │   │       ├── category_dao.dart
│   │   │       ├── card_dao.dart              # getCoreWords(), getByCategory() with priority filtering
│   │   │       ├── settings_dao.dart
│   │   │       └── grammar_variation_dao.dart  # NEW: CRUD for grammar variations
│   │   ├── repositories/         # Concrete implementations
│   │   │   ├── category_repository_impl.dart
│   │   │   ├── card_repository_impl.dart
│   │   │   └── settings_repository_impl.dart
│   │   ├── seed/
│   │   │   └── seed_importer.dart
│   │   └── models/               # DTOs for JSON serialization
│   │       ├── category_dto.dart
│   │       └── card_dto.dart
│   │
│   ├── services/
│   │   ├── audio_service.dart    # play(), playSequence(), record()
│   │   ├── file_service.dart     # saveImage(), saveAudio(), getPath()
│   │   └── backup_service.dart   # exportZip(), importZip()
│   │
│   └── ui/
│       ├── providers/            # Riverpod providers
│       │   ├── category_providers.dart
│       │   ├── card_providers.dart
│       │   ├── settings_providers.dart
│       │   ├── phrase_providers.dart
│       │   ├── audio_providers.dart
│       │   ├── vocabulary_providers.dart   # NEW: coreWordsL1, categoryWordsL1/L2, wordVariations, wordSearch
│       │   └── sentence_provider.dart      # NEW: SentenceNotifier, SentenceState
│       ├── screens/
│       │   ├── splash_screen.dart
│       │   ├── home_screen.dart
│       │   ├── category_screen.dart
│       │   ├── admin/
│       │   │   ├── admin_dashboard.dart
│       │   │   ├── category_list_screen.dart
│       │   │   ├── card_list_screen.dart
│       │   │   ├── card_editor_screen.dart
│       │   │   ├── backup_restore_screen.dart
│       │   │   └── settings_screen.dart
│       │   └── widgets/          # Shared widgets
│       │       ├── card_tile.dart
│       │       ├── category_tile.dart
│       │       ├── sentence_bar.dart          # UPDATED: Proloquo2Go-style with Fitzgerald Key colors
│       │       ├── core_word_grid.dart         # NEW: L1 core words grid (4-6 columns)
│       │       ├── category_tab_bar.dart       # NEW: horizontal category chip bar
│       │       ├── fringe_word_grid.dart       # NEW: category fringe words with L1/L2 toggle
│       │       ├── grammar_popup.dart          # NEW: modal bottom sheet for grammar variations
│       │       └── audio_recorder.dart
│       └── theme/
│           └── app_theme.dart    # Colors, typography, calm UI
│
├── test/
│   ├── domain/
│   │   └── services/             # Tests for linguistic engine components
│   ├── data/
│   ├── services/
│   └── ui/
│
├── pubspec.yaml
└── analysis_options.yaml
```

## 3. Technology Stack

### Dependencies (pubspec.yaml)
```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # State Management
  flutter_riverpod: ^2.4.0
  riverpod_annotation: ^2.3.0
  
  # Database
  drift: ^2.14.0
  sqlite3_flutter_libs: ^0.5.0
  path_provider: ^2.1.0
  path: ^1.8.0
  
  # Audio
  just_audio: ^0.9.36           # Playback
  record: ^5.0.4                # Recording
  
  # File/Media
  image_picker: ^1.0.4          # Gallery/camera
  archive: ^3.4.0               # Zip for backup
  share_plus: ^7.2.0            # Share backup file
  file_picker: ^6.1.0           # Import backup
  
  # Utilities
  uuid: ^4.2.0
  intl: ^0.18.0                 # Date formatting

dev_dependencies:
  flutter_test:
    sdk: flutter
  drift_dev: ^2.14.0
  build_runner: ^2.4.0
  riverpod_generator: ^2.3.0
  mocktail: ^1.0.0
  flutter_lints: ^3.0.0
```

### Why These Choices
| Package | Justification |
|---------|--------------|
| Drift | Type-safe SQL, migrations, offline-first |
| Riverpod | Compile-safe DI, testable, no context needed |
| just_audio | Reliable playback, playlist support |
| record | Simple recording API, cross-platform |
| archive | Pure Dart zip, no native dependencies |

## 4. Database Schema (Drift)

### Categories Table
```dart
class Categories extends Table {
  TextColumn get id => text()();           // UUID
  TextColumn get nameAz => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text()();    // ISO 8601
  TextColumn get updatedAt => text()();
  
  @override
  Set<Column> get primaryKey => {id};
}
```

### Cards Table
```dart
class Cards extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text().nullable().references(Categories, #id)(); // nullable for core words
  TextColumn get labelAz => text()();
  TextColumn get imageUri => text().nullable()();
  TextColumn get audioUri => text().nullable()();
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get wordType => text().withDefault(const Constant('noun'))();        // Fitzgerald Key
  BoolColumn get isCore => boolean().withDefault(const Constant(false))();        // Core word flag
  TextColumn get priorityLevel => text().withDefault(const Constant('level1'))(); // Crescendo tier
  TextColumn get grammarRole => text().withDefault(const Constant('directObject'))(); // SOV role
  TextColumn get rootForm => text().nullable()();                                  // For variation lookup
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  
  @override
  Set<Column> get primaryKey => {id};
}
```

### GrammarVariations Table (NEW)
```dart
class GrammarVariations extends Table {
  TextColumn get id => text()();                                    // UUID
  TextColumn get wordId => text().references(Cards, #id)();         // Parent card
  TextColumn get form => text()();                                  // Inflected form, e.g., "getdi"
  TextColumn get label => text()();                                 // Display label, e.g., "Keçmiş zaman"
  TextColumn get grammarType => text()();                           // tense, case_, plural, etc.
  TextColumn get audioUri => text().nullable()();                   // Audio for inflected form
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  
  @override
  Set<Column> get primaryKey => {id};
}
```

### AppSettings Table
```dart
class AppSettingsTable extends Table {
  IntColumn get id => integer().autoIncrement()();  // Always 1 row
  IntColumn get gridSize => integer().withDefault(const Constant(12))();
  BoolColumn get animationsEnabled => boolean().withDefault(const Constant(true))();
  TextColumn get languageMode => text().withDefault(const Constant('az'))();
  TextColumn get basePhrase1Text => text().withDefault(const Constant('İstəyirəm'))();
  TextColumn get basePhrase1AudioUri => text()();
  TextColumn get basePhrase2Text => text().withDefault(const Constant('Mənə kömək et'))();
  TextColumn get basePhrase2AudioUri => text()();
}
```

### Migration Strategy
- **Version 1**: Initial schema (categories, cards, settings)
- **Version 2**: Added showLabels to settings
- **Version 3**: Added wordType and isCore to Cards
- **Version 4**: Added priorityLevel, grammarRole, rootForm and GrammarVariations
- **Version 5**: Rebuild Cards to repair legacy non-null categoryId constraints
- Uses Drift's `MigrationStrategy` with `onUpgrade` for incremental migrations
- Never delete user data without explicit backup warning

## 5. Service Contracts

### AudioService
```dart
abstract class AudioService {
  /// Play a single audio file
  /// Returns immediately, audio plays async
  /// If uri is null/empty, does nothing (no crash)
  Future<void> play(String? uri);
  
  /// Play multiple audio files sequentially
  /// Skips any null/empty URIs in the list
  Future<void> playSequence(List<String?> uris);
  
  /// Stop any currently playing audio
  Future<void> stop();
  
  /// Start recording to the given path
  Future<void> startRecording(String path);
  
  /// Stop recording and return the final path
  Future<String?> stopRecording();
  
  /// Check if currently recording
  bool get isRecording;
}
```

### FileService
```dart
abstract class FileService {
  /// Get app documents directory path
  Future<String> getAppDirectory();
  
  /// Save image for a card, returns final URI
  /// Overwrites if exists
  Future<String> saveImage(String cardId, File sourceFile);
  
  /// Save audio for a card, returns final URI
  /// Overwrites if exists
  Future<String> saveAudio(String cardId, File sourceFile);
  
  /// Delete media files for a card
  Future<void> deleteCardMedia(String cardId);
  
  /// Check if file exists
  Future<bool> fileExists(String uri);
  
  /// Resolve asset:// or file:// URI to actual path
  String resolvePath(String uri);
}
```

### BackupService
```dart
abstract class BackupService {
  /// Export full app state to zip file
  /// Returns path to created zip
  Future<String> exportBackup();
  
  /// Import backup from zip file
  /// Validates structure first
  /// Applies atomically (all or nothing)
  Future<void> importBackup(String zipPath);
  
  /// Validate zip structure without importing
  Future<bool> validateBackup(String zipPath);
}
```

## 5.1. Domain Services (Azerbaijani Linguistic Engine)

Domain services are **pure Dart** with no Flutter/framework dependencies. They live in `lib/domain/services/` and handle Azerbaijani language processing.

### AzVowelHarmony
Classifies words by their last vowel and selects correct suffix variants.
```dart
class AzVowelHarmony {
  VowelClass classifyWord(String word);          // hard or soft
  String selectSuffix(String word, Map<VowelClass, String> variants);
  bool needsBufferConsonant(String word);        // word ends in vowel?
  String getBufferConsonant(SuffixType type);    // 'y' (general) or 'n' (possessive)
}
```

### AzSuffixEngine
Applies morphological transformations using vowel harmony rules.
```dart
class AzSuffixEngine {
  String applyCaseSuffix(String word, CaseType caseType);   // 6 cases
  String applyPersonSuffix(String verbStem, PersonType person); // 6 persons
  String makePlural(String word);                            // -lar/-lər
  String makeNegative(String word);                          // -ma/-mə + voicing
}
```

**Supported cases:** nominative, accusative, dative, locative, ablative, instrumental
**Supported persons:** mən, sən, o, biz, siz, onlar

### AzWordReorder
Reorders `WordToken` lists into proper SOV order.
```dart
class AzWordReorder {
  List<WordToken> reorder(List<WordToken> tokens);
}

class WordToken {
  final String text;
  final GrammarRole role;      // subject, directObject, verb, etc.
  final String? audioUri;
  final String? modifies;      // for adjectives: noun they modify
}
```

**Position hierarchy:** Subject → Adverb → Indirect Object → Direct Object → Question → Negation → Verb (always last). Modifiers stay immediately before their target noun.

### AzLinguisticEngine
Main orchestrator that processes tokens into grammatically correct output.

Raw tokens retain verb roots, adjective roots and subject person/number metadata. AzVerbGovernment first selects Azerbaijani dative for one bare reviewed place complement of getmək/gəlmək. Noun roots bind only bare cards; explicit cases are protected. Explicit verb forms retain a separate case-government root without enabling reconjugation. For a single explicit subject and supported predicate, the engine then applies present agreement before SOV ordering. Explicitly selected forms have no automatic root binding and retain their tense/case. Rebuilding from raw tokens on undo restores commands when the subject is removed. Form recordings arrive asynchronously through the provider; changed forms require exact matching audio, and the board blocks playback when that audio is missing.

```dart
class AzLinguisticEngine {
  SentenceResult process(List<WordToken> tokens);
  String preview(List<WordToken> tokens);
}

class SentenceResult {
  final String displayText;          // Full sentence
  final List<WordToken> orderedTokens; // SOV-ordered tokens
  final List<String> audioUris;      // Audio in playback order
  final String explanation;          // Transformations applied
}
```

### SentenceBuilder
Bridges UI taps and the linguistic engine.
```dart
class SentenceBuilder {
  void addWord(WordToken token);
  void removeLastWord();
  void clear();
  SentenceResult build();            // Process through AzLinguisticEngine
  String preview();                  // Quick preview without full processing
  List<String> getAudioSequence();   // Audio URIs in SOV order
}
```

## 6. Riverpod Provider Structure

```dart
// Database provider (singleton)
@Riverpod(keepAlive: true)
AppDatabase appDatabase(AppDatabaseRef ref) => AppDatabase();

// Repository providers
@riverpod
CategoryRepository categoryRepository(CategoryRepositoryRef ref) =>
    CategoryRepositoryImpl(ref.watch(appDatabaseProvider));

@riverpod
CardRepository cardRepository(CardRepositoryRef ref) =>
    CardRepositoryImpl(ref.watch(appDatabaseProvider));

// Service providers
@Riverpod(keepAlive: true)
AudioService audioService(AudioServiceRef ref) => AudioServiceImpl();

@Riverpod(keepAlive: true)
FileService fileService(FileServiceRef ref) => FileServiceImpl();

// State providers
@riverpod
class CategoriesNotifier extends _$CategoriesNotifier {
  @override
  Future<List<Category>> build() async {
    return ref.watch(categoryRepositoryProvider).getVisible();
  }
}

@riverpod
class PhraseNotifier extends _$PhraseNotifier {
  @override
  PhraseState build() => PhraseState.empty();
  
  void setBasePhrase(PhraseToken token) { ... }
  void addToken(PhraseToken token) { ... }
  void removeLastToken() { ... }
  void clear() { ... }
}
```

### Vocabulary Providers (NEW)
```dart
// vocabulary_providers.dart — Crescendo vocabulary model

@riverpod
Future<List<AacCard>> coreWordsL1(CoreWordsL1Ref ref);           // Core words at L1 priority

@riverpod
Future<List<AacCard>> categoryWordsL1(ref, String categoryId);   // Fringe words at L1

@riverpod
Future<List<AacCard>> categoryWordsL2(ref, String categoryId);   // Fringe words at L2 (behind "More")

@riverpod
Future<List<GrammarVariation>> wordVariations(ref, String wordId); // Grammar variations for a word

@riverpod
Future<List<AacCard>> wordSearch(ref, String query);             // Search across all cards
```

### Sentence Provider (NEW)
```dart
// sentence_provider.dart — Manages sentence building state

class SentenceState {
  final List<WordToken> rawTokens;
  final SentenceResult? processedResult;
  final bool isProcessing;
  String get displayText;
  bool get isEmpty;
}

@riverpod
class SentenceNotifier extends _$SentenceNotifier {
  void addWord(AacCard card);        // Add word from card tap
  void addToken(WordToken token);    // Add raw token (e.g., grammar variation)
  void removeLastWord();             // Backspace
  void clear();                      // Clear all
  List<String> getAudioSequence();   // Audio URIs in SOV order
}
```

## 7. Media Storage Rules

### Directory Structure
```
{appDocumentsDir}/
├── images/
│   ├── {cardId1}.jpg
│   ├── {cardId2}.jpg
│   └── ...
├── audio/
│   ├── {cardId1}.m4a
│   ├── {cardId2}.m4a
│   └── ...
└── backups/           # Temporary, for export staging
```

### URI Conventions
| Type | Format | Example |
|------|--------|---------|
| Bundled asset | `asset://symbols/{name}.png` | `asset://symbols/apple.png` |
| User image | `file://images/{cardId}.jpg` | `file://images/abc-123.jpg` |
| User audio | `file://audio/{cardId}.m4a` | `file://audio/abc-123.m4a` |
| Bundled audio | `asset://audio/{name}.m4a` | `asset://audio/isteyirem.m4a` |

### Resolution Logic
```dart
String resolvePath(String uri) {
  if (uri.startsWith('asset://')) {
    return 'assets/${uri.substring(8)}';  // For AssetBundle
  } else if (uri.startsWith('file://')) {
    return '${appDir}/${uri.substring(7)}';
  }
  return uri;  // Assume absolute path
}
```

## 8. Error Handling Strategy

### Principle: Never Crash, Always Inform
```dart
// BAD
final audio = File(path).readAsBytes(); // Throws if missing

// GOOD
if (await fileService.fileExists(uri)) {
  await audioService.play(uri);
} else {
  showMessage('Səs yoxdur');  // Non-blocking snackbar
}
```

### Error Messages (Azerbaijani)
| Scenario | Message |
|----------|---------|
| Missing audio | "Səs yoxdur" |
| Missing image | "Şəkil tapılmadı" |
| Invalid file | "Fayl tapılmadı" |
| Backup failed | "Ehtiyat nüsxəsi uğursuz oldu" |
| Import failed | "İdxal uğursuz oldu" |
| Empty category | "Bu kateqoriyada kart yoxdur" |

### Logging (Debug only)
- Use `debugPrint` for development
- No analytics/crash reporting in MVP
- Consider adding optional crash reporting in Phase 2

## 9. Testing Strategy

### Unit Tests (domain/, data/, services/)
```dart
// Example: CardRepository test
test('getByCategory returns only visible cards', () async {
  final repo = CardRepositoryImpl(testDb);
  await repo.insert(visibleCard);
  await repo.insert(hiddenCard);
  
  final result = await repo.getByCategory(categoryId, visibleOnly: true);
  
  expect(result, [visibleCard]);
});
```

### Widget Tests (ui/)
```dart
// Example: CardTile test
testWidgets('CardTile plays audio on tap', (tester) async {
  final mockAudio = MockAudioService();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [audioServiceProvider.overrideWithValue(mockAudio)],
      child: CardTile(card: testCard),
    ),
  );
  
  await tester.tap(find.byType(CardTile));
  verify(() => mockAudio.play(testCard.audioUri)).called(1);
});
```

### Integration Tests
- Full startup flow with seed import
- Backup export → fresh install → import → verify state

## 10. Build & CI

### Commands
```bash
# Get dependencies
flutter pub get

# Generate Drift code
dart run build_runner build --delete-conflicting-outputs

# Run tests
flutter test

# Build APK
flutter build apk --release

# Build iOS
flutter build ios --release
```

### CI Pipeline (GitHub Actions)
```yaml
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: dart run build_runner build
      - run: flutter test
      - run: flutter analyze
```

## 11. Security & Privacy

The local browser preview selects a Web Audio-backed AudioService through a conditional import. Its web entry point registers synchronous gesture listeners to resume audio before Flutter's asynchronous work. Only bundled asset URIs are allowed; decoded clips are cached locally and playback operations cancel older sequences. Native builds retain AudioServiceImpl and recording support. The child screen catches sentence playback failures and shows an Azerbaijani message.

### MVP Guarantees
- No network calls
- No data leaves device
- No analytics/tracking
- No account required
- All storage local to app sandbox

### Future Considerations (Not MVP)
- Encrypt backup files (optional)
- PIN protection for Admin Mode
- Audit log for content changes
