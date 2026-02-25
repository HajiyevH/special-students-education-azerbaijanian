# GitHub Copilot Instructions

## Build, Test, and Lint Commands

### Setup
```bash
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### Testing
```bash
# Run all tests (110 tests)
flutter test

# Run specific test file
flutter test test/data/card_dao_test.dart

# Run tests with coverage
flutter test --coverage

# Run tests matching pattern
flutter test --plain-name "insertCard"
```

### Code Generation
```bash
# Generate Drift database and Riverpod code (required after schema changes)
dart run build_runner build --delete-conflicting-outputs

# Watch mode during development
dart run build_runner watch --delete-conflicting-outputs
```

### Linting and Analysis
```bash
# Analyze code
flutter analyze

# Check formatting
dart format --set-exit-if-changed .

# Fix formatting
dart format .
```

### Running the App
```bash
# Run on connected device/emulator
flutter run

# Run with specific device
flutter run -d <device-id>

# List devices
flutter devices
```

### Building
```bash
# iOS release build
flutter build ipa --release

# Android release build
flutter build apk --release

# macOS build
flutter build macos
```

### Deploy to iPhone (Quick Script)
```bash
# From project root
./deploy_to_iphone.sh

# For release build
./deploy_to_iphone.sh --release
```

---

## Architecture

### Clean Architecture Layers

This app follows Clean Architecture with strict layer separation:

```
UI → Domain ← Data
     ↓
  Services
```

**Layer Dependencies:**
- **UI**: Can use Domain (entities, use cases, repository interfaces) + Services via Riverpod providers
- **Domain**: Pure Dart, no dependencies on other layers (entities, repository interfaces, use cases)
- **Data**: Implements Domain repository interfaces, uses Drift for persistence
- **Services**: Provides platform-specific functionality (audio, files, backups)

**Never:**
- UI should NOT directly access Data layer (use repositories through Domain)
- Domain should NOT import Flutter, Riverpod, or any framework code
- Services should NOT import Data layer directly

### UI Structure and Responsive Design

**Screen hierarchy:**
```
SplashScreen
  └─ HomeScreen (Category Grid)
       ├─ CategoryScreen (Card Grid + Sentence Bar)
       └─ AdminDashboard
            ├─ CardListScreen (via category picker)
            ├─ CategoryListScreen
            ├─ BackupRestoreScreen
            └─ SettingsScreen
```

**Responsive Grid Patterns:**

Currently the app is **portrait-locked** (see `main.dart`) but grids are configurable:

- **HomeScreen**: Fixed 2-column grid for categories (`crossAxisCount: 2`)
- **CategoryScreen**: User-configurable grid size (2-6 columns) via `AppSettings.gridSize`
  - Default: 3 columns
  - Range: 2-6 columns (clamped in code)
  - Controlled via SettingsScreen slider
- **Admin CardListScreen**: Fixed 3-column grid
- **Admin CoreWordBar**: Fixed 2-column grid

**Current grid implementation:**
```dart
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: safeGridSize, // From settings.gridSize.clamp(2, 6)
    crossAxisSpacing: 8,
    mainAxisSpacing: 8,
    childAspectRatio: 0.8,
  ),
  ...
)
```

### Tablet and Landscape Support

**Current state:**
- ❌ App is locked to **portrait-only** (`main.dart` lines 10-13)
- ✅ Grid system is configurable (2-6 columns)
- ✅ All touch targets meet accessibility standards (≥48dp)

**To enable tablet/landscape support:**

1. **Remove orientation lock** in `main.dart`:
   ```dart
   // REMOVE these lines:
   await SystemChrome.setPreferredOrientations([
     DeviceOrientation.portraitUp,
     DeviceOrientation.portraitDown,
   ]);
   ```

2. **Make grids responsive** using `LayoutBuilder` or `MediaQuery`:
   ```dart
   // Example: Responsive column count
   int _getResponsiveColumns(BuildContext context) {
     final width = MediaQuery.of(context).size.width;
     if (width > 900) return 6;  // Tablet landscape
     if (width > 600) return 4;  // Tablet portrait
     return 3;                    // Phone
   }
   ```

3. **Update fixed grids** in:
   - `HomeScreen` (categories): Use responsive columns instead of fixed `2`
   - `AdminDashboard`: Consider side-by-side layout on tablets
   - `CardListScreen` (admin): Use responsive columns instead of fixed `3`

4. **Test sentence bar layout** on wide screens:
   - Current: Wraps tokens horizontally
   - Consider: Max-width constraint for ultra-wide screens

5. **Orientation-specific considerations**:
   - Landscape: Sentence bar might need horizontal space optimization
   - iPad/large tablets: Consider split-view for admin screens

**Design principles for responsive updates:**
- Keep touch targets ≥48dp regardless of screen size
- Maintain calm aesthetics (no cramming on tablets)
- Preserve autism-friendly UX (predictable layouts, no surprises)
- Test with gridSize range 2-6 on all screen sizes

### Project Structure

```
app/lib/
├── domain/              # Pure Dart - business logic
│   ├── entities/        # Data models (Category, Card, AppSettings)
│   ├── repositories/    # Abstract interfaces only
│   └── usecases/        # Business operations
├── data/                # Persistence layer
│   ├── database/        # Drift tables, DAOs, database setup
│   ├── repositories/    # Concrete repository implementations
│   ├── seed/            # Initial data import
│   └── models/          # DTOs for JSON serialization
├── services/            # Platform services
│   ├── audio_service_impl.dart    # just_audio + record
│   ├── file_service_impl.dart     # File I/O, path resolution
│   └── backup_service_impl.dart   # ZIP export/import
└── ui/                  # Flutter UI
    ├── providers/       # Riverpod providers and state
    ├── screens/         # Full-screen views
    │   ├── admin/       # Admin mode screens
    │   └── widgets/     # Shared widget components (CardTile, SentenceBar, etc.)
    └── theme/           # Colors, typography, calm design
