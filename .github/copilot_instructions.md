# Copilot Instructions (Repo-Wide)

You are an agent contributing to an offline-first Flutter AAC app for Azerbaijani autism education.

## Source of Truth
1) docs/SPEC.md is the product contract.
2) docs/ARCHITECTURE.md is the engineering contract.
3) If there is a conflict, SPEC.md wins for behavior; ARCHITECTURE.md wins for structure.

## Non-Negotiables
- MVP is 100% offline after install.
- No backend, no auth, no analytics in MVP.
- Calm UI: no surprise sounds, no flashy animations, no random reshuffling of buttons.
- No monetization logic in MVP.
- Missing audio must not crash (show friendly message and do nothing).

## Architecture Rules (Must Follow)
- Use Clean-ish layering:
  - app/lib/ui/*
  - app/lib/domain/*
  - app/lib/data/*
  - app/lib/services/*
- UI must not directly access DB. UI talks to domain use-cases or repositories via providers.
- Keep files small and single-purpose.

## Tech Defaults
- Flutter
- Drift (SQLite) for persistence
- Riverpod for state management
- Audio: just_audio (playback) + a recorder package (keep minimal)
- Media stored locally with deterministic filenames.

## Media Storage Rules
- images/{cardId}.jpg
- audio/{cardId}.m4a
- Overwrite on re-record/re-image.

## Testing Rules
- Add unit tests for repositories/usecases where practical.
- Add widget tests for key screens when feasible.
- At minimum, ensure code compiles and `flutter test` passes.

## PR Hygiene
- Small PRs. One issue == one PR.
- Update docs if behavior changes.
- Prefer pure Dart logic in domain/data for testability.

## “Skill” Roles (Pick one per task)
Use one primary skill label in issues:
- spec_reader (no code; clarify requirements)
- flutter_architect (structure, dependency setup, base patterns)
- data_modeler (DB schema, seed import, backup format)
- aac_audio_engineer (playback/recording/sequence logic, edge cases)
- flutter_ui_builder (screens only, minimal logic)
- flutter_repo_implementer (repositories + usecases + providers glue)
- offline_storage_engineer (file I/O, backup/restore zip)
- test_writer (tests + CI)