# Tasks — Autism AAC Education App MVP

This document contains the prioritized task backlog for MVP development. Each task is scoped for a single PR and assigned to a skill-based agent role.

## Task Status Legend
- ⬜ Not started
- 🟡 In progress
- ✅ Done
- 🔴 Bug/Issue

---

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

### T010 ⬜ [flutter_ui_builder] SplashScreen
**Goal**: Initialize app and navigate to Home

**Deliverables**:
- [ ] Create `SplashScreen`
- [ ] Show app logo briefly
- [ ] Initialize database
- [ ] Trigger seed import if needed
- [ ] Navigate to HomeScreen

**Acceptance**:
- Startup <2s on mid-range device
- First run imports seed data

**Dependencies**: T003, T008

---

### T011 ⬜ [flutter_ui_builder] HomeScreen (Categories)
**Goal**: Display category grid for Child Mode

**Deliverables**:
- [ ] Create `HomeScreen`
- [ ] Grid of category tiles (2-3 columns responsive)
- [ ] Admin button (gear icon) in app bar
- [ ] Empty state if no categories
- [ ] Navigation to CategoryScreen on tap
- [ ] Navigation to AdminDashboard on admin tap

**Acceptance**:
- Categories load from provider
- Hidden categories not shown
- Navigation works

**Dependencies**: T008, T009

---

### T012 ⬜ [flutter_ui_builder] CategoryScreen (Board)
**Goal**: Main tap-to-speak interface

**Deliverables**:
- [ ] Create `CategoryScreen`
- [ ] Sticky SentenceBar at top
- [ ] Card grid (configurable size from settings)
- [ ] Tap card → play audio + add to phrase
- [ ] Speak button → AudioService.playSequence
- [ ] Clear/Backspace buttons
- [ ] Back navigation
- [ ] Empty state widget

**Acceptance**:
- Cards play audio on tap
- Phrase building works
- Speak plays full sequence
- Missing audio shows "Səs yoxdur"

**Dependencies**: T005, T008, T009

---

### T013 ⬜ [flutter_ui_builder] AdminDashboard
**Goal**: Central hub for admin functions

**Deliverables**:
- [ ] Create `AdminDashboard`
- [ ] Navigation tiles: Cards, Categories, Backup, Settings
- [ ] Back button to HomeScreen

**Acceptance**:
- All navigation works
- Clean, simple layout

**Dependencies**: T009

---

### T014 ⬜ [flutter_ui_builder] CategoryListScreen (Admin)
**Goal**: Manage categories

**Deliverables**:
- [ ] Create `CategoryListScreen`
- [ ] Reorderable list of categories
- [ ] Inline edit for name
- [ ] Visibility toggle
- [ ] FAB to add new category
- [ ] Persist sort_order changes

**Acceptance**:
- Reorder persists after restart
- Add/edit works
- Toggle visibility works

**Dependencies**: T008

---

### T015 ⬜ [flutter_ui_builder] CardListScreen (Admin)
**Goal**: Browse and manage cards

**Deliverables**:
- [ ] Create `CardListScreen`
- [ ] Category filter dropdown
- [ ] Grid/list of cards
- [ ] FAB to add new card
- [ ] Tap to edit (navigate to CardEditor)

**Acceptance**:
- Filter by category works
- Navigation to editor works

**Dependencies**: T008

---

### T016 ⬜ [flutter_ui_builder] CardEditorScreen
**Goal**: Create/edit individual cards

**Deliverables**:
- [ ] Create `CardEditorScreen`
- [ ] Category selector
- [ ] Label text field
- [ ] Image picker (gallery/camera)
- [ ] Audio recorder widget
- [ ] Audio preview playback
- [ ] Hidden toggle
- [ ] Save/Cancel buttons
- [ ] Validation (label required)

**Acceptance**:
- New card saves correctly
- Edit updates correctly
- Image/audio saved to correct paths
- Recording works

**Dependencies**: T005, T006, T008

---

### T017 ⬜ [flutter_ui_builder] BackupRestoreScreen
**Goal**: Export/import UI

**Deliverables**:
- [ ] Create `BackupRestoreScreen`
- [ ] Export button with progress indicator
- [ ] Import button with file picker
- [ ] Confirmation dialog before import
- [ ] Success/error messages

**Acceptance**:
- Export creates shareable zip
- Import restores state
- UI handles errors gracefully

**Dependencies**: T007

---

### T018 ⬜ [flutter_ui_builder] SettingsScreen
**Goal**: Configure app behavior

**Deliverables**:
- [ ] Create `SettingsScreen`
- [ ] Grid size selector (6/12/20)
- [ ] Animations toggle
- [ ] Persist changes immediately

**Acceptance**:
- Settings persist after restart
- Grid size affects CategoryScreen

**Dependencies**: T008

---

## Phase 5: Polish & Testing (Week 5)

