# Vocabulary-wide Azerbaijani forms

The form engine now covers every starter card according to its word type. This extends the earlier adjective-only agreement pass. Long-press a word to choose an explicit form. Long lists are grouped by grammatical type, with the meaning shown below the form.

| Word group | Supported choices | Examples |
|---|---|---|
| Verbs | All six persons in present, definite past and definite future; affirmative/negative; singular/plural commands | gedirsən, getdim, gedəcəyik, getməyin |
| Nouns | Singular/plural; six noun cases plus ilə; possessives; nominal predicates | kitabı, kitablar, kitabım, müəlliməm |
| Pronouns | Case and ilə forms | mənim, mənə, məni, onunla |
| Adjectives | Present positive and negative predicates | qəzəblisən, qəzəbli deyiləm |
| Question words | Kim/nə case forms | kimin, kimə, nəyin, nəyi |
| Deyil | Personal negative forms | deyiləm, deyilsiniz |
| Greetings, degree and fixed location words | Retained as supplied | Salam, Daha çox, Burada |

With one explicit subject, a base action card automatically becomes a present-tense statement. Without a subject it retains its original command/label. Present adjective predicates also agree. Personal pronouns select person/number; noun subjects use their grammatical metadata. Explicitly selected tense/forms are preserved, and ambiguous multiple-subject/multiple-verb clauses are not automatically changed. Common request objects stay bare. A single reviewed place complement of getmək/gəlmək automatically becomes dative; other noun cases are selected explicitly. Do not claim that arbitrary tapped sequences are automatically grammatical.

## Linguistic details

- Azerbaijani vowel harmony and buffer consonants apply by suffix type. Definite accusative/genitive after vowel-final nouns use n; su and question nə have reviewed y forms.
- Reviewed lexical consonant alternations handle qatıq→qatığı, gəlincik→gəlinciyə, köpük→köpüyü. Loanwords such as park are retained as parka. New irregular words need reviewed roots/stem rules or stored explicit forms; unrestricted arbitrary-word morphology is not guaranteed.
- Compound verbs conjugate their verbal head: kömək et→kömək edirəm, kömək etmirsən, kömək edəcəyəm.
- Compound possessed noun heads retain their n buffer: yataq otağı→yataq otağına. Plural and possessive forms include yataq otaqları and yataq otağım.
- Already-plural starter labels use singular roots (kubik, karandaş, köpük), so forms do not accumulate plural endings.
- Selected case forms carry the appropriate sentence role instead of retaining a subject role from the original card.
- Staff can edit an explicit root. Verb roots use infinitives ending in maq/mək. Unknown verbs without a valid root get no invented forms.

