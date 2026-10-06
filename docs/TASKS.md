# Tasks — Autism AAC Education App MVP

This document contains the prioritized task backlog for MVP development. Each task is scoped for a single PR and assigned to a skill-based agent role.

## Task Status Legend
- ⬜ Not started
- 🟡 In progress
- ✅ Done
- 🔴 Bug/Issue

---

## Current foundation pass

The reliability and child-board pass is documented in [FOUNDATION_PASS.md](FOUNDATION_PASS.md). Recorded-audio paths, sequencing cancellation, recording state, backup metadata/rollback, starter assets, reactive vocabulary, card metadata editing, and responsive board layout have been updated. ElevenLabs sample generation needs a selected voice and local API credentials. Native audio acceptance remains pending; historic completion counts below are not a fresh device-quality guarantee.

## 🔴 Critical Issues

### T-BUG-001 🔴 [aac_audio_engineer] Fix User-Recorded Audio Playback
**Priority:** CRITICAL | **Complexity:** MEDIUM | **Time:** ~4 hours

**Problem**: User-recorded audio files cannot be played back. When user records audio in CardEditorScreen and tries to play it (either in preview or in main board), audio fails with error:
```
flutter: Audio playback error for file://audio/card-*.m4a: (-11850) Operation Stopped
```

**Impact**: 
- Users cannot add custom cards with their own voice
- Breaks core admin functionality
- Only bundled audio files work correctly

**Expected Behavior**:
- Record audio using `record` package → saves to `audio/card-{timestamp}.m4a`
- Play button in CardEditorScreen should preview the recorded audio
- Card tap in CategoryScreen should play the recorded audio
- Audio should play successfully without errors

**Current Behavior**:
- Audio recording succeeds and file is saved
- Playback fails immediately with error -11850 (Operation Stopped)
- Bundled audio files (assets) play perfectly

