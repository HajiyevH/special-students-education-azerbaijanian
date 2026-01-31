---
name: Agent Task
about: A small, well-scoped task for Copilot/agents to implement in one PR.
title: "[AGENT][skill_name] <short task title>"
labels: ["agent"]
assignees: []
---

## Goal
(1–2 sentences. What should be true after this merges?)

## Primary Skill
Pick ONE:
- spec_reader
- flutter_architect
- data_modeler
- aac_audio_engineer
- flutter_ui_builder
- flutter_repo_implementer
- offline_storage_engineer
- test_writer

## Context
- Follow: docs/SPEC.md, docs/ARCHITECTURE.md, .github/copilot-instructions.md
- MVP is offline-only.

## Constraints
- No backend/auth/analytics.
- No new dependencies unless justified.
- Keep PR small.

## Deliverables
- [ ] Code changes
- [ ] Tests (where applicable)
- [ ] Docs updates (if behavior changed)

## Acceptance Criteria
- [ ] List concrete checks (compile/test steps + behavior)
- [ ] Edge cases handled (missing audio, empty DB, etc.)

## How to Test
Commands:
- `cd app`
- `flutter pub get`
- `flutter test`
- (any additional steps)