### T019 ⬜ [test_writer] Unit Test Coverage
**Goal**: Comprehensive unit tests

**Deliverables**:
- [ ] Repository tests (CRUD, edge cases)
- [ ] AudioService tests (mock player)
- [ ] FileService tests
- [ ] BackupService tests
- [ ] Achieve >70% coverage in domain/data/services

**Acceptance**:
```bash
cd app && flutter test --coverage
```

**Dependencies**: T004-T007

---

### T020 ⬜ [test_writer] Widget Test Coverage
**Goal**: Key screen widget tests

**Deliverables**:
- [ ] HomeScreen renders categories
- [ ] CategoryScreen tap-to-speak flow
- [ ] CardEditor form validation
- [ ] SentenceBar interactions

**Acceptance**:
```bash
cd app && flutter test test/ui/
```

**Dependencies**: T009-T018

---

### T021 ⬜ [test_writer] Integration Test
**Goal**: End-to-end flow validation

**Deliverables**:
- [ ] Full startup → seed import test
- [ ] Child mode tap-to-speak flow
- [ ] Admin add card flow
- [ ] Backup export → import flow

**Acceptance**:
```bash
cd app && flutter test integration_test/
```

**Dependencies**: T019, T020

---

### T022 ⬜ [flutter_architect] CI Pipeline Setup
**Goal**: Automated testing on PR

**Deliverables**:
- [ ] Create `.github/workflows/ci.yml`
- [ ] Run flutter pub get
- [ ] Run build_runner
- [ ] Run flutter test
- [ ] Run flutter analyze

**Acceptance**:
- CI passes on main branch
- PRs show test results

**Dependencies**: T001

---

## Phase 6: Content & Launch (Week 5-6)

### T023 ⬜ [data_modeler] Seed Data Content
**Goal**: Create complete seed.json with starter content

**Deliverables**:
- [ ] 7 categories with Azerbaijani names
- [ ] ~70 cards (10 per category)
- [ ] Core vocabulary: more, help, stop, go, finished, yes, no, want
- [ ] Placeholder image URIs (asset://symbols/...)
- [ ] Audio URIs empty (staff records later) or bundled if available

**Acceptance**:
- JSON validates against schema
- Import succeeds

**Dependencies**: T003

---

### T024 ⬜ [offline_storage_engineer] Base Phrase Audio
**Goal**: Bundle audio for two base phrases

**Deliverables**:
- [ ] Record or source "İstəyirəm" audio (assets/audio/isteyirem.m4a)
- [ ] Record or source "Mənə kömək et" audio (assets/audio/mene_komek_et.m4a)
- [ ] Add to pubspec.yaml assets
- [ ] Verify playback works

**Acceptance**:
- Base phrases play correctly in CategoryScreen

**Dependencies**: T005

---

### T025 ⬜ [flutter_architect] Symbol Asset Integration
**Goal**: Bundle starter symbols

**Deliverables**:
- [ ] Source ~70 symbols from ARASAAC/OpenSymbols
- [ ] Add to assets/symbols/
- [ ] Add SYMBOLS_LICENSE.md with attribution
- [ ] Register in pubspec.yaml

**Acceptance**:
- Symbols display in app
- License requirements met

**Dependencies**: T001

---

## Task Dependencies Graph

```
T001 (Scaffold)
  ├── T002 (DB Schema)
  │     ├── T003 (Seed Importer) ──► T023 (Seed Content)
  │     └── T004 (Repositories)
  │           ├── T007 (BackupService) ──► T017 (BackupUI)
  │           └── T008 (Providers)
  │                 ├── T010 (Splash)
  │                 ├── T011 (Home)
  │                 ├── T012 (Category) ◄── T005 (Audio)
  │                 ├── T013-T018 (Admin screens)
  │                 └── T019-T021 (Tests)
  ├── T005 (AudioService) ──► T024 (Base Phrase Audio)
  ├── T006 (FileService)
  ├── T009 (Theme/Widgets)
  ├── T022 (CI)
  └── T025 (Symbols)
```

---

## Sprint Suggestions

### Sprint 1 (Week 1-2): Foundation
- T001, T002, T003, T004, T005, T006, T022

### Sprint 2 (Week 2-3): Core Functionality
- T007, T008, T009, T010, T011, T012

### Sprint 3 (Week 3-4): Admin Mode
- T013, T014, T015, T016, T017, T018

### Sprint 4 (Week 5): Testing & Polish
- T019, T020, T021

### Sprint 5 (Week 5-6): Content & Launch
- T023, T024, T025

---

## Notes for Agents

1. **Always check SPEC.md** before implementing - it's the source of truth for behavior
2. **Always check ARCHITECTURE.md** before implementing - it's the source of truth for structure
3. **One task = one PR** - don't combine tasks
4. **Run tests before PR** - `flutter test` must pass
5. **Update docs if behavior changes** - especially SPEC.md
6. **Stop if ambiguous** - open discussion instead of guessing