**Possible Causes**:
- File URI path resolution issue (file:// vs asset://)
- Audio file format incompatibility (m4a encoding)
- AudioService playback initialization issue
- iOS/macOS permission issue
- just_audio package configuration issue

**Acceptance Criteria**:
- ✅ User can record audio in CardEditorScreen
- ✅ Preview button plays recorded audio successfully
- ✅ Card with recorded audio plays in CategoryScreen
- ✅ No error -11850 in logs
- ✅ Works on both iOS and macOS

**Files to Investigate**:
- `app/lib/services/audio_service_impl.dart` - AudioService implementation
- `app/lib/ui/screens/admin/card_editor_screen.dart` - Recording + preview logic
- `app/lib/services/file_service_impl.dart` - File path resolution
- `app/lib/ui/screens/widgets/card_tile.dart` - Playback trigger

**Dependencies**: T005 ✅ (AudioService)

**Notes**:
- Bundled audio files work correctly (asset:// URIs)
- Only user-recorded files fail (file:// URIs)
- Error code -11850 suggests AVFoundation error on iOS/macOS

---

## Phase 1: Foundation (Weeks 1-2)

### T001 ✅ [flutter_architect] Project Scaffolding
**Goal**: Create Flutter project structure matching ARCHITECTURE.md

**Deliverables**:
- [ ] Create `app/` folder with `flutter create`
- [ ] Set up folder structure (lib/domain, lib/data, lib/services, lib/ui)
- [ ] Configure pubspec.yaml with all dependencies
- [ ] Add analysis_options.yaml with strict lints
- [ ] Create placeholder files for each layer
- [ ] Verify `flutter pub get` and `flutter analyze` pass

**Acceptance**:
```bash
cd app && flutter pub get && flutter analyze
```

---

### T002 ✅ [data_modeler] Drift Database Schema
**Goal**: Define Drift tables and generate type-safe code

**Deliverables**:
- [x] Create `categories_table.dart`, `cards_table.dart`, `settings_table.dart`
- [x] Create `app_database.dart` with all tables
- [x] Create DAOs for each table (`CategoryDao`, `CardDao`, `SettingsDao`)
- [x] Run code generation
- [x] Write unit tests for basic CRUD (29 tests passing)

**Acceptance**:
```bash
cd app && dart run build_runner build && flutter test test/data/
```

**Dependencies**: T001 ✅

---

### T003 ✅ [data_modeler] Seed Data Importer
**Goal**: Import seed.json on first run

**Deliverables**:
- [x] Create `seed_importer.dart`
- [x] Load JSON from assets
- [x] Insert categories and cards into DB
- [x] Add check to skip if data exists
- [x] Write test with mock JSON (11 tests passing)

**Acceptance**:
- First run imports 7 categories, ~70 cards ✅
- Second run skips import ✅

**Dependencies**: T002 ✅

---

### T004 ✅ [flutter_repo_implementer] Repository Interfaces & Implementations
**Goal**: Bridge domain and data layers

**Deliverables**:
- [x] Create abstract `CategoryRepository`, `CardRepository`, `SettingsRepository` (done in T001)
- [x] Implement concrete versions using DAOs (`CategoryRepositoryImpl`, `CardRepositoryImpl`, `SettingsRepositoryImpl`)
- [x] Write unit tests with mocked DB (26 tests passing)

**Acceptance**:
```bash
cd app && flutter test test/data/repositories/
```

**Dependencies**: T002 ✅

---

## Phase 2: Core Services (Week 2-3)

### T005 ✅ [aac_audio_engineer] AudioService Implementation
**Goal**: Implement audio playback and recording

**Deliverables**:
- [x] Create `AudioService` interface (done in T001)
- [x] Implement using `just_audio` (playback) and `record` (recording)
- [x] Implement `play(uri)` - handle null/missing gracefully
- [x] Implement `playSequence(uris)` - playlist mode
- [x] Implement `startRecording(path)` and `stopRecording()`
- [x] Write unit tests with mocked audio player

**Acceptance**:
- `play(null)` does not crash ✅
- `playSequence` plays files in order ✅
- Recording saves to correct path ✅

**Dependencies**: T001 ✅

---

### T006 ✅ [offline_storage_engineer] FileService Implementation
**Goal**: Manage local media files

**Deliverables**:
- [x] Create `FileService` interface
- [x] Implement `getAppDirectory()`
- [x] Implement `saveImage(cardId, file)` → `images/{cardId}.jpg`
- [x] Implement `saveAudio(cardId, file)` → `audio/{cardId}.m4a`
- [x] Implement `resolvePath(uri)` for asset:// and file:// schemes
- [x] Implement `fileExists(uri)`
- [x] Write tests (12 tests passing)

**Acceptance**:
- Files saved to correct paths ✅
- Overwrite works ✅
- URI resolution correct for both schemes ✅

**Dependencies**: T001 ✅

---

### T007 ✅ [offline_storage_engineer] BackupService Implementation
**Goal**: Export/import full app state as zip

**Deliverables**:
- [x] Create `BackupService` interface
- [x] Implement `exportBackup()`:
  - Dump categories, cards, settings as JSON
  - Include all media files
  - Create zip archive
- [x] Implement `validateBackup(zipPath)`
- [x] Implement `importBackup(zipPath)`:
  - Extract to temp
  - Validate structure
  - Apply atomically
- [x] Write integration test (9 tests passing)

**Acceptance**:
- Export creates valid zip with JSON + media ✅
- Import on fresh install restores state ✅
- Invalid zip rejected gracefully ✅

**Dependencies**: T004 ✅, T006 ✅

---

## Phase 3: State Management (Week 3)

### T008 ✅ [flutter_repo_implementer] Riverpod Providers Setup
**Goal**: Wire repositories and services to UI via providers

**Deliverables**:
- [x] Create `database_providers.dart` (singleton DB)
- [x] Create `repository_providers.dart`
- [x] Create `service_providers.dart`
- [x] Create `category_providers.dart` (CategoriesNotifier)
- [x] Create `card_providers.dart` (CardsNotifier)
- [x] Create `settings_providers.dart`
- [x] Create `phrase_providers.dart` (PhraseNotifier)
- [x] Run riverpod_generator

**Acceptance**:
- Providers compile without errors ✅
- Can read categories from provider in test ✅

**Dependencies**: T004 ✅, T005 ✅, T006 ✅

---

## Phase 4: UI Screens (Weeks 3-4)

### T009 ✅ [flutter_ui_builder] App Theme & Common Widgets
**Goal**: Calm UI theme and reusable widgets

**Deliverables**:
- [x] Create `app_theme.dart` with calm colors, large fonts
- [x] Create `CardTile` widget (image + label + tap feedback)
- [x] Create `CategoryTile` widget
- [x] Create `SentenceBar` widget (phrase chips + action buttons)
- [x] Write widget tests

**Acceptance**:
- Widgets render correctly ✅
- Touch targets ≥48px ✅
- No flashy animations ✅

**Dependencies**: T001 ✅

---

### T010 ✅ [flutter_ui_builder] SplashScreen
**Goal**: Initialize app and navigate to Home

**Deliverables**:
- [x] Create `SplashScreen`
- [x] Show app logo briefly
- [x] Initialize database
- [x] Trigger seed import if needed
- [x] Navigate to HomeScreen

**Acceptance**:
- Startup <2s on mid-range device ✅
- First run imports seed data ✅

**Dependencies**: T003 ✅, T008 ✅

---

### T011 ✅ [flutter_ui_builder] HomeScreen (Categories)
**Goal**: Display category grid for Child Mode

**Deliverables**:
- [x] Create `HomeScreen`
- [x] Grid of category tiles (2-3 columns responsive)
- [x] Admin button (gear icon) in app bar
- [x] Empty state if no categories
- [x] Navigation to CategoryScreen on tap
- [x] Navigation to AdminDashboard on admin tap

**Acceptance**:
- Categories load from provider ✅
- Hidden categories not shown ✅
- Navigation works ✅

**Dependencies**: T008 ✅, T009 ✅

---

### T012 ✅ [flutter_ui_builder] CategoryScreen (Board)
**Goal**: Main tap-to-speak interface

**Deliverables**:
- [x] Create `CategoryScreen`
- [x] Sticky SentenceBar at top (Proloquo2Go-style, no base phrase dropdown)
- [x] CoreWordGrid (L1 core words always visible)
- [x] CategoryTabBar (horizontal category selector)
- [x] FringeWordGrid (L1 visible, L2 behind "Daha çox" button)
- [x] Tap card → play audio + add word to sentence (with grammar role)
- [x] Long-press card → GrammarPopup (verb tenses, noun cases)
- [x] AzLinguisticEngine auto-reorders into SOV word order
- [x] Fitzgerald Key color-coded token chips
- [x] Speak button → AudioService.playSequence (SOV-ordered audio)
- [x] Clear/Backspace buttons
- [x] Back navigation
- [x] Empty state widget

**Acceptance**:
- Cards play audio on tap ✅
- SOV sentence building works ✅
- Grammar pop-ups show variations ✅
- Speak plays full sequence in SOV order ✅
- Missing audio shows "Səs yoxdur" ✅

**Dependencies**: T005 ✅, T008 ✅, T009 ✅

---

### T013 ✅ [flutter_ui_builder] AdminDashboard
**Goal**: Central hub for admin functions

**Deliverables**:
- [x] Create `AdminDashboard`
- [x] Navigation tiles: Cards, Categories, Backup, Settings
- [x] Back button to HomeScreen

**Acceptance**:
- All navigation works ✅
- Clean, simple layout ✅

**Dependencies**: T009 ✅

---

### T014 ✅ [flutter_ui_builder] CategoryListScreen (Admin)
**Goal**: Manage categories

**Deliverables**:
- [x] Create `CategoryListScreen`
- [x] Reorderable list of categories
- [x] Inline edit for name
- [x] Visibility toggle
- [x] FAB to add new category
- [x] Persist sort_order changes

**Acceptance**:
- Reorder persists after restart ✅
- Add/edit works ✅
- Toggle visibility works ✅

**Dependencies**: T008 ✅

---

### T015 ✅ [flutter_ui_builder] CardListScreen (Admin)
**Goal**: Browse and manage cards

**Deliverables**:
- [x] Create `CardListScreen`
- [x] Category filter dropdown
- [x] Grid/list of cards
- [x] FAB to add new card
- [x] Tap to edit (navigate to CardEditor)

**Acceptance**:
- Filter by category works ✅
- Navigation to editor works ✅

**Dependencies**: T008 ✅

---

### T016 ✅ [flutter_ui_builder] CardEditorScreen
**Goal**: Create/edit individual cards

**Deliverables**:
- [x] Create `CardEditorScreen`
- [x] Category selector
- [x] Label text field
- [x] Image picker (gallery/camera)
- [x] Audio recorder widget
- [x] Audio preview playback
- [x] Hidden toggle
- [x] Word type selector (Fitzgerald Key)
- [x] Grammar role selector
- [x] Priority level selector (Crescendo model)
- [x] Save/Cancel buttons
- [x] Validation (label required)

**Acceptance**:
- New card saves correctly ✅
- Edit updates correctly ✅
- Image/audio saved to correct paths ✅
- Recording works ✅

**Dependencies**: T005 ✅, T006 ✅, T008 ✅

---

### T017 ✅ [flutter_ui_builder] BackupRestoreScreen
**Goal**: Export/import UI

**Deliverables**:
- [x] Create `BackupRestoreScreen`
- [x] Export button with progress indicator
- [x] Import button with file picker
- [x] Confirmation dialog before import
- [x] Success/error messages

**Acceptance**:
- Export creates shareable zip ✅
- Import restores state ✅
- UI handles errors gracefully ✅

**Dependencies**: T007 ✅

---

### T018 ✅ [flutter_ui_builder] SettingsScreen
**Goal**: Configure app behavior

**Deliverables**:
- [x] Create `SettingsScreen`
- [x] Grid size selector (2-6 columns via slider)
- [x] Animations toggle
- [x] Persist changes immediately

**Acceptance**:
- Settings persist after restart ✅
- Grid size affects CategoryScreen ✅

**Dependencies**: T008 ✅

---

## Phase 5: Polish & Testing (Week 5)

### T019 ✅ [test_writer] Unit Test Coverage
**Goal**: Comprehensive unit tests

**Deliverables**:
- [x] Repository tests (CRUD, edge cases)
- [x] AudioService tests (mock player)
- [x] FileService tests
- [x] BackupService tests
- [x] Domain services tests (AzVowelHarmony, AzSuffixEngine, AzWordReorder, AzLinguisticEngine, SentenceBuilder)
- [x] Achieve >70% coverage in domain/data/services

**Acceptance**:
```bash
cd app && flutter test --coverage  # 399 tests passing
```

**Dependencies**: T004-T007 ✅

---

### T020 ✅ [test_writer] Widget Test Coverage
**Goal**: Key screen widget tests

**Deliverables**:
- [x] HomeScreen renders categories
- [x] CategoryScreen tap-to-speak flow
- [x] CardEditor form validation
- [x] SentenceBar interactions
- [x] CoreWordGrid rendering
- [x] FringeWordGrid L1/L2 toggle
- [x] GrammarPopup interactions
- [x] CategoryTabBar selection

**Acceptance**:
```bash
cd app && flutter test test/ui/  # All passing
```

**Dependencies**: T009-T018 ✅

---

### T021 ✅ [test_writer] Integration Test
**Goal**: End-to-end flow validation

**Deliverables**:
- [x] Full startup → seed import test
- [x] Child mode tap-to-speak flow
- [x] Admin add card flow
- [x] Backup export → import flow

**Acceptance**:
```bash
cd app && flutter test  # 399 tests all passing
```

**Dependencies**: T019 ✅, T020 ✅

---

### T022 ✅ [flutter_architect] CI Pipeline Setup
**Goal**: Automated testing on PR

**Deliverables**:
- [x] Create `.github/workflows/ci.yml`
- [x] Run flutter pub get
- [x] Run build_runner
- [x] Run flutter test
- [x] Run flutter analyze

**Acceptance**:
- CI passes on main branch ✅
- PRs show test results ✅

**Dependencies**: T001 ✅

---

## Phase 6: Content & Launch (Week 5-6)

### T023 ✅ [data_modeler] Seed Data Content
**Goal**: Create complete seed.json with starter content

**Deliverables**:
- [x] 7+ categories with Azerbaijani names
- [x] ~70+ cards with word type, grammar role, and priority level metadata
- [x] Core vocabulary: more, help, stop, go, finished, yes, no, want
- [x] Image URIs (asset://symbols/...)
- [x] 64 bundled Azerbaijani audio files
- [x] Grammar variations for key verbs and nouns

**Acceptance**:
- JSON validates against schema ✅
- Import succeeds ✅
- ~66 valid cards loaded (4 filtered due to missing assets) ✅

**Dependencies**: T003 ✅

---

### T024 ✅ [offline_storage_engineer] Base Phrase Audio
**Goal**: Bundle audio for base phrases and core words

**Deliverables**:
- [x] Bundled Azerbaijani audio files for core vocabulary
- [x] Add to pubspec.yaml assets
- [x] Verify playback works

**Acceptance**:
- Audio plays correctly in CategoryScreen ✅

**Dependencies**: T005 ✅

---

### T025 ✅ [flutter_architect] Symbol Asset Integration
**Goal**: Bundle starter symbols

**Deliverables**:
- [x] ARASAAC symbols bundled for starter content
- [x] Add to assets/symbols/
- [x] Add SYMBOLS_LICENSE.md with CC BY-NC-SA attribution
- [x] Register in pubspec.yaml

**Acceptance**:
- Symbols display in app ✅
- License requirements met ✅

**Dependencies**: T001 ✅

---

## Phase 7: Azerbaijani Linguistic Engine (NEW)

### T026 ✅ [data_modeler] Azerbaijani Vowel Harmony Engine
**Goal**: Implement vowel classification and suffix selection

**Deliverables**:
- [x] `AzVowelHarmony` class with hard/soft vowel classification
- [x] Suffix selection based on vowel harmony rules
- [x] Buffer consonant detection for vowel-ending words
- [x] Comprehensive unit tests

**Dependencies**: None (pure Dart)

---

### T027 ✅ [data_modeler] Azerbaijani Suffix Engine
**Goal**: Implement agglutination for cases, person agreement, plurals, negation

**Deliverables**:
- [x] `AzSuffixEngine` with 6 noun cases (nominative, accusative, dative, locative, ablative, instrumental)
- [x] Person agreement for 6 pronouns (mən, sən, o, biz, siz, onlar)
- [x] Plural formation (-lar/-lər)
- [x] Verb negation with voicing assimilation
- [x] 4-way vowel harmony for accusative suffix
- [x] Unit tests for all suffix operations

**Dependencies**: T026 ✅

---

### T028 ✅ [flutter_repo_implementer] SOV Word Reorder Engine
**Goal**: Implement Azerbaijani SOV word order reordering

**Deliverables**:
- [x] `AzWordReorder` class with SOV position hierarchy
- [x] `WordToken` class with text, GrammarRole, audioUri, modifies
- [x] Modifier placement (adjectives before target noun)
- [x] 9 grammar roles: subject, directObject, indirectObject, verb, modifier, adverb, question, negation, social
- [x] Unit tests for word ordering

**Dependencies**: T026 ✅

---

### T029 ✅ [flutter_repo_implementer] Linguistic Engine Orchestrator
**Goal**: Main orchestrator that processes tokens into correct sentences

**Deliverables**:
- [x] `AzLinguisticEngine` with process() and preview() methods
- [x] `SentenceResult` with displayText, orderedTokens, audioUris, explanation
- [x] `SentenceBuilder` as UI-facing bridge
- [x] Integration tests for full sentence processing pipeline

**Dependencies**: T026 ✅, T027 ✅, T028 ✅

---

### T030 ✅ [data_modeler] Grammar Variations Table & DAO
**Goal**: Persist grammar variations for word forms

**Deliverables**:
- [x] `GrammarVariations` Drift table
- [x] `GrammarVariationDao` with CRUD operations
- [x] Database migration to v4
- [x] `GrammarVariation` domain entity
- [x] `GrammarType` enum (tense, case_, plural, possessive, person, negative, imperative)
- [x] `GrammarRole` enum (subject, directObject, indirectObject, verb, modifier, adverb, question, negation, social)
- [x] `PriorityLevel` enum (level1, level2, storage)

**Dependencies**: T002 ✅

---

### T031 ✅ [flutter_ui_builder] New UI Widgets
**Goal**: Build Crescendo vocabulary model UI components

**Deliverables**:
- [x] `SentenceBar` v2 — Proloquo2Go-style with Fitzgerald Key colors, no base phrase dropdown
- [x] `CoreWordGrid` — L1 core words always visible (4-6 responsive columns)
- [x] `CategoryTabBar` — horizontal scrollable category chips
- [x] `FringeWordGrid` — L1 visible, L2 behind "Daha çox" button
- [x] `GrammarPopup` — modal bottom sheet for grammar variations
- [x] Widget tests for all new components

**Dependencies**: T009 ✅, T029 ✅, T030 ✅

---

### T032 ✅ [flutter_repo_implementer] Vocabulary & Sentence Providers
**Goal**: Riverpod providers for vocabulary model and sentence building

**Deliverables**:
- [x] `vocabulary_providers.dart` — coreWordsL1, categoryWordsL1/L2, wordVariations, wordSearch
- [x] `sentence_provider.dart` — SentenceNotifier, SentenceState
- [x] Provider tests

**Dependencies**: T008 ✅, T029 ✅, T030 ✅

---

## Task Dependencies Graph

```
T001 (Scaffold)
  ├── T002 (DB Schema)
  │     ├── T003 (Seed Importer) ──► T023 (Seed Content)
  │     ├── T004 (Repositories)
  │     │     ├── T007 (BackupService) ──► T017 (BackupUI)
  │     │     └── T008 (Providers)
  │     │           ├── T010 (Splash)
  │     │           ├── T011 (Home)
  │     │           ├── T012 (Category) ◄── T005 (Audio)
  │     │           ├── T013-T018 (Admin screens)
  │     │           ├── T019-T021 (Tests)
  │     │           └── T032 (Vocab/Sentence Providers)
  │     └── T030 (GrammarVariations Table)
  ├── T005 (AudioService) ──► T024 (Base Phrase Audio)
  ├── T006 (FileService)
  ├── T009 (Theme/Widgets) ──► T031 (New UI Widgets)
  ├── T022 (CI)
  ├── T025 (Symbols)
  └── T026 (VowelHarmony)
        ├── T027 (SuffixEngine)
        └── T028 (WordReorder)
              └── T029 (LinguisticEngine)
                    ├── T031 (New UI Widgets)
                    └── T032 (Vocab/Sentence Providers)
```

---

## Remaining Work Items

### T-BUG-001 🔴 [aac_audio_engineer] Fix User-Recorded Audio Playback
**Status**: IMPLEMENTED, DEVICE QA PENDING — sequencing/path/recording fixes and native-plugin regression tests are in place; verify recording and preview on iOS/macOS before closing.

### T-FUTURE-001 ⬜ [data_modeler] Full Suffix Application in Linguistic Engine
**Priority:** LOW | **Complexity:** MEDIUM

The `AzSuffixEngine` is built and tested but not yet integrated into `AzLinguisticEngine.process()`. Currently, suffixes are applied via grammar variations (pre-stored forms) rather than computed at runtime. Future work:
- Integrate `AzSuffixEngine` into the `process()` pipeline
- Auto-apply case suffixes based on sentence context
- Auto-apply verb person agreement based on subject pronoun

### T-FUTURE-002 ⬜ [flutter_ui_builder] Grammar Variation Admin Screen
**Priority:** LOW | **Complexity:** MEDIUM

Admin interface for managing grammar variations:
- Add/edit/delete variations for any card
- Record audio for inflected forms
- Preview suffix application

### T-FUTURE-003 ⬜ [flutter_ui_builder] Phrase History
**Priority:** LOW | **Complexity:** LOW

Save recently spoken phrases for quick replay.

### T-FUTURE-004 ⬜ [flutter_ui_builder] High-Contrast Mode
**Priority:** LOW | **Complexity:** LOW

Optional high-contrast theme for visually impaired users.

---

## Notes for Agents

1. **Always check SPEC.md** before implementing - it's the source of truth for behavior
2. **Always check ARCHITECTURE.md** before implementing - it's the source of truth for structure
3. **One task = one PR** - don't combine tasks
4. **Run tests before PR** - `flutter test` must pass
5. **Update docs if behavior changes** - especially SPEC.md
6. **Stop if ambiguous** - open discussion instead of guessing
7. **All sentence building MUST respect Azerbaijani SOV word order** - see AzWordReorder
8. **New cards must include word_type, grammar_role, and priority_level** metadata
