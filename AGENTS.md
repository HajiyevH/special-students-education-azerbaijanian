# AGENTS.md

This repo uses agent-driven development (Copilot). Agents must follow docs/SPEC.md and docs/ARCHITECTURE.md.

## How to Work
- Work only on the assigned issue.
- Do not introduce new features not mentioned in the issue or SPEC.
- Prefer minimal dependencies. If a dependency is required, justify it in the PR description.
- Do not refactor unrelated files.

## Language Structure: Azerbaijani SOV
**CRITICAL**: All sentence-building features MUST respect Azerbaijani SOV (Subject-Object-Verb) word order.
- Correct: "Mən alma **istəyirəm**" (I apple **want**) - Subject + Object + Verb
- Correct: "Su **ver**" (Water **give**) - Object + Verb (subject implicit)
- Incorrect: "İstəyirəm alma" (want apple) - Verb before Object breaks Azerbaijani grammar
- Base phrases must be standalone verbs (İstəyirəm, Ver, Gətir, Aç) that attach AFTER objects
- Complete phrases like "Mənə kömək et" should NOT be used as sentence builders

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