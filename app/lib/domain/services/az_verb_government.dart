import 'az_noun_morphology.dart';
import 'az_suffix_engine.dart';
import 'az_word_reorder.dart';

/// Reviewed motion-verb destination frames, independent of tense/agreement.
/// Do not infer source, transport, definiteness or arbitrary verb meanings.
class AzVerbGovernment {
  static const destinationVerbs = {'getmək', 'gəlmək'};
  static const destinations = {
    'ev',
    'məktəb',
    'tualet',
    'mətbəx',
    'yataq otağı',
    'oyun meydançası',
    'mağaza',
    'park',
  };

  List<WordToken> apply(List<WordToken> tokens) {
    final verbs = tokens.where((t) => t.role == GrammarRole.verb).toList();
    if (verbs.length != 1 ||
        tokens.where((t) => t.role == GrammarRole.subject).length > 1 ||
        tokens.any((t) => t.role == GrammarRole.question) ||
        !destinationVerbs.contains(
          verbs.single.verbCaseRoot ?? verbs.single.verbRoot,
        )) {
      return tokens;
    }
    final objects = tokens
        .where(
          (t) =>
              t.role == GrammarRole.directObject ||
              t.role == GrammarRole.indirectObject,
        )
        .toList();
    // A single bare, known place is a destination. Multiple complements may
    // represent a source, destination, route or coordinated phrase: leave them.
    if (objects.length != 1 ||
        objects.single.role != GrammarRole.directObject ||
        !destinations.contains(objects.single.nounRoot))
      return tokens;
    final noun = objects.single;
    final form = AzNounMorphology().caseForm(noun.nounRoot!, CaseType.dative);
    return tokens
        .map(
          (t) => identical(t, noun)
              ? WordToken(
                  text: form,
                  role: GrammarRole.indirectObject,
                  modifies: noun.modifies,
                  nounRoot: noun.nounRoot,
                  audioUri: noun.formAudioUris[form],
                  formAudioUris: noun.formAudioUris,
                  requiresExactAudio: true,
                )
              : t,
        )
        .toList();
  }
}