```

**Key UI widgets:**
- `CardTile` - AAC card with image, label, tap animation (250ms glow)
- `CategoryTile` - Category button with icon and color coding
- `SentenceBar` - Token builder with base phrase selector and speak/clear buttons
- `CoreWordBar` - Quick access to frequently used words

### State Management: Riverpod

- Use `@riverpod` annotations for generated providers
- Repository providers expose domain repositories to UI
- UI providers manage screen-specific state
- Use `ref.watch()` in widgets, `ref.read()` in callbacks
- Invalidate providers with `ref.invalidate()` after mutations

### Database: Drift (SQLite)

**Three main tables:**
1. `Categories` - Category metadata (nameAz, sortOrder, isHidden)
2. `Cards` - AAC cards (labelAz, imageUri, audioUri, categoryId)
3. `AppSettings` - Singleton config (gridSize, animationsEnabled, basePhrases)

**Key patterns:**
- All IDs are UUIDs (text primary keys)
- Timestamps stored as ISO 8601 strings
- File paths use URI schemes: `asset://path` (bundled) or `file://path` (user-generated)
- Never cascade deletes - always check dependencies first
- Use DAOs for all database operations (no raw SQL in repositories)

**After schema changes:**
```bash
dart run build_runner build --delete-conflicting-outputs
```

### File URI Schemes

The app uses two URI schemes for media files:

- **`asset://`** - Bundled resources (e.g., `asset://audio/food/bread.m4a`)
  - Read-only, packaged with app
  - Resolved to `assets/` directory
- **`file://`** - User-generated content (e.g., `file://audio/card-123.m4a`)
  - Stored in app documents directory
  - Writable by admin users

**FileService** handles URI resolution:
```dart
String resolvePath(String uri); // Converts asset:// or file:// to actual path
bool isAssetUri(String uri);    // Check if bundled asset
```

---

## Key Conventions

### Azerbaijani Language (CRITICAL)

**ALL sentence-building features MUST respect Azerbaijani SOV (Subject-Object-Verb) word order.**

Correct examples:
- "Mən alma **istəyirəm**" (I apple **want**) - Subject + Object + Verb
- "Su **ver**" (Water **give**) - Object + Verb (implicit subject)

Incorrect:
- "İstəyirəm alma" - Verb before Object breaks Azerbaijani grammar

**Base phrases in the sentence builder:**
- Must be standalone verbs (İstəyirəm, Ver, Gətir, Aç)
- Attach AFTER object cards
- Complete phrases like "Mənə kömək et" should NOT be used as sentence builders

### Autism-Friendly UX

**Touch targets:**
- Minimum 48×48 logical pixels (enforced in `AppTheme.minTouchTarget`)
- All buttons/cards must meet this standard regardless of grid size

