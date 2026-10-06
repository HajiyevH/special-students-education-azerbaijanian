# Azerbaijani AAC audio and symbols

## ElevenLabs workflow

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
