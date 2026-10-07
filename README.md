# Səsim — Azerbaijani AAC

An offline communication app for Azerbaijani-speaking autistic children, used with teachers, therapists, and families.

Children tap picture cards to hear words and build a sentence. The sentence window orders words as **Subject–Object–Verb**: “Mən alma istəyirəm” and “Su ver.” One explicit subject automatically selects present-tense verb or adjective agreement: “Mən gedirəm”, “Sən qəzəblisən”. Commands without a subject keep their original form. Motion verbs also select destination case for reviewed places: “Mən evə gedirəm”. Long-press a word to choose other tenses or noun cases explicitly; arbitrary sentences are not automatically conjugated.

The child board has a sentence window, core words, category tabs, and a picture grid. Additional category words appear under “Daha çox” only when available. Core words remain accessible while browsing categories. The layout adapts to phones and tablets, including landscape.

Staff can manage categories and cards, choose grammar roles and vocabulary levels, add pictures, record audio, change display settings, and export or restore ZIP backups. No account, backend, or internet connection is needed in the installed app.

## Development

The app lives in `app/`. Use the Dart SDK constraint in [pubspec.yaml](app/pubspec.yaml) when selecting a Flutter SDK.

```sh
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter analyze
flutter run
```

Riverpod wires the UI to repositories and services. Drift stores categories, cards, settings, and grammar variations in SQLite. `just_audio` plays clips; `record` records staff audio. Media lives in app documents storage.

The canonical bundled vocabulary is `app/assets/data/seed.json`; `data/seed.json` must match it. It currently contains 104 cards, 38 core words, seven fringe categories, and a core-word category for management. Existing installations are not reset or overwritten when starter content changes. [Adjective predicate agreement](docs/PREDICATE_AGREEMENT.md) now adapts forms such as “Mən qəzəbliyəm” and “Sən qəzəblisən”; exact inflected audio clips are required for sentence playback.

## ElevenLabs audio

ElevenLabs is a development tool for generating reviewed audio that is bundled with the app. Credentials stay on the development machine. The app does not call ElevenLabs.

```sh
python3 tools/generate_elevenlabs_audio.py --dry-run --sample
```

See [tools/README.md](tools/README.md) for sample generation, voice selection, and installing reviewed clips. Generation needs an ElevenLabs API key and voice ID; no account credits are used by a dry run.

## Project instructions and verification

- [AGENTS.md](AGENTS.md): contribution rules and Azerbaijani SOV requirement.
- [docs/SPEC.md](docs/SPEC.md): product behavior.
- [docs/architecture.md](docs/architecture.md): architecture contract.
- [docs/TASKS.md](docs/TASKS.md): backlog.
- [docs/FOUNDATION_PASS.md](docs/FOUNDATION_PASS.md): current changes, checks, and remaining validation.

Automated tests cover sentence order, persistence, backup rollback, playback sequencing, and responsive UI. Native recording/playback still requires device checks. Automated language checks do not replace listening to the generated Azerbaijani voice with a fluent speaker.

Pictograms are by Sergio Palao for ARASAAC, Government of Aragón, under CC BY-NC-SA. Additional core-symbol sources are recorded in `app/assets/symbols/CORE_SOURCES.json`. Consult [the symbol license](assets/SYMBOLS_LICENSE.md) before distribution.
# Live browser preview

Vocabulary forms now cover verbs, nouns, pronouns and adjectives. **Long-press a card** to choose a form. See [word-form behavior and examples](docs/WORD_FORMS.md). All starter labels and stored forms now have bundled ElevenLabs recordings with locally trimmed boundary silence and matched volume levels. Pronunciation and grammar-candidate review remain ongoing.

To review the UI without Xcode, run from `app/`:

```sh
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8080 --no-pub
```

Open http://127.0.0.1:8080. The preview runs the actual Flutter screens with bundled vocabulary and a temporary browser database. Refresh resets edits. Native recording, custom file media and backups require device testing. See [preview details](app/web/README.md).