**Visual feedback:**
- **CardTile** animation: 250ms border glow + subtle scale (1.02x)
- Immediate audio playback on tap (no delays)
- No flashing elements or rapid motion

**Layout principles:**
- **Predictable positioning**: Never randomize card positions
- **Calm color palette**: Soft blues, greens (see `AppTheme`)
- **High contrast**: WCAG AA compliant word-type colors
- **Fitzgerald Key**: Color-coded word types (nouns=gold, verbs=green, etc.)

**Animation constraints:**
- Keep all animations under 300ms
- Use `Curves.easeInOut` or `Curves.easeOut` (no bouncing)
- Disable animations via `AppSettings.animationsEnabled`

**Grid configuration:**
- User-adjustable: 2-6 columns (Settings screen slider)
- Larger grid = more cards visible, smaller touch targets (but always ≥48dp)
- Smaller grid = fewer cards, larger targets (easier for fine motor challenges)

### Testing Standards

- **110 tests** cover domain, data, services, and UI layers
- Use `mocktail` for mocking dependencies
- Widget tests use `ProviderScope` wrapper
- Test error cases (missing files, null URIs, DB errors)
- Repository tests use in-memory database

**Test file naming:**
- `card_dao_test.dart` for `card_dao.dart`
- Place tests in parallel structure: `lib/data/` → `test/data/`

### Error Handling

- **Graceful degradation**: Missing audio/images should not crash
- **Null safety**: Use `?` and null checks for optional URIs
- **User feedback**: Show snackbars for admin operations (save, delete, backup)
- **Logging**: Use `debugPrint()` for errors, not `print()`

### Common UI Patterns

**Loading states:**
```dart
asyncValue.when(
  data: (data) => YourWidget(data),
  loading: () => const Center(child: CircularProgressIndicator()),
  error: (error, stack) => Center(child: Text('Xəta: $error')),
)
```

**Navigation:**
```dart
Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => TargetScreen(),
  ),
);
```

**Snackbar feedback (Azerbaijani):**
```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text('Əməliyyat uğurla tamamlandı')),
);
```

**Widget composition:**
- Screens use `ConsumerWidget` or `ConsumerStatefulWidget`
- Access Riverpod providers via `ref.watch()` (in build) or `ref.read()` (in callbacks)
- Invalidate providers after mutations: `ref.invalidate(categoryListProvider)`

### Agent-Driven Development

This project uses specialized AI agents with skill boundaries:

- **spec_reader**: SPEC/ARCHITECTURE/TASKS updates only
- **flutter_architect**: Scaffolding, folder structure, CI setup
- **data_modeler**: Drift schema, migrations, seed data
- **aac_audio_engineer**: AudioService, playback/recording
- **flutter_ui_builder**: Screens, widgets, UI state
- **flutter_repo_implementer**: Repositories, use cases, providers
- **offline_storage_engineer**: File storage, backup/restore
- **test_writer**: Tests, coverage, CI scripts

**Work rules:**
- Work only on assigned issue - no scope creep
- Follow `docs/SPEC.md` (behavior) and `docs/ARCHITECTURE.md` (structure)
- Minimal dependencies - justify any new packages
- Stop and ask if ambiguous - don't guess

### Seed Data

Starter content loaded on first launch from `assets/data/seed.json`:
- 7 categories (Food, Drinks, Toys, Actions, Feelings, People, Places)
- ~66 valid cards (4 filtered due to missing assets)
- 64 bundled Azerbaijani audio files
- ARASAAC symbols (CC BY-NC-SA licensed)

**Asset validation:**
- `check_assets.py` verifies symbol/audio file existence
- Missing assets are filtered out at runtime
- Admin can add custom content via image picker + audio recorder

### PR Requirements

Every PR must include:
1. **Description** - What changed and why
2. **Testing instructions** - Commands to verify
3. **Acceptance criteria** - Checklist from issue
4. **Screenshots** - For UI changes (if applicable)

---

## Current Status

✅ **MVP Complete** - All 8 high-priority tasks done  
✅ **110 tests passing**  
✅ **Deployed to iPhone** (see `deploy_to_iphone.sh`)  
🔴 **1 critical bug**: User-recorded audio playback fails (see `docs/TASKS.md` T-BUG-001)

### Next Steps

See `docs/TASKS.md` for:
- Critical bug fixes (user-recorded audio)
- Optional enhancements (phrase history, custom colors, high-contrast mode)
- Missing asset replacements (4 cards filtered)