Sources: [AZLEKS grammatical suffixes](https://v2.azleks.az/en/dictionary/qrammatik-sekilci), [AZLEKS possessive suffixes](https://v2.azleks.az/ru/dictionary/mensubiyyet-sekilcileri), [official Azerbaijani orthography norms](https://e-qanun.az/framework/42073), [Odlar Yurdu University Azerbaijani textbook](https://cdn.oyu.edu.az/ebooks/azerbaycan%20dili/az%C9%99rbaycan%20dili.pdf).

## Runtime and audio

Final validation: 474 Flutter tests passed, including automatic subject agreement, Azerbaijani destination cases, explicit-tense government, undo, exact-form recording selection and bare request nouns. Static analysis reported no errors (existing warnings/information remain), and both seed copies, form IDs, foreign references and non-empty media paths passed audit. The complete ElevenLabs pack contains 2,080 generated recordings. Eight Python audio-tool tests and four browser playback tests passed.

`AzWordForms` supplies generated forms for both the runtime picker and the development form-preparation script. Stored forms take precedence by exact form and grammatical type, preserving reviewed recordings. Distinct meanings such as genitive kitabın and possessive kitabın remain separate; audio is shared by identical text. Runtime-generated text forms work for existing customized installations without reseeding their database.

The starter seed has 2,426 stored form entries, including existing entries and generated candidates. Audio generation deduplicates text across cards. Every starter label and stored form has an exact bundled recording; generated candidates and pronunciation still need native-speaker review. Preparing the list does not call ElevenLabs or consume credits. Generation remains opt-in with a default batch limit of five clips.

Changed or explicitly selected forms require exact audio. Existing base audio is reused only when its text matches the selected form. Unvoiced form-preview controls are disabled, and sentence playback reports missing form audio rather than using a bare-word recording. Human pronunciation review and native device playback testing remain pending. Actual browser taps, sentence playback and three-word decoding were verified.

```sh
cd app
dart run tool/prepare_word_forms.dart
flutter test --no-pub
flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings
cd ..
python3 tools/generate_elevenlabs_audio.py --dry-run
```

The preparation script is idempotent and preserves clips for unchanged forms. Both seed files, foreign references, IDs and bundled asset paths were verified. No dependencies or schema changes were added.

## Approved automatic behavior

The user approved present-tense agreement with an explicit subject and preserving no-subject commands. The user also approved bare noun objects in common requests and explicit case choices. Examples: Mən + Get → Mən gedirəm; Sən + Get → Sən gedirsən; Get alone stays Get; Mən + Alma + İstəyirəm keeps the noun bare. The later destination-case request extends this: Mən + Ev + Get → Mən evə gedirəm, Məktəb + Get → məktəbə Get. For one bare place complement of getmək/gəlmək, the app selects dative before SOV ordering. The reviewed destination lexicon is ev, məktəb, tualet, mətbəx, yataq otağı, oyun meydançası, mağaza and park. Explicit noun forms (including evdən), multiple complements, unknown places and other verbs remain unchanged. Explicit verb tense choices retain their text while carrying their verb root for case government. This is Azerbaijani grammar, not a Turkish suffix implementation.

Undo rebuilds from raw words, so removing the subject restores the original command and recording. Exact form audio is loaded asynchronously without delaying taps; a changed word never reuses command audio. A matching already-inflected base word such as İstəyirəm may reuse its existing recording.

- [x] Forms generated by word class for all starter cards.
- [x] Grouped selection wired to sentence roles and exact audio.
- [x] Approved automatic subject agreement implemented.
- [x] Explicit tense/case choices and no-subject commands preserved.
- [x] Existing forms and recordings preserved.
- [ ] Generated candidates and pronunciation reviewed by a fluent speaker.

[Verb picker](screenshots/verb-forms.png) · [Noun picker](screenshots/noun-forms.png)

## Destination-case research

Azerbaijani verb government (idarə) and Turkish verb valency (istem) associate a verb meaning with complement cases; morphology then realizes the selected case. The Azerbaijani textbook describes dative as direction and gives stadiona getmək, while Turkish valency research distinguishes verb frames with different cases. We use this architecture with Azerbaijani morphology: evə, məktəbə, mağazaya, yataq otağına. No Turkish morphology library or network service is used at runtime.

The TD Snap Turkish-language manual documents form selection (§7.7), context-sensitive grammar buttons (§10.4) and language-specific grammar settings (§10.7). This demonstrates the AAC pattern, but does not establish automatic Turkish destination-case support; a translated manual alone is not evidence of such support. Proloquo also offers explicit grammar popups. The implemented automatic destination default is our product rule requested by the user.

Sources: [Odlar Yurdu Azerbaijani textbook, p. 266](https://cdn.oyu.edu.az/ebooks/azerbaycan%20dili/az.%20dili%20v%C9%99%20nitq%20m%C9%99d%C9%99niyy%C9%99ti.pdf), [Turkish Language Association valency research](https://tdkbelleten.gov.tr/eng/full-text/1124/tur), [TD Snap Turkish-language manual](https://download.mytobiidynavox.com/Snap/documents/TD_Snap_UsersManual_tr-TR.pdf), [AssistiveWare grammar popups](https://www.assistiveware.com/support/proloquo2go/vocabulary-grammar/grammar-support-popups).

The child board now previews contextual forms on cards: after Mən, Get displays gedirəm; after a motion verb, Ev displays evə. Labels and accessibility names change together, while card positions and symbols remain stable. Tapping keeps the raw base card for undo and uses exact form audio for feedback when its text changes. Explicit grammar selection remains available by long-press. The starter core puts common subjects and actions in its first six slots.

## Complete audio pack

All 2,080 distinct starter texts are generated with one voice/model configuration and cover 104 cards plus 2,426 stored variations (2,530 references). Raw MP3s remain in the ignored development cache. The bundled AAC pack trims excess boundary silence with 35 ms speech margins, levels short-word RMS with peak/gain limits, and uses tiny edge fades. Native and browser sentence playback add a 100 ms pause between words without changing voice speed. This improves spacing/volume, while independently synthesized words can still vary in tone. No cloud generation is needed during app use.
