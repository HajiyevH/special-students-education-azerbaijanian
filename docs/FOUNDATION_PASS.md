# Foundation pass — October 2026

Follow-up: [predicate agreement](PREDICATE_AGREEMENT.md) adds automatic present adjective agreement, Siz/Onlar, and 72 person-variation audio jobs. The current starter pack has 104 cards, 38 core words and 85 variations; the counts and validation below describe the original foundation pass.

The child board now keeps sentence controls in a predictable place, uses pictured core words, separates category vocabulary, and adapts to phone, tablet, landscape and larger text. Staff can edit grammatical metadata and reach the vocabulary storage screen. No dependencies were added.

## Reliability changes

- Card editing preserves grammatical metadata, timestamps and media identity. Recording uses the shared audio service.
- Playback handles missing or failed clips without hanging the sentence; a new tap cancels queued sentence clips.
- Vocabulary streams reflect database edits. Seed import is transactional and retains words whose media is unavailable.
- Schema version 5 repairs the older non-null category constraint, preserving existing cards and allowing independent core words. Deleting cards or categories removes dependent grammatical variations.
- Backup version 2 preserves metadata, variations, settings and media. Restore validates archive paths and references, stages media, and rolls back SQL and media when a handled failure occurs. Legacy version 1 backups remain supported.
- Bundled media existence is checked, and custom images resolve from the application documents directory.

## Azerbaijani

Sentence ordering remains subject–object–verb. Unbound modifiers precede objects. Corrected accusative, locative, ablative, vowel harmony and present/negative helpers have regression coverage. Core verbs use usable forms such as “Ver”, “Gəl” and “Danış”.

These corrections do not provide universal automatic inflection. The board uses selected words and stored forms; a fluent Azerbaijani speaker should review vocabulary, sentence combinations and generated pronunciation. See the language references in [SPEC.md](SPEC.md).

Both starter seed copies now agree: 102 words, 36 core words, 8 categories and 13 stored variations. Every starter word has a bundled image, and all non-empty media references resolve. Seven starter words and the 13 variations still need audio. Existing customized databases are intentionally retained.

## ElevenLabs

[The audio workflow](../tools/README.md) generates Azerbaijani samples and vocabulary using `eleven_v3`, caches by text/voice/model, and applies only matching generated clips. Generation happens during development; the installed app remains offline. Dry runs and applying cached clips do not call the API.

The next step requires a voice ID and `ELEVENLABS_API_KEY` configured in a local ignored `.env` or process environment. Generate the five sample phrases first, listen and obtain pronunciation review before generating the vocabulary. No paid generation has been performed in this pass.

## Validation

Final results: 431 Flutter tests and 2 Python tests passed. Static analysis reported no errors, with 155 warning/information findings still present. The asset audit and `git diff --check` passed. The five-phrase ElevenLabs dry run selected 40 text characters and made no network requests.

From the repository root:

```sh
cd app
flutter test --no-pub
flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings
SESIM_SCREENSHOTS=1 flutter test --no-pub test/ui/screens/main_aac_screen_test.dart
cd ..
python3 -m unittest discover -s tools/tests -v
python3 tools/generate_elevenlabs_audio.py --dry-run --sample
git diff --check
```

The screenshot option uses local macOS fonts and writes previews under `/private/tmp/sesim-previews`. The saved screenshots use representative test vocabulary rather than all 102 starter cards.

Acceptance review:

- [x] Simple board with sentence, core and category vocabulary areas.
- [x] Layout checks at small phone, phone, landscape, tablet and 1.5× text size.
- [x] Subject–object–verb ordering and suffix regressions covered.
- [x] Editor preserves metadata and uses a consistent media ID.
- [x] Backup roundtrip, rejected unsafe ZIP and rollback after media failure covered.
- [x] Older category-constraint migration covered.
- [x] Starter image/audio references audited and seed copies synchronized.
- [x] ElevenLabs cache/apply behavior covered by Python tests.
- [ ] Native microphone and playback check on a supported device.
- [ ] Voice selection and fluent-speaker review of ElevenLabs samples.

## Remaining limits

The macOS debug build could not start because `xcrun` cannot find `xcodebuild`; full Xcode is missing. The Android SDK is also absent. Native recording/playback, including the previously reported Apple playback error, is therefore not verified on this machine. Flutter tests cover sequencing and failure handling with mocks.

Static analysis still reports existing warnings and style information in the repository. Backup rollback covers handled failures; recovery from process termination or power loss during media replacement is not implemented. New starter assets become available on a fresh test installation; this pass does not overwrite user vocabulary.

## UI previews

[Phone](screenshots/foundation-phone.png) · [Landscape](screenshots/foundation-landscape.png) · [Tablet](screenshots/foundation-tablet.png) · [Large text](screenshots/foundation-large-text.png)
