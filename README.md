# Autism AAC Education App (Azerbaijani)

An offline-first AAC (Augmentative and Alternative Communication) mobile app for Azerbaijani-speaking autistic children, designed for use in schools and therapy centers.

## What It Does

**Tap symbols → Speak Azerbaijani.** Build simple phrases for needs and requests during therapy sessions.

- 🎯 **Child Mode**: Tap picture cards to play audio, build phrases
- 🛠️ **Admin Mode**: Teachers/therapists customize content, record audio, manage boards
- 📱 **100% Offline**: Works without internet after install
- 🔒 **Privacy First**: No accounts, no data leaves the device

## Quick Start

### Prerequisites
- Flutter SDK 3.16+
- Dart 3.2+
- Android Studio / Xcode (for device builds)

### Setup
```bash
# Clone the repository
git clone https://github.com/your-org/special-students-education-azerbaijanian.git
cd special-students-education-azerbaijanian

# Navigate to Flutter app
cd app

# Get dependencies
flutter pub get

# Generate Drift database code
dart run build_runner build --delete-conflicting-outputs

# Run tests
flutter test

# Run on device/emulator
flutter run
```

## Project Structure

```
├── docs/
│   ├── SPEC.md           # Product specification (source of truth)
│   ├── ARCHITECTURE.md   # Engineering contract
│   └── TASKS.md          # Implementation backlog
├── data/
│   └── seed.json         # Starter content (7 categories, 70+ cards)
├── assets/
│   ├── symbols/          # AAC pictographic symbols
│   ├── audio/            # Bundled audio files
│   └── SYMBOLS_LICENSE.md
├── app/                  # Flutter application
│   └── lib/
│       ├── domain/       # Entities, use cases, interfaces
│       ├── data/         # Drift DB, repositories
│       ├── services/     # Audio, file, backup services
│       └── ui/           # Screens, widgets, providers
└── AGENTS.md             # Guidelines for AI agents
```

## Features (MVP)

### Child Mode
- Category-based navigation (Food, Drinks, Toys, Actions, Feelings, People, Places)
- Tap card → play Azerbaijani audio
- Phrase builder with base phrases:
  - "İstəyirəm..." (I want...)
  - "Mənə kömək et" (Help me)
- Speak button plays full phrase sequence

### Admin Mode
- Add/edit cards with custom images and recorded audio
- Hide/show cards for different sessions
- Reorder categories and cards
- Backup/restore full app state as zip file
- Configurable grid size (6/12/20 cards)

## Documentation

| Document | Purpose |
|----------|---------|
| [docs/SPEC.md](docs/SPEC.md) | Product requirements, screens, data model |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Technical architecture, dependencies, code structure |
| [docs/TASKS.md](docs/TASKS.md) | Implementation tasks with priorities |
| [AGENTS.md](AGENTS.md) | Guidelines for AI agent contributions |

## Contributing

This project uses **agent-driven development**. See [AGENTS.md](AGENTS.md) for contribution rules.

### For Human Contributors
1. Read [docs/SPEC.md](docs/SPEC.md) for product context
2. Pick a task from [docs/TASKS.md](docs/TASKS.md)
3. Follow architecture in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
4. Submit PR with tests

### For AI Agents
1. Work only on assigned issue
2. Follow SPEC.md (behavior) and ARCHITECTURE.md (structure)
3. No new features outside scope
4. Stop and ask if ambiguous

## Tech Stack

- **Framework**: Flutter (Android + iOS)
- **State Management**: Riverpod
- **Database**: Drift (SQLite)
- **Audio**: just_audio (playback) + record (recording)
- **Backup**: archive (zip)

## Symbol Attribution

This app uses AAC symbols from [ARASAAC](https://arasaac.org) under CC BY-NC-SA license.

> Pictograms by Sergio Palao from ARASAAC (arasaac.org), License: CC BY-NC-SA, Government of Aragon, Spain

See [assets/SYMBOLS_LICENSE.md](assets/SYMBOLS_LICENSE.md) for full attribution.

## License

[MIT License](LICENSE) - See LICENSE file for details.

## Roadmap

### MVP (Current)
- ✅ Offline-first operation
- ✅ Basic tap-to-speak
- ✅ Phrase building
- ✅ Admin content management
- ✅ Backup/restore

### Future Phases
- Organization accounts & content packs
- Cloud sync (optional)
- Server-side TTS
- Analytics dashboard (opt-in)

---

**Built for Azerbaijani autism education** 🇦🇿

