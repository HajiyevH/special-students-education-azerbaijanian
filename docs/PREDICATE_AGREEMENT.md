# Azerbaijani adjective predicates

This describes the initial adjective agreement pass. [Vocabulary-wide word forms](WORD_FORMS.md) now adds verbs, nouns, pronouns, questions and negation; its current form count supersedes the counts below.

Selecting a personal pronoun and a bare adjective now builds a present nominal predicate, in either tap order:

| Subject | Predicate |
|---|---|
| Mən | qəzəbliyəm |
| Sən | qəzəblisən |
| O | qəzəblidir |
| Biz | qəzəbliyik |
| Siz | qəzəblisiniz |
| Onlar | qəzəblidirlər |

The adjective card stays “Qəzəbli”; the sentence chip changes. Raw tokens remain unchanged so undo or adding an object recalculates the sentence rather than accumulating endings. “Qəzəbli uşaq” remains a modifier phrase. Adding noun objects, verbs, negation, questions, multiple subjects or multiple adjectives disables this automatic rule. Unknown subject names, implicit subjects and verb conjugation are not inferred.

## Rules and sources

Person and number select the ending; the final vowel selects its harmonious form. First-person singular uses two-way -am/-əm; first-person plural, second-person plural and third-person endings use four-way harmony. A vowel-final adjective gets a buffer y before the first-person vowel-initial endings. Known starter stems include kiçik→kiçiy-, böyük→böyüy- and soyuq→soyuğ-. These lexical alternations are deliberately explicit; this is not a full analyzer for arbitrary Azerbaijani words.

Sources: [AZLEKS linguistic terminology: şəxs şəkilçiləri](https://v2.azleks.az/en/dictionary/sexs-sekilcileri), [Azerbaijani morphology textbook, ADPU](https://www.adpuquba.edu.az/wp-content/uploads/2020/12/morfologiya-I-hisse.pdf), [Nakhchivan State University research on predicate endings](https://apijurnal.ndu.edu.az/static/archive-pdfs/adc1cdcf-4405-491f-8d7a-873aa36f3b5b.pdf). Full third-person written endings are used, including plural -dırlar/-dirlər/-durlar/-dürlər.

## Offline speech

Whole inflected words need whole-word recordings. Playing “qəzəbli” and a separate suffix would give unreliable pronunciation. The engine therefore selects an exact stored person-variation clip and never substitutes the base adjective clip for a changed predicate. If that clip is missing, sentence playback stops with “Bu söz formasının səsi hələ yoxdur”.

The seed contains 72 new forms for 12 supported adjective cards, ready for the existing ElevenLabs workflow. From `app/`, `dart run tool/prepare_predicate_forms.dart` regenerates those form jobs with the same Dart rules used at runtime; reruns preserve matching existing audio. From the root, use `python3 tools/generate_elevenlabs_audio.py --dry-run` to review generation jobs. Generation still requires local credentials, a voice ID and pronunciation review. No new audio has been generated in this change.

Fresh starter data also includes Siz and Onlar. Existing customized native databases are not reseeded. Their adjective cards still get text agreement; add matching person recordings through their stored variations/content workflow. In the browser preview, refreshing starts with the latest starter data.

## Review and checks

All 443 Flutter tests passed after implementation, including the two UI playback tests. Generated voice clips remain pending.

No dependencies or database schema changes were required. Coverage includes all six pronouns, rounded/unrounded vowels, consonant/vowel-final stems, known lexical alternations, both tap orders, attribute phrases, ambiguous contexts, undo/reprocessing, asynchronous form audio, exact playback and the missing-form UI message.

```sh
cd app
flutter test --no-pub
flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings
```

- [x] All six personal-pronoun forms implemented.
- [x] Attributive adjectives preserved.
- [x] Sentence chips show the processed word.
- [x] Bare clips never substitute for inflected predicate clips.
- [x] Form jobs included in offline ElevenLabs generation.
- [ ] Generated pronunciation reviewed by a fluent speaker.

[UI preview](screenshots/agreement-phone.png)
