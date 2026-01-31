---
applyTo: "**/*.dart"
---

# Flutter Instructions

## Project Structure
- app/lib/ui: screens, widgets, view models/controllers (Riverpod providers)
- app/lib/domain: entities, usecases, repository interfaces
- app/lib/data: Drift DB, repository implementations, DTO/serialization
- app/lib/services: audio, file, backup utilities

## State Management
- Use Riverpod providers.
- Keep widgets mostly dumb; business logic in controllers/usecases.

## Persistence
- Use Drift (SQLite).
- Provide repositories:
  - CategoryRepository
  - CardRepository
  - SettingsRepository
- Seed import from data/seed.json on first run.

## Offline-first
- Do not add network calls.
- Do not require login.
- All media local.

## Audio
- Use an AudioService abstraction:
  - play(uri)
  - playSequence(list<uri>)
  - record(toUri) (if recorder package used)
- Missing audio should not crash.

## Style
- Prefer const constructors.
- Prefer small widgets.
- Avoid huge files; split by feature.