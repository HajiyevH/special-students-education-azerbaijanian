# Azerbaijani AAC audio and symbols

## ElevenLabs workflow

For the small voice MVP, use `--mvp` to restrict generation and application to nine base words and **all their prepared forms**: Mən, Sən, Ev, Get, Alma, İstəyirəm, Su, Ver, Qəzəbli. The current seed supplies 242 distinct texts (including 332 form entries shared across duplicate cards). This covers all prepared noun cases/plurals/possessives/predicates, pronoun cases, verb persons/tenses/negatives/commands and adjective agreement for that selected vocabulary. Inspect the plan with `python3 tools/generate_elevenlabs_audio.py --dry-run --mvp --limit 242`. Generate the selected set with `--generate --mvp --limit 242`; review pronunciation, then install only it with `--apply --mvp`. The default five-clip limit still applies unless explicitly increased. MVP generation writes `mvp.json`, preserving the full vocabulary and sample manifests.

To prepare all applicable vocabulary forms first, run `dart run tool/prepare_word_forms.dart` from `app/`. This uses the runtime grammar rules, preserves matching existing recordings, and updates both seed files without network calls. It currently prepares 2,426 form entries; most still require language/pronunciation review. Generate audio in small reviewed batches rather than treating the full list as approved for paid generation.

`generate_elevenlabs_audio.py` uses Python's standard library; no new dependency is needed. It generates individual Azerbaijani word/form clips with `eleven_v3`, `language_code: az`, and MP3 output. The installed app stays offline.

1. Choose a voice from your ElevenLabs account. Configure these values in the ignored project `.env` file (or the process environment):

```dotenv
ELEVENLABS_API_KEY=your-local-key
ELEVENLABS_VOICE_ID=your-selected-voice-id
```

Do not commit that file. An alternate credentials file can be supplied using `--env-file /path/to/local.env`.

2. Preview the five pronunciation samples without using credits:

```sh
python3 tools/generate_elevenlabs_audio.py --dry-run --sample
```

3. Generate those samples, then listen to them with a fluent Azerbaijani speaker:

```sh
python3 tools/generate_elevenlabs_audio.py --generate --sample
```

Samples include “Mən”, “Alma”, “İstəyirəm”, “Mən alma istəyirəm”, and “Su ver”. Check vowel sounds, stress, calm delivery, and whether isolated words sound natural when concatenated. A supported language does not guarantee a suitable accent for every voice.

4. Generate vocabulary in small batches after choosing the voice:

```sh
python3 tools/generate_elevenlabs_audio.py --generate --limit 5
```

Repeat to generate further clips; cached clips are skipped. `--limit` controls the maximum number of requests per run, and the plan reports the selected text-character count. Cache keys include text, voice, model, language, and stability. Generated samples and vocabulary are kept in ignored `tools/.elevenlabs-output/` until reviewed.

5. After reviewing the generated vocabulary, install the clips:

```sh
python3 tools/generate_elevenlabs_audio.py --apply
```

This copies matching clips into `app/assets/audio/elevenlabs/`, updates audio references in both seed copies, and preserves card and grammar metadata. It only applies available vocabulary clips for the selected voice. Rebuild/reinstall on a test installation to exercise the new starter audio; existing customized databases are intentionally not overwritten.

API errors stop the batch. The script does not print credentials and does not retry chargeable requests automatically. Generation uses account credits; dry runs and applying cached audio do not.

Official references: [model language coverage](https://elevenlabs.io/docs/overview/models), [speech API](https://elevenlabs.io/docs/api-reference/text-to-speech/convert).

## Symbols

Bundled pictograms use ARASAAC. New core-symbol IDs and source URLs are recorded in `app/assets/symbols/CORE_SOURCES.json`. Pictograms by Sergio Palao for ARASAAC, Government of Aragón; CC BY-NC-SA 4.0. Preserve attribution and the license on distribution.

## Legacy tools

`generate_assets.py` and `words.csv` describe the earlier Azure/CSV workflow. That generator can rewrite seed content from the smaller CSV vocabulary. Do not run it against the current canonical vocabulary without explicitly reviewing its output. The current ElevenLabs workflow updates audio references only.

## Checks

```sh
python3 -m unittest discover -s tools/tests -v
python3 tools/generate_elevenlabs_audio.py --dry-run
```

## Full vocabulary and smoother word transitions

The full pack contains 2,080 distinct texts across all 104 cards and 2,426 stored form entries. Generate uncached clips only with `python3 tools/generate_elevenlabs_audio.py --generate --limit 2080 --workers 4`. The default remains five clips and one worker. Four bounded requests stay below the [Creator plan's published five-request limit for other TTS models](https://help.elevenlabs.io/hc/en-us/articles/14312733311761-How-many-requests-can-I-make-and-can-i-increase-it). Successful clips are atomically cached; failures stop scheduling, with no automatic paid retries.

Run `python3 tools/prepare_audio.py` on macOS to prepare cached MP3s locally. It uses built-in afconvert (no app dependency), trims boundary silence below −50 dBFS with 35 ms protective margins, matches short-clip RMS toward −20 dBFS, limits gain to 4× and peaks to −1.5 dBFS, and applies 2 ms edge fades. The raw MP3s are preserved. Prepared AAC/M4A clips and their versioned processing statistics stay in the ignored cache. Apply them with `python3 tools/generate_elevenlabs_audio.py --apply --smooth`. Browser and native sentence playback add a 100 ms pause between words, without changing voice speed. This improves spacing and volume; separately synthesized words can still differ in prosody and need pronunciation review.

Preparation checks: `python3 -m unittest discover -s tools/tests -v`. Browser playback checks: `node --test app/test/web/audio_preview_test.mjs`.
