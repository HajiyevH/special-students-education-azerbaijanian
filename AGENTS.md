# AGENTS.md

This repo uses agent-driven development (Copilot). Agents must follow docs/SPEC.md and docs/ARCHITECTURE.md.

## How to Work
- Work only on the assigned issue.
- Do not introduce new features not mentioned in the issue or SPEC.
- Prefer minimal dependencies. If a dependency is required, justify it in the PR description.
- Do not refactor unrelated files.

## Required PR Contents
- Description of what changed
- How to test (commands)
- Checklist of acceptance criteria
- Screenshots for UI changes (if possible)

## Skill Boundaries
### spec_reader
- Allowed: propose clarifications, update SPEC/ARCHITECTURE/TASKS
- Not allowed: code changes

### flutter_architect
- Allowed: project scaffolding, folder structure, dependency baseline, CI setup
- Not allowed: business logic features

### data_modeler
- Allowed: Drift schema, migrations, seed import, JSON formats
- Not allowed: UI redesign

### aac_audio_engineer
- Allowed: AudioService, playback sequence, recording workflow
- Not allowed: DB schema changes without coordinating with data_modeler

### flutter_ui_builder
- Allowed: screens/widgets, UI state wiring via providers
- Not allowed: direct DB access, complex business logic

### flutter_repo_implementer
- Allowed: repositories, usecases, providers, glue code
- Not allowed: UI polish

### offline_storage_engineer
- Allowed: file storage, zip export/import, media management
- Not allowed: changing core UX

### test_writer
- Allowed: tests, CI scripts, coverage improvements
- Not allowed: altering product behavior

## “Stop” Conditions
If you encounter ambiguity that affects behavior, stop and request clarification in the PR discussion instead of guessing.